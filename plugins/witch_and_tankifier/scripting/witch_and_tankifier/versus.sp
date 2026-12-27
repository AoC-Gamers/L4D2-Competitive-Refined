#define STATIC_TANK 1
#define STATIC_WITCH 2

enum struct VersusRules
{
	StringMap staticMaps;
	ArrayList tankBans;
	ArrayList witchBans;
	int tank;
	int witch;

	void Close()
	{
		delete this.staticMaps;
		delete this.tankBans;
		delete this.witchBans;
	}

	bool IsStatic(const char[] map, int type)
	{
		int flags;
		return this.staticMaps != null && this.staticMaps.GetValue(map, flags) && (flags & type) != 0;
	}
}

VersusRules g_Rules;
ConVar g_ConfigPath;
ConVar g_GameMode;
char g_ConfigPathBeforePause[PLATFORM_MAX_PATH];
char g_ModeBeforePause[64];
ArrayList g_WitchMapFlows;
bool g_WitchBlockedByTank;

void RegisterVersusConfig()
{
	g_ConfigPath = CreateConVar("sm_tankifier_config_path", "", "Standalone Versus rules relative to SourceMod. Empty disables the file.");
	g_GameMode = FindConVar("mp_gamemode");
	g_ConfigPath.AddChangeHook(VersusSettingChanged);
	g_GameMode.AddChangeHook(VersusSettingChanged);
	g_hVsBossFlowMin.AddChangeHook(VersusSettingChanged);
	g_hVsBossFlowMax.AddChangeHook(VersusSettingChanged);
	g_hCvarTankCanSpawn.AddChangeHook(VersusSettingChanged);
	g_hCvarWitchCanSpawn.AddChangeHook(VersusSettingChanged);
	g_hCvarWitchAvoidTank.AddChangeHook(VersusSettingChanged);
	RegServerCmd("reload_tankifier_config", ReloadFromServer);
	RegAdminCmd("sm_reload_tankifier", ReloadConfigCommand, ADMFLAG_CONFIG);
	RegServerCmd("force_tank_map", ForceBossCommand);
	RegServerCmd("force_witch_map", ForceBossCommand);
	RegServerCmd("reset_force_spawns", ForceBossCommand);
}

bool CanLoadVersusRules()
{
	return g_Runtime.configured && g_Runtime.mode == GAMEMODE_VERSUS && !g_Runtime.competitive
		&& (g_Runtime.hasConfogl ? LGO_GetMatchState() == LGO_Match_Unloaded : LGO_CanInitializeMap(false));
}

void ClearVersusRules()
{
	g_Runtime.needsRulesSync = false;
	CancelPendingForce();
	g_Rules.Close();
	delete g_WitchMapFlows;
	g_WitchBlockedByTank = false;
}

void VersusSettingChanged(ConVar convar, const char[] oldValue, const char[] newValue)
{
	if (!g_Runtime.configured || g_Runtime.mode != GAMEMODE_VERSUS)
		return;

	if (convar == g_ConfigPath || convar == g_GameMode)
	{
		if (g_Runtime.competitive)
			return;
		InvalidateVersusRules(convar == g_GameMode);
	}
	g_Runtime.needsFlowSync = true;
	g_Runtime.syncQueued = true;
}

void InvalidateVersusRules(bool modeChanged)
{
	ClearVersusRules();
	g_Runtime.needsRulesSync = true;
	// Left 4 DHooks only reports base mode changes. Never carry a pending
	// round roll into a different Versus variant on the same map.
	if (modeChanged && g_Runtime.roundStarted)
	{
		g_Runtime.roundStarted = false;
		g_Runtime.lateLoad = true;
		if (g_Runtime.pendingAdjustment != Adjustment_None)
			g_Runtime.pendingAdjustment = Adjustment_Rebuild;
	}
}

void ResumeVersusConfig()
{
	// SourceMod skips ConVar callbacks while the plugin is paused.
	char path[PLATFORM_MAX_PATH], mode[sizeof(g_ModeBeforePause)];
	g_ConfigPath.GetString(path, sizeof(path));
	g_GameMode.GetString(mode, sizeof(mode));
	bool modeChanged = !StrEqual(mode, g_ModeBeforePause);
	if (modeChanged || !StrEqual(path, g_ConfigPathBeforePause))
		InvalidateVersusRules(modeChanged);
	SyncVersusRules();
}

void CancelPendingForce()
{
	if (!g_Runtime.pendingForce)
		return;

	// The command shares a timer with any outstanding round or interval work.
	g_Runtime.pendingForce = false;
	if (g_Runtime.pendingAdjustment == Adjustment_None)
		delete g_Runtime.adjustTimer;
}

void SyncVersusRules()
{
	if (!g_Runtime.needsRulesSync || !CanLoadVersusRules())
		return;
	g_Runtime.needsRulesSync = false;
	LoadVersusRules();
}

bool ReadPercent(KeyValues kv, const char[] key, int &value, int minimum = 0)
{
	char text[12];
	kv.GetString(key, text, sizeof(text));
	if (!text[0])
		return true;

	int parsed;
	if (strlen(text) > 3 || StringToIntEx(text, parsed) != strlen(text) || parsed < minimum || parsed > 100)
		return false;
	value = parsed;
	return true;
}

bool ReadBan(KeyValues kv, ArrayList bans)
{
	int interval[2] = {-1, -1};
	if (!ReadPercent(kv, "min", interval[0]) || !ReadPercent(kv, "max", interval[1]) || !IsValidInterval(interval))
		return false;
	bans.PushArray(interval);
	return true;
}

bool ReadBans(KeyValues kv, const char[] section, ArrayList bans)
{
	if (!kv.JumpToKey(section))
		return true;

	if (kv.GotoFirstSubKey())
	{
		do
		{
			if (!ReadBan(kv, bans))
				return false;
		}
		while (kv.GotoNextKey());
		kv.GoBack();
	}
	else if (!ReadBan(kv, bans))
		return false;
	kv.GoBack();
	return true;
}

bool ParseVersusRules(KeyValues kv, VersusRules rules)
{
	char root[16];
	if (!kv.GetSectionName(root, sizeof(root)) || !StrEqual(root, "Maps", false) || !kv.GotoFirstSubKey())
		return false;

	do
	{
		char map[64];
		kv.GetSectionName(map, sizeof(map));
		StrToLower(map);
		// A map can occur in both static lists in the Vanilla file.
		int flags = 0;
		rules.staticMaps.GetValue(map, flags);
		if (kv.GetNum("static_tank_map"))
			flags |= STATIC_TANK;
		if (kv.GetNum("static_witch_map"))
			flags |= STATIC_WITCH;
		if (flags)
			rules.staticMaps.SetValue(map, flags);

		if (!StrEqual(map, g_sCurrentMap))
			continue;
		if (!ReadPercent(kv, "force_tank_map", rules.tank, -1) || !ReadPercent(kv, "force_witch_map", rules.witch, -1)
			|| !ReadBans(kv, "tank_ban_flow", rules.tankBans) || !ReadBans(kv, "witch_ban_flow", rules.witchBans))
			return false;
	}
	while (kv.GotoNextKey());
	return true;
}

bool LoadVersusRules()
{
	char relative[PLATFORM_MAX_PATH], path[PLATFORM_MAX_PATH];
	g_ConfigPath.GetString(relative, sizeof(relative));
	if (!relative[0])
		return false;
	if (relative[0] == '/' || StrContains(relative, "..") != -1 || StrContains(relative, "\\") != -1
		|| StrContains(relative, ":") != -1 || BuildPath(Path_SM, path, sizeof(path), "%s", relative) >= sizeof(path) - 1)
	{
		LogError("Invalid sm_tankifier_config_path. Use a path relative to SourceMod.");
		return false;
	}

	KeyValues kv = new KeyValues("Maps");
	VersusRules rules;
	rules.staticMaps = new StringMap();
	rules.tankBans = new ArrayList(2);
	rules.witchBans = new ArrayList(2);
	rules.tank = rules.witch = -1;
	bool ok = kv.ImportFromFile(path) && ParseVersusRules(kv, rules);
	delete kv;
	if (!ok)
	{
		rules.Close();
		LogError("Cannot load Versus rules from %s for map %s", relative, g_sCurrentMap);
		return false;
	}

	// A failed manual reload leaves the last successful file intact.
	g_Rules.Close();
	g_Rules = rules;
	return true;
}

Action ReloadFromServer(int args)
{
	return ReloadConfigCommand(0, args);
}

Action ReloadConfigCommand(int client, int args)
{
	if (!IsSupportedMode(L4D_GetGameModeType()))
		return Plugin_Handled;

	if (CanLoadVersusRules() && LoadVersusRules())
	{
		CancelPendingForce();
		g_Runtime.needsRulesSync = false;
		g_Runtime.needsFlowSync = true;
		ReplyToCommand(client, "%T", "RulesReloaded", client);
	}
	else
		ReplyToCommand(client, "%T", "RulesMissing", client);
	return Plugin_Handled;
}

Action ForceBossCommand(int args)
{
	if (!IsSupportedMode(L4D_GetGameModeType()))
		return Plugin_Handled;

	// Commands can follow a path assignment in the same configuration file.
	SyncVersusRules();
	if (g_Rules.staticMaps == null || !CanLoadVersusRules() || !CanControlBossFlow())
	{
		PrintToServer("[Tankifier] Force commands require configured standalone Versus and L4D2Lib.");
		return Plugin_Handled;
	}

	char command[32];
	GetCmdArg(0, command, sizeof(command));
	if (StrEqual(command, "reset_force_spawns", false))
		g_Rules.tank = g_Rules.witch = -1;
	else
	{
		char text[12];
		int percent;
		GetCmdArg(1, text, sizeof(text));
		if (args != 1 || !text[0] || strlen(text) > 3 || StringToIntEx(text, percent) != strlen(text)
			|| percent < -1 || percent > 100)
		{
			PrintToServer("[Tankifier] Use -1 to reset, 0 to disable or 1 to 100 for a spawn percentage.");
			return Plugin_Handled;
		}
		if (StrEqual(command, "force_tank_map", false))
			g_Rules.tank = percent;
		else
			g_Rules.witch = percent;
	}

	if ((g_Runtime.roundStarted || g_Runtime.lateLoad) && !InSecondHalfOfRound())
	{
		g_Runtime.pendingForce = true;
		RestartAdjustmentTimer();
	}
	return Plugin_Handled;
}

// MakeComplementaryIntervals takes gaps between bans. Bound the standalone
// roll to 1..100 even if mapinfo permits a boss at 100. Zero disables it.
ArrayList StandaloneBans(ArrayList bans)
{
	ArrayList result = bans.Clone();
	int low[2] = {0, 0};
	int high[2] = {101, 101};
	result.PushArray(low);
	result.PushArray(high);
	return result;
}

int StandaloneTankFlow()
{
	return RoundToNearest(CurrentTankFlow() * 100.0);
}

bool StandaloneAvoidance(int tank, int avoid[2])
{
	int radius = RoundToCeil(g_hCvarWitchAvoidTank.FloatValue / 2.0);
	if (tank <= 0 || radius <= 0)
		return false;
	avoid[0] = tank - radius;
	avoid[1] = tank + radius;
	return true;
}

// Always subtract the current exclusion from the original map intervals.
// Adding the previous exclusion back would also restore map-banned flows.
void UpdateStandaloneWitchFlows(int tank, int avoid[2])
{
	hValidWitchFlows.Clear();
	bool exclude = StandaloneAvoidance(tank, avoid);
	for (int i; i < g_WitchMapFlows.Length; i++)
	{
		int interval[2];
		g_WitchMapFlows.GetArray(i, interval);
		if (!exclude || interval[1] < avoid[0] || interval[0] > avoid[1])
		{
			hValidWitchFlows.PushArray(interval);
			continue;
		}
		if (interval[0] < avoid[0])
		{
			int before[2];
			before[0] = interval[0];
			before[1] = avoid[0] - 1;
			hValidWitchFlows.PushArray(before);
		}
		if (interval[1] > avoid[1])
		{
			int after[2];
			after[0] = avoid[1] + 1;
			after[1] = interval[1];
			hValidWitchFlows.PushArray(after);
		}
	}
}

void AdjustStandaloneWitch(int tank)
{
	if (!g_WitchMapFlows.Length)
		return;

	int avoid[2];
	UpdateStandaloneWitchFlows(tank, avoid);
	int witch = RoundToNearest(L4D2Direct_GetVSWitchFlowPercent(0) * 100.0);
	if (!hValidWitchFlows.Length)
	{
		if (witch > 0)
			g_WitchBlockedByTank = true;
		SetWitchPercent(0);
		return;
	}
	if (!witch && !g_WitchBlockedByTank)
		return;

	g_WitchBlockedByTank = false;
	if (witch && IsWitchPercentValid(witch))
		return;

	witch = avoid[1] + 1;
	if (!IsWitchPercentValid(witch))
	{
		witch = avoid[0] - 1;
		if (witch <= 0 || !IsWitchPercentValid(witch))
			witch = GetRandomIntervalNum(hValidWitchFlows);
	}
	SetWitchPercent(witch);
}
