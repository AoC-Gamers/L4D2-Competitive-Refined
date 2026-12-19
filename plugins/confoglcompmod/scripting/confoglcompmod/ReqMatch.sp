#if defined __reg_match_included
	#endinput
#endif
#define __reg_match_included

#define RM_DEBUG	   false
#define RM_MODULE_NAME "ReqMatch"

#define MAPRESTARTTIME 3.0
#define RESETMINTIME   60.0

#define RM_RECHECK_SECONDS 5.0
#define RM_AUTOLOAD_GRACE 3.0
// Both handoff values remain true for consumers reading match_reloaded as a bool.
#define RM_AUTOLOAD_HANDOFF 2

static LGO_MatchState RM_state;
static bool RM_bDebugEnabled = RM_DEBUG;
static bool RM_bIsPluginsLoaded;
static bool RM_configsExecuted, RM_profileExecuted, RM_profileQueued;
static int RM_revision;
static Handle RM_restartTimer, RM_emptyTimer, RM_autoLoadTimer;
static bool RM_joining[MAXPLAYERS + 1];
static float RM_blockJoinsUntil;
static float RM_nextCheck, RM_deferUntil;
static Handle RM_hFwdMatchLoad, RM_hFwdMatchUnload, RM_beforeAutoUnload, RM_unloadedEx, RM_ready;
static ConVar RM_maxDefer, RM_hFinishing, RM_hOriginalBotGame;

static ConVar
	RM_hSbAllBotGame	   = null,
	RM_hDoRestart		   = null,

	RM_hReloaded		   = null,
	RM_hChangeMap		   = null,
	RM_hChangeMatch		   = null,
	RM_hAutoLoad		   = null,
	RM_hAutoLoadKick	   = null,
	RM_hAutoCfg			   = null,
	RM_hAutoMap			   = null,
	RM_hConfigFile_On	   = null,
	RM_hConfigFile_Plugins = null,
	RM_hConfigFile_Off	   = null;

void RM_APL()
{
	RM_hFwdMatchLoad   = CreateGlobalForward("LGO_OnMatchModeLoaded", ET_Ignore);
	RM_hFwdMatchUnload = CreateGlobalForward("LGO_OnMatchModeUnloaded", ET_Ignore);

	RM_beforeAutoUnload = CreateGlobalForward("LGO_OnMatchModeAutoUnload_Pre", ET_Hook);
	RM_unloadedEx = CreateGlobalForward("LGO_OnMatchModeUnloadedEx", ET_Ignore, Param_Cell);
	RM_ready = CreateGlobalForward("LGO_OnMatchModeReady", ET_Ignore, Param_String);

	CreateNative("LGO_GetMatchState", RM_NativeState);
	CreateNative("LGO_IsMatchReady", RM_NativeIsReady);
	CreateNative("LGO_GetAutoLoadConfig", RM_NativeGetAutoLoadConfig);
	CreateNative("LGO_SetAutoLoadConfig", RM_NativeSetAutoLoadConfig);
	CreateNative("LGO_GetAutoLoadMap", RM_NativeGetAutoLoadMap);
	CreateNative("LGO_SetAutoLoadMap", RM_NativeSetAutoLoadMap);
	CreateNative("LGO_LoadMatchMode", RM_NativeLoad);
	CreateNative("LGO_UnloadMatchMode", RM_NativeUnload);
	CreateNative("LGO_GetAutoUnloadRemaining", RM_NativeRemaining);
	CreateNative("LGO_IsMatchModeLoaded", native_IsMatchModeLoaded);
}

void RM_OnModuleStart()
{
	RM_hDoRestart		   = CreateConVarEx("match_restart", "1", "Sets whether the plugin will restart the map upon match mode being forced or requested", _, true, 0.0, true, 1.0);
	RM_hAutoLoad		   = CreateConVarEx("match_autoload", "0", "Automatically load match mode after the first human finishes connecting", _, true, 0.0, true, 1.0);
	RM_hAutoLoadKick	   = CreateConVarEx("match_autoload_kick", "1", "Reject new human connections and kick players still connecting during automatic match restarts", _, true, 0.0, true, 1.0);
	RM_hAutoCfg			   = CreateConVarEx("match_autoconfig", "", "Specify which config to load if the autoloader is enabled");
	RM_hAutoMap			   = CreateConVarEx("match_automap", "", "Initial map for automatic match restarts. Leave empty to restart the current map.");
	RM_hConfigFile_On	   = CreateConVarEx("match_execcfg_on", "confogl.cfg", "Execute this config file upon match mode starts and every map after that.");
	RM_hConfigFile_Plugins = CreateConVarEx("match_execcfg_plugins", "generalfixes.cfg;confogl_plugins.cfg;sharedplugins.cfg", "Execute this config file upon match mode starts. This will only get executed once and meant for plugins that needs to be loaded.");	   // rework
	RM_hConfigFile_Off	   = CreateConVarEx("match_execcfg_off", "confogl_off.cfg", "Execute this config file upon match mode ends.");

	RM_maxDefer = CreateConVarEx("match_max_deferral", "600", "Maximum extra seconds plugins may defer an empty server unload", _, true, 0.0, true, 3600.0);
	LoadTranslations("confoglcompmod.phrases");
	HookEvent("player_connect_full", RM_PlayerConnectFull, EventHookMode_Post);
	RegServerCmd("confogl_match_configured", RM_ProfileExecuted);
	AddCommandListener(RM_OnPluginUnload, "pm_unload_plugins");
	RegAdminCmd("sm_forcematch", RM_Cmd_ForceMatch, ADMFLAG_CONFIG, "Forces the game to use match mode");
	RegAdminCmd("sm_fm", RM_Cmd_ForceMatch, ADMFLAG_CONFIG, "Forces the game to use match mode");
	RegAdminCmd("sm_resetmatch", RM_Cmd_ResetMatch, ADMFLAG_CONFIG, "Unloads match mode immediately");
	RegAdminCmd("sm_forcechangematch", RM_CMD_ChangeMatch, ADMFLAG_CONFIG, "Forces the match to be changed");
	RegAdminCmd("sm_fchmatch", RM_CMD_ChangeMatch, ADMFLAG_CONFIG, "Forces the match to be changed");

	RM_hSbAllBotGame = FindConVar("sb_all_bot_game");
	RM_hOriginalBotGame = CreateConVarEx("match_original_bot_game", "", "Internal sb_all_bot_game value before the first profile.", FCVAR_DONTRECORD | FCVAR_UNLOGGED | FCVAR_HIDDEN);

	RM_hReloaded	 = FindConVarEx("match_reloaded");
	if (RM_hReloaded == null)
	{
		RM_hReloaded = CreateConVarEx("match_reloaded", "0", "DONT TOUCH THIS CVAR! This is to prevent match feature keep looping, however the plugin takes care of it. Don't change it!", FCVAR_DONTRECORD | FCVAR_UNLOGGED);
	}

	RM_hChangeMap = FindConVarEx("match_map");
	if (RM_hChangeMap == null)
	{
		RM_hChangeMap = CreateConVarEx("match_map", "", "DONT TOUCH THIS CVAR! This is to store the map that we'll be changing to", FCVAR_DONTRECORD | FCVAR_UNLOGGED);
	}

	RM_hChangeMatch = FindConVarEx("match_change");
	if (RM_hChangeMatch == null)
	{
		RM_hChangeMatch = CreateConVarEx("match_change", "", "DONT TOUCH THIS CVAR! This is to store the config that we'll be changing to", FCVAR_DONTRECORD | FCVAR_UNLOGGED);
	}

	RM_hFinishing = CreateConVarEx("match_finishing", "0", "Internal handoff for the final plugin refresh.", FCVAR_DONTRECORD | FCVAR_UNLOGGED);
	if (RM_hFinishing.BoolValue)
	{
		// The off CFG replaces Confogl. Wait until the rest of the refresh has run.
		RM_state = LGO_Match_Unloading;
		RequestFrame(RM_FinishUnload);
		return;
	}

	if (RM_hReloaded.BoolValue)
	{
		if (!g_bMapProvider)
		{
			RM_hReloaded.SetInt(0);
#if MODULE_CVARSETTINGS
			CVS_CancelChange();
#endif
			Configs_ClearProfile();
			RM_RestoreBotGame();
			SetFailState("The match profile must load L4D2Lib before Confogl.");
			return;
		}
		if (RM_bDebugEnabled || IsDebugEnabled())
		{
			LogMessage("[%s] Plugin was reloaded from match mode, executing match load", RM_MODULE_NAME);
		}

		bool automatic = RM_hReloaded.IntValue == RM_AUTOLOAD_HANDOFF;
		RM_bIsPluginsLoaded = true;
		RM_hReloaded.SetInt(0);
		RM_Match_Load(automatic);
		return;
	}

	// Fallback if the off CFG replaced Confogl before it could resume the change.
	char sConfig[128];
	RM_hChangeMatch.GetString(sConfig, sizeof(sConfig));

	if (sConfig[0] != '\0')
	{
		if (RM_bDebugEnabled || IsDebugEnabled())
		{
			LogMessage("[%s] Plugin was reloaded by chmatch, loading %s", RM_MODULE_NAME, sConfig);
		}

		RM_ResumeChange(sConfig);
	}
}

static Action RM_OnPluginUnload(int client, const char[] command, int args)
{
	// Only replace the final refresh of an outgoing profile with a pending destination.
	if (client || args != 1 || RM_state != LGO_Match_Unloading || RM_hFinishing.BoolValue)
		return Plugin_Continue;

	char action[16], config[128];
	GetCmdArg(1, action, sizeof(action));
	if (!StrEqual(action, "refresh", false)) return Plugin_Continue;
	RM_hChangeMatch.GetString(config, sizeof(config));
	if (!config[0]) return Plugin_Continue;

	// The normal load path queues one plain unload followed by the destination CFGs.
	RM_ResumeChange(config);
	return RM_state == LGO_Match_Loading ? Plugin_Handled : Plugin_Continue;
}

static void RM_ResumeChange(const char[] config)
{
	RM_hChangeMatch.SetString("");
	if (SetCustomCfg(config))
	{
		RM_Match_Load();
		if (RM_state == LGO_Match_Loading) return;
	}

	// A failed switch must restore the idle plugin set and allow hibernation.
#if MODULE_CVARSETTINGS
	CVS_CancelChange();
#endif
	LogError("[%s] Could not resume the change to %s.", RM_MODULE_NAME, config);
	RM_hChangeMap.SetString("");
	Configs_ClearProfile();
	if (RM_state == LGO_Match_Unloading)
		RM_hFinishing.SetInt(1);
	else
		RM_RestoreBotGame();
}

static bool RM_IsLoaded()
{
	return RM_state == LGO_Match_Restarting || RM_state == LGO_Match_Configuring || RM_state == LGO_Match_Ready;
}

void RM_OnMapEnd()
{
	// The empty-server timer belongs to the match. Map work does not.
	delete RM_autoLoadTimer;
	RM_blockJoinsUntil = 0.0;
	delete RM_restartTimer;
	RM_revision++;
	RM_configsExecuted = false;
	RM_profileQueued = false;
	RM_profileExecuted = false;
	if (RM_IsLoaded()) RM_state = LGO_Match_Configuring;
}

void RM_OnMapStart()
{
	// Late loading can deliver OnMapStart after we already queued this map's profile.
	if (RM_IsLoaded() && !RM_profileQueued) RM_Match_Load();
}

bool RM_OnClientConnect(int client, char[] reject, int length)
{
	if (!RM_hAutoLoadKick.BoolValue) return true;
	bool countingDown = RM_autoLoadTimer != null && RM_configsExecuted && RM_hAutoLoad.BoolValue && RM_hDoRestart.BoolValue;
	if ((!countingDown && RM_blockJoinsUntil <= GetTickedTime()) || IsFakeClient(client)) return true;
	FormatEx(reject, length, "%T", "ModeLoading", client);
	return false;
}

void RM_OnClientConnected(int client)
{
	if (IsFakeClient(client)) return;
	RM_CancelAutoUnload();
	RM_joining[client] = true;
}

static bool RM_ResolveMap(const char[] map, char[] target, int size)
{
	target[0] = '\0';
	return !map[0] || (strlen(map) < size && GetMapDisplayName(map, target, size));
}

static void RM_ReadAutoLoad(char[] config, int configSize, char[] map, int mapSize)
{
	RM_hAutoCfg.GetString(config, configSize);
	map[0] = '\0';
	if (RM_hDoRestart.BoolValue) RM_hAutoMap.GetString(map, mapSize);
}

static void RM_PlayerConnectFull(Event event, const char[] name, bool dontBroadcast)
{
	int client = GetClientOfUserId(event.GetInt("userid"));
	if (!client || IsFakeClient(client)) return;

	RM_joining[client] = false;
	if (RM_state != LGO_Match_Unloaded || !RM_hAutoLoad.BoolValue || RM_autoLoadTimer != null) return;

	// Check both settings before restricting joins. Read an extra byte to detect truncation.
	char config[129], map[PLATFORM_MAX_PATH + 1], path[PLATFORM_MAX_PATH];
	RM_ReadAutoLoad(config, sizeof(config), map, sizeof(map));
	if (!Configs_ProfilePath(config, path, sizeof(path)) || !RM_ResolveMap(map, path, sizeof(path)) || !RM_HasPluginManager(0)) return;

	// Only the first full connection starts the grace period.
	RM_autoLoadTimer = CreateTimer(RM_AUTOLOAD_GRACE, RM_TryAutoLoad, _, TIMER_REPEAT | TIMER_FLAG_NO_MAPCHANGE);
}

static bool RM_HasReadyHuman(int except = 0)
{
	for (int client = 1; client <= MaxClients; client++)
	{
		if (client == except || RM_joining[client] || !IsClientInGame(client)) continue;
		if (!IsFakeClient(client) && !IsClientInKickQueue(client)) return true;
	}
	return false;
}

static Action RM_TryAutoLoad(Handle timer)
{
	if (timer != RM_autoLoadTimer) return Plugin_Stop;
	if (RM_state != LGO_Match_Unloaded || !RM_hAutoLoad.BoolValue || !RM_HasReadyHuman())
	{
		RM_autoLoadTimer = null;
		return Plugin_Stop;
	}
	if (!RM_configsExecuted) return Plugin_Continue;

	RM_autoLoadTimer = null;
	// A consumer or server CFG may have changed the selection during the grace period.
	char config[129], map[PLATFORM_MAX_PATH + 1];
	RM_ReadAutoLoad(config, sizeof(config), map, sizeof(map));
	RM_Request(config, map, false, 0, true);
	return Plugin_Stop;
}

static void RM_CloseAutoLoadJoins()
{
	// Fail open if the map change never arrives. The normal path reopens on map end.
	RM_blockJoinsUntil = GetTickedTime() + MAPRESTARTTIME + 1.0;
	if (!RM_hAutoLoadKick.BoolValue) return;
	for (int client = 1; client <= MaxClients; client++)
	{
		if (!IsClientConnected(client) || IsFakeClient(client) || IsClientInKickQueue(client)) continue;
		if (RM_joining[client] || !IsClientInGame(client))
			KickClient(client, "%T", "ModeLoading", client);
	}
}

// Config execution can precede or follow OnConfigsExecuted on a late load.
// The marker runs behind exec, including nested execs. Ignore stale callbacks.
static void RM_ScheduleReady()
{
	if (RM_state == LGO_Match_Configuring && RM_configsExecuted && RM_profileExecuted)
		RequestFrame(RM_NotifyReady, RM_revision);
}

void RM_OnConfigsExecuted()
{
	RM_configsExecuted = true;
	RM_ScheduleReady();
}

static Action RM_ProfileExecuted(int args)
{
	if (args == 1 && GetCmdArgInt(1) == RM_revision && RM_state == LGO_Match_Configuring)
	{
		RM_profileExecuted = true;
		RM_ScheduleReady();
	}
	return Plugin_Handled;
}

static void RM_NotifyReady(int revision)
{
	if (revision != RM_revision || RM_state != LGO_Match_Configuring || !RM_profileExecuted || !RM_configsExecuted) return;
#if MODULE_CVARSETTINGS
	CVS_Commit();
	if (revision != RM_revision) return;
#endif
	RM_state = LGO_Match_Ready;
	char config[PLATFORM_MAX_PATH];
	Configs_GetName(config, sizeof(config));
	Call_StartForward(RM_ready);
	Call_PushString(config);
	Call_Finish();
}

// The first load already replaces Confogl, before profile tracking starts.
// Keep the original through all replacements, including the final refresh.
static void RM_HoldBotGame()
{
	char original[64];
	RM_hOriginalBotGame.GetString(original, sizeof(original));
	if (!original[0])
	{
		RM_hSbAllBotGame.GetString(original, sizeof(original));
		RM_hOriginalBotGame.SetString(original);
	}
	PM_SetIfChanged(RM_hSbAllBotGame, "1");
}

static void RM_RestoreBotGame()
{
	char original[64];
	RM_hOriginalBotGame.GetString(original, sizeof(original));
	if (!original[0]) return;
	RM_hOriginalBotGame.SetString("");
	PM_SetIfChanged(RM_hSbAllBotGame, original);
}

static void RM_Match_Load(bool automatic = false)
{
	if (RM_bDebugEnabled || IsDebugEnabled())
	{
		LogMessage("[%s] Match Load", RM_MODULE_NAME);
	}

	if (!RM_bIsPluginsLoaded && !RM_HasPluginManager(0))
	{
		return;
	}

	RM_HoldBotGame();
	char sBuffer[128];

	if (!RM_bIsPluginsLoaded)
	{
		if (RM_bDebugEnabled || IsDebugEnabled())
		{
			LogMessage("[%s] Loading plugins and reload self", RM_MODULE_NAME);
		}

		delete RM_autoLoadTimer;
		RM_state = LGO_Match_Loading;
		RM_hReloaded.SetInt(automatic ? RM_AUTOLOAD_HANDOFF : 1);
		RM_blockJoinsUntil = 0.0;
		if (automatic && RM_hDoRestart.BoolValue) RM_CloseAutoLoadJoins();
		RM_hConfigFile_Plugins.GetString(sBuffer, sizeof(sBuffer));

		char sPieces[32][256];
		int	 iNumPieces = ExplodeString(sBuffer, ";", sPieces, sizeof(sPieces), sizeof(sPieces[]));

		// Unlocking and Unloading Plugins (plugin_manager, last to first loaded, keeping protected plugins).
		ServerCommand("pm_unload_plugins");

		// Loading Plugins.
		for (int i = 0; i < iNumPieces; i++)
		{
			ExecuteCfg(sPieces[i]);
		}

		return;
	}

	bool first = !RM_IsLoaded();
	RM_revision++;
	RM_profileExecuted = false;
	RM_hConfigFile_On.GetString(sBuffer, sizeof(sBuffer));
	if (ExecuteCfg(sBuffer))
	{
		RM_profileQueued = true;
#if MODULE_CVARSETTINGS
		if (first) CVS_BeginMatch();
#endif
		ServerCommand("confogl_match_configured %d", RM_revision);
	}
	else
	{
#if MODULE_CVARSETTINGS
		if (first) CVS_CancelChange();
#endif
		LogError("[%s] Match configuration %s was not queued.", RM_MODULE_NAME, sBuffer);
	}

	if (!first) return;

	RM_state = LGO_Match_Configuring;
	IsPluginEnabled(true, true);
	CPrintToChatAll("{blue}[{default}Confogl{blue}]{default} Match mode loaded!");

	char map[PLATFORM_MAX_PATH];
	RM_hChangeMap.GetString(map, sizeof(map));
	RM_hChangeMap.SetString("");
	if (RM_hDoRestart.BoolValue)
	{
		if (map[0])
			CPrintToChatAll("{blue}[{default}Confogl{blue}]{default} Changing map to {green}%s{default}!", map);
		else
		{
			GetCurrentMap(map, sizeof(map));
			CPrintToChatAll("{blue}[{default}Confogl{blue}]{default} Restarting map!");
		}
		RM_state = LGO_Match_Restarting;
		if (automatic) RM_CloseAutoLoadJoins();
		DataPack data;
		RM_restartTimer = CreateDataTimer(MAPRESTARTTIME, RM_Match_MapRestart_Timer, data, TIMER_FLAG_NO_MAPCHANGE);
		data.WriteString(map);
	}

	// The replacement instance is still in OnPluginStart. Optional consumers
	// can only call our natives after SourceMod has finished binding them.
	RequestFrame(RM_NotifyLoaded, RM_revision);
}

static void RM_NotifyLoaded(int revision)
{
	if (revision != RM_revision || !RM_IsLoaded()) return;
	Call_StartForward(RM_hFwdMatchLoad);
	Call_Finish();
}

/*
	plugin_manager.smx does the unloading when a match loads, unloads or changes.
	Without it a match wouldn't load properly, so match loads and changes are refused instead.
*/
static bool RM_HasPluginManager(int client)
{
	if (CommandExists("pm_unload_plugins"))
	{
		return true;
	}

	LogError("[%s] plugin_manager.smx isn't loaded, match modes can't load, unload or change without it.", RM_MODULE_NAME);

	if (client > 0 && IsClientInGame(client))
	{
		CPrintToChat(client, "{blue}[{default}Confogl{blue}]{default} {olive}plugin_manager.smx{default} is required to load or change match modes.");
	}
	else {
		PrintToServer("[Confogl] plugin_manager.smx is required to load or change match modes.");
	}

	return false;
}

static void RM_Match_Unload(LGO_UnloadReason reason)
{
	if (!RM_IsLoaded()) return;
	RM_state = LGO_Match_Unloading;
	RM_blockJoinsUntil = 0.0;
	RM_revision++;
	delete RM_restartTimer;
	RM_CancelAutoUnload();
	RM_bIsPluginsLoaded = false;
	RM_profileQueued = false;
	Configs_ClearProfile();
	// Releasing sb_all_bot_game here would reset engine ConVars before the off CFG.
	if (reason != LGO_Unload_Change) RM_hFinishing.SetInt(1);
	IsPluginEnabled(true, false);

	Call_StartForward(RM_hFwdMatchUnload);
	Call_Finish();

	Call_StartForward(RM_unloadedEx);
	Call_PushCell(reason);
	Call_Finish();
	CPrintToChatAll("{blue}[{default}Confogl{blue}]{default} Match mode unloaded!");

	// The off CFG resets the outgoing rules before requesting the plugin transition.
	char config[128];
	RM_hConfigFile_Off.GetString(config, sizeof(config));
	bool manager = RM_HasPluginManager(0);
#if MODULE_CVARSETTINGS
	if (manager && reason == LGO_Unload_Change) CVS_PrepareChange();
#endif
	if (!ExecuteCfg(config))
	{
		LogError("[%s] Off config %s was not queued. Refreshing the plugin set.", RM_MODULE_NAME, config);
		if (manager) ServerCommand("pm_unload_plugins refresh");
	}
	if (!manager)
	{
		if (reason == LGO_Unload_Change)
		{
			RM_hChangeMatch.SetString("");
			RM_hChangeMap.SetString("");
			RM_hFinishing.SetInt(1);
		}
		// No replacement instance will arrive. Let the queued off CFG run first.
		RequestFrame(RM_FinishUnload);
	}
}

static void RM_FinishUnload()
{
	// A map boundary can advance RM_revision while the server is shutting down.
	if (RM_state != LGO_Match_Unloading || !RM_hFinishing.BoolValue) return;
	RM_hFinishing.SetInt(0);
	RM_state = LGO_Match_Unloaded;
	RM_RestoreBotGame();
}

// Optional Hibernation Manager forward. Other consumers still control their own veto.
public Action L4D2_OnHibernationEnter_Pre()
{
	return RM_state == LGO_Match_Unloaded ? Plugin_Continue : Plugin_Handled;
}

static Action RM_Match_MapRestart_Timer(Handle hTimer, DataPack hDp)
{
	if (hTimer != RM_restartTimer || RM_state != LGO_Match_Restarting) return Plugin_Stop;
	RM_restartTimer = null;
	ServerCommand("sm plugins load_lock");	  // rework

	if (RM_bDebugEnabled || IsDebugEnabled())
	{
		LogMessage("[%s] Restarting map...", RM_MODULE_NAME);
	}

	char sMap[PLATFORM_MAX_PATH];
	hDp.Reset();
	hDp.ReadString(sMap, sizeof(sMap));

	ForceChangeLevel(sMap, "Match restart");

	return Plugin_Stop;
}

enum MatchRequestResult
{
	MatchRequest_Accepted,
	MatchRequest_Busy,
	MatchRequest_NoManager,
	MatchRequest_BadMap,
	MatchRequest_BadProfile
};

static MatchRequestResult RM_Request(const char[] config, const char[] map, bool change, int client, bool automatic = false)
{
	if (RM_hChangeMap == null) return MatchRequest_Busy;
	if (change ? !RM_IsLoaded() : RM_state != LGO_Match_Unloaded) return MatchRequest_Busy;
	if (!RM_HasPluginManager(client)) return MatchRequest_NoManager;

	char target[PLATFORM_MAX_PATH];
	if (!RM_ResolveMap(map, target, sizeof(target)))
		return MatchRequest_BadMap;
	// A change must execute the current profile's off config, not the next one.
	if (change)
	{
		char path[PLATFORM_MAX_PATH];
		if (!Configs_ProfilePath(config, path, sizeof(path))) return MatchRequest_BadProfile;
		RM_hChangeMatch.SetString(config);
	}
	else if (!config[0] || !SetCustomCfg(config)) return MatchRequest_BadProfile;

	RM_hChangeMap.SetString(target);
	if (change) RM_Match_Unload(LGO_Unload_Change);
	else
	{
		if (!automatic) CPrintToChatAll("{blue}[{default}Confogl{blue}]{default} Loading '{olive}%s{default}'.", config);
		RM_Match_Load(automatic);
	}
	return MatchRequest_Accepted;
}

static Action RM_Cmd_Request(int client, int args, bool change)
{
	if (args < 1 || args > 2)
	{
		ReplyToCommand(client, "[Confogl] Specify a config and an optional map.");
		return Plugin_Handled;
	}
	char config[129], map[PLATFORM_MAX_PATH + 1];
	GetCmdArg(1, config, sizeof(config));
	if (args == 2) GetCmdArg(2, map, sizeof(map));
	switch (RM_Request(config, map, change, client))
	{
		case MatchRequest_BadProfile: ReplyToCommand(client, "[Confogl] Config %s not found!", config);
		case MatchRequest_BadMap: ReplyToCommand(client, "[Confogl] Map %s not found!", map);
	}
	return Plugin_Handled;
}

static Action RM_Cmd_ForceMatch(int client, int args)
{
	return RM_Cmd_Request(client, args, false);
}

static Action RM_CMD_ChangeMatch(int client, int args)
{
	return RM_Cmd_Request(client, args, true);
}

static Action RM_Cmd_ResetMatch(int client, int args)
{
	RM_Match_Unload(LGO_Unload_Reset);
	return Plugin_Handled;
}

void RM_CancelAutoUnload()
{
	delete RM_emptyTimer;
	RM_nextCheck = 0.0;
	RM_deferUntil = 0.0;
}

static void RM_ScheduleEmptyCheck(float delay)
{
	RM_nextCheck = GetTickedTime() + delay;
	RM_emptyTimer = CreateTimer(delay, RM_MatchResetTimer);
}

void RM_OnClientDisconnect(int client)
{
	if (IsFakeClient(client)) return;
	RM_joining[client] = false;
	if (RM_autoLoadTimer != null && !RM_HasReadyHuman(client)) delete RM_autoLoadTimer;
	if (!RM_IsLoaded() || RM_emptyTimer != null) return;
	// The disconnecting client still counts as connected in this callback.
	for (int i = 1; i <= MaxClients; i++)
		if (i != client && IsClientConnected(i) && !IsFakeClient(i)) return;

	RM_ScheduleEmptyCheck(RESETMINTIME);
	RM_deferUntil = RM_nextCheck + RM_maxDefer.FloatValue;
}

static Action RM_MatchResetTimer(Handle timer)
{
	if (timer != RM_emptyTimer) return Plugin_Stop;
	RM_emptyTimer = null;
	if (!RM_IsLoaded() || IsHumansOnServer()) return Plugin_Stop;

	Action decision = Plugin_Continue;
	if (GetTickedTime() < RM_deferUntil)
	{
		Call_StartForward(RM_beforeAutoUnload);
		Call_Finish(decision);
		// A consumer can explicitly unload the match inside its callback.
		if (!RM_IsLoaded() || IsHumansOnServer()) return Plugin_Stop;
		if (decision >= Plugin_Handled)
		{
			float left = RM_deferUntil - GetTickedTime();
			if (left > 0.0)
			{
				RM_ScheduleEmptyCheck(left < RM_RECHECK_SECONDS ? left : RM_RECHECK_SECONDS);
				return Plugin_Stop;
			}
		}
	}

	RM_Match_Unload(LGO_Unload_Empty);
	return Plugin_Stop;
}

static int native_IsMatchModeLoaded(Handle plugin, int numParams)
{
	return RM_IsLoaded();
}

static int RM_NativeState(Handle plugin, int numParams)
{
	return view_as<int>(RM_state);
}

static int RM_NativeIsReady(Handle plugin, int numParams)
{
	return RM_state == LGO_Match_Ready;
}

static int RM_NativeRemaining(Handle plugin, int numParams)
{
	if (RM_emptyTimer == null) return -1;
	float left = RM_nextCheck - GetTickedTime();
	return left > 0.0 ? RoundToCeil(left) : 0;
}

static bool RM_GetAutoLoadSetting(ConVar setting, int limit)
{
	int size = GetNativeCell(2);
	if (setting == null || size <= 0) return false;

	char value[PLATFORM_MAX_PATH + 1];
	setting.GetString(value, sizeof(value));
	int length = strlen(value);
	if (length >= limit || length >= size)
	{
		SetNativeString(1, "", size);
		return false;
	}
	return SetNativeString(1, value, size) == SP_ERROR_NONE;
}

static int RM_NativeGetAutoLoadConfig(Handle plugin, int numParams)
{
	return RM_GetAutoLoadSetting(RM_hAutoCfg, 128);
}

static int RM_NativeGetAutoLoadMap(Handle plugin, int numParams)
{
	return RM_GetAutoLoadSetting(RM_hAutoMap, PLATFORM_MAX_PATH);
}

static int RM_NativeSetAutoLoadConfig(Handle plugin, int numParams)
{
	char config[128], path[PLATFORM_MAX_PATH];
	int length;
	GetNativeStringLength(1, length);
	if (RM_hAutoCfg == null || length >= sizeof(config)) return false;
	GetNativeString(1, config, sizeof(config));
	if (config[0] && !Configs_ProfilePath(config, path, sizeof(path))) return false;
	RM_hAutoCfg.SetString(config);
	return true;
}

static int RM_NativeSetAutoLoadMap(Handle plugin, int numParams)
{
	char map[PLATFORM_MAX_PATH], target[PLATFORM_MAX_PATH];
	int length;
	GetNativeStringLength(1, length);
	if (RM_hAutoMap == null || length >= sizeof(map)) return false;
	GetNativeString(1, map, sizeof(map));
	if (!RM_ResolveMap(map, target, sizeof(target))) return false;
	RM_hAutoMap.SetString(target);
	return true;
}

static int RM_NativeLoad(Handle plugin, int numParams)
{
	char config[128], map[PLATFORM_MAX_PATH];
	int length;
	GetNativeStringLength(1, length);
	if (length < 1 || length >= sizeof(config)) return false;
	GetNativeString(1, config, sizeof(config));
	if (numParams > 1)
	{
		GetNativeStringLength(2, length);
		if (length >= sizeof(map)) return false;
		GetNativeString(2, map, sizeof(map));
	}
	return RM_Request(config, map, false, 0) == MatchRequest_Accepted;
}

static int RM_NativeUnload(Handle plugin, int numParams)
{
	if (!RM_IsLoaded() || !RM_HasPluginManager(0)) return false;
	RM_Match_Unload(LGO_Unload_Native);
	return true;
}
