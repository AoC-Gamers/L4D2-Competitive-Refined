/*

This version of Boss Percents was designed to work with my custom Ready Up plugin.
It's designed so when boss percentages are changed, it will edit the already existing
Ready Up footer, rather then endlessly stacking them ontop of one another.

It was also created so that my Witch Toggler plugin can properly display if the witch is disabled
or not on both the ready up menu aswell as when using the !boss commands.

I tried my best to comment everything so it can be very easy to understand what's going on. Just in case you want to
do some personalization for your server or config. It will also come in handy if somebody finds a bug and I need to figure
out what's going on :D Kinda makes my other plugins look bad huh :/

*/

#pragma semicolon 1
#pragma newdecls required

// Room for color tags before colors.inc converts them to single bytes.
#define MAX_MESSAGE_LENGTH 320
#include <colors>
#include <left4dhooks>
#include "l4d_boss_percent/l4d2_survivor_progress.sp"
#include <sourcemod>
#define L4D2_BOSS_PERCENTS_PROVIDER
#include "include/l4d2_boss_percents.inc"
#define L4D2UTIL_STOCKS_ONLY
#include <l4d2util_rounds>
#undef REQUIRE_PLUGIN
#include <confogl>
#include <readyup>
#include <witch_and_tankifier>

#define PLUGIN_VERSION "3.4.0"

public Plugin myinfo =
{
	name        = "[L4D2] Boss Percents/Vote Boss Hybrid",
	author      = "Spoon, Forgetest, CanadaRox, Visor",
	version     = PLUGIN_VERSION,
	description = "Displays Boss Flows on Ready-Up and via command. Remade for NextMod.",
	url         = "https://github.com/spoon-l4d2"
};

enum struct PluginRuntimeState
{
	int previousMapStart;
	bool awaitingConfigs;
	bool needsInitialSample;
	bool refreshPending; // A pause can replace the refresh timer with a new round sample.
	bool hasConfogl;
	bool hasReadyUp;
	bool hasWitchAndTankifier;
	bool modeChangesEnabled;
	bool mapReady;
	bool coop;
	bool coopLayoutVerified;
	bool roundStarted;
	bool announcePending;
	bool announced;
}

PluginRuntimeState g_Runtime;
GlobalForward g_hBossPercentsUpdated;
GlobalForward g_PredictionChanged;
GlobalForward g_EncounterChanged;

public APLRes AskPluginLoad2(Handle myself, bool late, char[] error, int err_max)
{
	g_Runtime.needsInitialSample = late;
	CreateNative("SetTankDisabled", Native_SetTankDisabled);                // Other plugins can use this to set the tank as "disabled" on the ready up, and when the !boss command is used - YOU NEED TO SET THIS EVERY MAP
	CreateNative("SetWitchDisabled", Native_SetWitchDisabled);              // Other plugins can use this to set the witch as "disabled" on the ready up, and when the !boss command is used - YOU NEED TO SET THIS EVERY MAP
	CreateNative("UpdateBossPercents", Native_UpdateBossPercents);          // Used for other plugins to update the boss percentages
	CreateNative("GetStoredTankPercent", Native_GetStoredTankPercent);      // Used for other plugins to get the stored tank percent
	CreateNative("GetStoredWitchPercent", Native_GetStoredWitchPercent);    // Used for other plugins to get the stored witch percent
	CreateNative("GetReadyUpFooterIndex", Native_GetReadyUpFooterIndex);    // Used for other plugins to get the ready footer index of the boss percents
	CreateNative("RefreshBossPercentReadyUp", Native_RefreshReadyUp);       // Used for other plugins to refresh the boss percents on the ready up
	CreateNative("IsDarkCarniRemix", Native_IsDarkCarniRemix);              // Used for other plugins to check if the current map is Dark Carnival: Remix (It tends to break things when it comes to bosses)

	RegisterEncounterNatives();

	g_hBossPercentsUpdated = new GlobalForward("L4D2_OnBossPercentsUpdated", ET_Ignore, Param_Cell, Param_Cell);
	g_PredictionChanged = new GlobalForward("L4D2_OnBossPredictionChanged", ET_Ignore, Param_Cell);
	g_EncounterChanged = new GlobalForward("L4D2_OnBossEncounterChanged", ET_Ignore, Param_Cell, Param_Cell, Param_Cell);

	RegPluginLibrary(L4D2_BOSS_PERCENTS_LIBRARY);
	return APLRes_Success;
}

// ConVars
ConVar g_hCvarGlobalPercent;    // Determines if Percents will be displayed to entire team when boss percentage command is used
ConVar g_hCvarTankPercent;      // Determines if Tank Percents will be displayed on ready-up and when boss percentage command is used
ConVar g_hCvarWitchPercent;     // Determines if Witch Percents will be displayed on ready-up and when boss percentage command is used

// ConVar Storages
bool g_bCvarGlobalPercent;
bool g_bCvarTankPercent;
bool g_bCvarWitchPercent;

Handle g_hPercentTimer;
Handle g_hRefreshTimer;
Handle g_hUpdateFooterTimer;
int g_iReadyUpFooterIndex = -1;
char g_sCurrentMap[64];
bool g_bWitchDisabled;
bool g_bTankDisabled;
bool g_bIsRemix;

// Remix reports its own spawn positions. Keep them across the halftime switch.
int g_iRemixTank = -1;
int g_iRemixWitch = -1;
int g_iTankPercent = -1;
int g_iWitchPercent = -1;
char g_sWitchString[32];
char g_sTankString[32];

int g_iLastForwardTankPercent = -1;
int g_iLastForwardWitchPercent = -1;

// Survivor progress
ConVar g_cvBossBuffer;

bool IsSupportedMode(int mode)
{
	return mode == GAMEMODE_COOP || mode == GAMEMODE_VERSUS;
}

void RegisterProgressCommands()
{
	g_cvBossBuffer = FindConVar("versus_boss_buffer");
	RegConsoleCmd("sm_cur", CurrentCmd);
	RegConsoleCmd("sm_current", CurrentCmd);
}

Action CurrentCmd(int client, int args)
{
	// Progress is independent of the Confogl handoff and the first boss sample.
	if (client && IsSupportedMode(L4D_GetGameModeType()) && IsClientInGame(client))
		PrintCurrent(client);

	return Plugin_Handled;
}

void PrintCurrent(int client)
{
	int percent = GetSurvivorProgressPercent(g_cvBossBuffer);
	if (percent < 0)
		CPrintToChat(client, "%t %t", "TagCurrent", "CurrentUnavailable");
	else
		CPrintToChat(client, "%t %t", "TagCurrent", "Current", percent);
}

#include "l4d_boss_percent/static_spawns.sp"
#include "l4d_boss_percent/coop.sp"
#include "l4d_boss_percent/encounters.sp"

public void OnPluginStart()
{
	LoadTranslations("l4d_boss_percent.phrases");

	// ConVars
	g_hCvarGlobalPercent = CreateConVar("l4d_global_percent", "0", "Display boss percentages to entire team when using commands");    // Sets if Percents will be displayed to entire team when boss percentage command is used
	g_hCvarTankPercent   = CreateConVar("l4d_tank_percent", "1", "Display Tank flow percentage in chat");                             // Sets if Tank Percents will be displayed on ready-up and when boss percentage command is used
	g_hCvarWitchPercent  = CreateConVar("l4d_witch_percent", "1", "Display Witch flow percentage in chat");                           // Sets if Witch Percents will be displayed on ready-up and when boss percentage command is used

	g_hCvarGlobalPercent.AddChangeHook(OnConVarChanged);
	g_hCvarTankPercent.AddChangeHook(OnConVarChanged);
	g_hCvarWitchPercent.AddChangeHook(OnConVarChanged);

	GetCvars();

	// Commands
	RegisterProgressCommands();
	RegConsoleCmd("sm_boss", BossCmd);     // Used to see percentages of both bosses
	RegConsoleCmd("sm_tank", BossCmd);     // Used to see percentages of both bosses
	RegConsoleCmd("sm_witch", BossCmd);    // Used to see percentages of both bosses

	// Hooks/Events
	HookEvent("nav_blocked", NavBlocked, EventHookMode_PostNoCopy);
	HookEvent("tank_spawn", TankSpawnEvent);
	HookEvent("witch_spawn", WitchSpawnEvent);
	HookEvent("player_death", TankDeathEvent);
	HookEvent("witch_killed", WitchKilledEvent);
	HookEvent("player_left_start_area", LeftStartAreaEvent, EventHookMode_PostNoCopy);    // Called when a player has left the saferoom
	HookEvent("round_start", RoundStartEvent, EventHookMode_PostNoCopy);                  // When a new round starts (2 rounds in 1 map -- this should be called twice a map)
	HookEvent("player_say", DKRWorkaround, EventHookMode_Post);                           // Called when a message is sent in chat. Used to grab the Dark Carnival: Remix boss percentages.
}

void OnConVarChanged(ConVar convar, const char[] oldValue, const char[] newValue)
{
	GetCvars();
	UpdateReadyUpFooter();
}

void GetCvars()
{
	g_bCvarGlobalPercent = g_hCvarGlobalPercent.BoolValue;
	g_bCvarTankPercent   = g_hCvarTankPercent.BoolValue;
	g_bCvarWitchPercent  = g_hCvarWitchPercent.BoolValue;
}

// Natives


// Allows other plugins to update boss percentages
int Native_UpdateBossPercents(Handle plugin, int numParams)
{
	if (g_Runtime.coop)
		RefreshCoopAreas();
	else if (g_Runtime.mapReady)
	{
		g_Runtime.refreshPending = true;
		InvalidateEncounters();
		// An early vote must leave the post-adjustment round sample in place.
		if (g_hRefreshTimer == null)
			g_hRefreshTimer = CreateTimer(0.1, RefreshRequestedPercents, _, TIMER_FLAG_NO_MAPCHANGE);
	}

	return 1;
}

void RefreshCoopAreas()
{
	InvalidateEncounters();
	delete g_ThreatAreaIds;
	StartActivation();
}

// Used for other plugins to check if the current map is Dark Carnival: Remix (It tends to break things when it comes to bosses)
int Native_IsDarkCarniRemix(Handle plugin, int numParams)
{
	return g_bIsRemix && IsSupportedMode(L4D_GetGameModeType());
}

// Other plugins can use this to set the witch as "disabled" on the ready up, and when the !boss command is used
// YOU NEED TO SET THIS EVERY MAP
int Native_SetWitchDisabled(Handle plugin, int numParams)
{
	if (!IsSupportedMode(L4D_GetGameModeType()))
		return false;

	g_bWitchDisabled = view_as<bool>(GetNativeCell(1));
	InvalidateEncounters();
	UpdateReadyUpFooter();

	return 1;
}

// Other plugins can use this to set the tank as "disabled" on the ready up, and when the !boss command is used
// YOU NEED TO SET THIS EVERY MAP
int Native_SetTankDisabled(Handle plugin, int numParams)
{
	if (!IsSupportedMode(L4D_GetGameModeType()))
		return false;

	g_bTankDisabled = view_as<bool>(GetNativeCell(1));
	InvalidateEncounters();
	UpdateReadyUpFooter();

	return 1;
}

// Used for other plugins to get the stored witch percent
int Native_GetStoredWitchPercent(Handle plugin, int numParams)
{
	return g_iWitchPercent;
}

// Used for other plugins to get the stored tank percent
int Native_GetStoredTankPercent(Handle plugin, int numParams)
{
	return g_iTankPercent;
}

// Used for other plugins to get the ready footer index of the boss percents
int Native_GetReadyUpFooterIndex(Handle plugin, int numParams)
{
	return g_Runtime.hasReadyUp ? g_iReadyUpFooterIndex : -1;
}

int Native_RefreshReadyUp(Handle plugin, int numParams)
{
	if (!g_Runtime.hasReadyUp || !IsSupportedMode(L4D_GetGameModeType()))
		return false;

	UpdateReadyUpFooter();
	return true;
}

public void OnAllPluginsLoaded()
{
	RefreshProviders();
}

void RefreshProviders()
{
	g_Runtime.hasConfogl = LibraryExists(CONFOGL_LIBRARY);
	g_Runtime.hasReadyUp = LibraryExists(READYUP_LIBRARY);
	g_Runtime.hasWitchAndTankifier = LibraryExists(WITCH_AND_TANKIFIER_LIBRARY);
	if (!g_Runtime.hasReadyUp)
		g_iReadyUpFooterIndex = -1;
}

public void OnPluginPauseChange(bool pause)
{
	if (pause)
	{
		StopEncounterWatch();
		// One-shot timers can expire without running their callbacks while paused.
		CancelBossTimers();
		if (g_Runtime.coop)
			ResetActivation(true);
		return;
	}

	RefreshProviders();
	GetCvars();
	if (!L4D_HasMapStarted())
	{
		ResetBossMap(false);
		return;
	}
	CacheCurrentMap(true);
	if (!g_Runtime.modeChangesEnabled)
	{
		// Recover a missed standalone configuration or Ready, never a profile unload.
		if (!g_Runtime.awaitingConfigs && !(g_Runtime.hasConfogl && LGO_IsMatchReady()))
			return;
		g_Runtime.needsInitialSample = true;
		if (LGO_CanInitializeMap(g_Runtime.hasConfogl))
			InitializeBossMap(L4D_GetGameModeType());
		return;
	}
	if (!LGO_CanInitializeMap(g_Runtime.hasConfogl))
	{
		// The replacement profile will initialize through its ready forward.
		ResetBossMap(true);
		return;
	}

	int mode = L4D_GetGameModeType();
	if (!g_Runtime.mapReady || mode != (g_Runtime.coop ? GAMEMODE_COOP : GAMEMODE_VERSUS))
	{
		L4D_OnGameModeChange(mode);
		return;
	}

	StartEncounterWatch();
	if (g_Runtime.coop)
		RefreshCoopAreas();
	else
		ScheduleBossUpdate(1.0);
}

public void OnLibraryRemoved(const char[] name)
{
	if (StrEqual(name, CONFOGL_LIBRARY))
		g_Runtime.hasConfogl = false;
	else if (StrEqual(name, READYUP_LIBRARY))
	{
		g_Runtime.hasReadyUp = false;
		g_iReadyUpFooterIndex = -1;
	}
	else if (StrEqual(name, WITCH_AND_TANKIFIER_LIBRARY))
		g_Runtime.hasWitchAndTankifier = false;
}

public void OnLibraryAdded(const char[] name)
{
	if (StrEqual(name, CONFOGL_LIBRARY))
		g_Runtime.hasConfogl = true;
	else if (StrEqual(name, READYUP_LIBRARY))
		g_Runtime.hasReadyUp = true;
	else if (StrEqual(name, WITCH_AND_TANKIFIER_LIBRARY))
		g_Runtime.hasWitchAndTankifier = true;
}

public void OnMapStart()
{
	CacheCurrentMap(false);
}

void CacheCurrentMap(bool resuming)
{
	char map[sizeof(g_sCurrentMap)];
	GetCurrentMap(map, sizeof(map));

	// The newest history entry also changes when the same level is reloaded.
	int previousStart;
	if (GetMapHistorySize() > 0)
	{
		char unused[1];
		GetMapHistory(0, unused, sizeof(unused), unused, sizeof(unused), previousStart);
	}

	if (resuming)
	{
		if (previousStart == g_Runtime.previousMapStart && StrEqual(map, g_sCurrentMap, false))
			return;

		// SourceMod skipped the map forwards during the pause.
		ResetBossMap(false);
	}

	g_Runtime.previousMapStart = previousStart;
	g_Runtime.awaitingConfigs = true;
	strcopy(g_sCurrentMap, sizeof(g_sCurrentMap), map);
	g_bIsRemix = IsDKR();
}

public void OnConfigsExecuted()
{
	// Plugin Manager may load us before the replacement Confogl instance.
	if (LGO_CanInitializeMap(g_Runtime.hasConfogl))
		InitializeBossMap(L4D_GetGameModeType());
}

public void LGO_OnMatchModeReady(const char[] config)
{
	InitializeBossMap(L4D_GetGameModeType());
}

public void L4D_OnGameModeChange(int gamemode)
{
	// Left4DHooks also announces the initial mode before map configuration.
	if (!g_Runtime.modeChangesEnabled)
		return;
	if (g_Runtime.mapReady && gamemode == (g_Runtime.coop ? GAMEMODE_COOP : GAMEMODE_VERSUS))
		return;

	ResetBossMap(true);
	if (LGO_CanInitializeMap(g_Runtime.hasConfogl))
		InitializeBossMap(gamemode);
}

void InitializeBossMap(int mode)
{
	// A configured map can switch from an unsupported mode to Coop or Versus.
	g_Runtime.awaitingConfigs = false;
	g_Runtime.modeChangesEnabled = true;
	if (g_Runtime.mapReady || !IsSupportedMode(mode))
		return;

	g_Runtime.mapReady = true;
	StartEncounterWatch();
	InvalidateEncounters();
	g_Runtime.coop = mode == GAMEMODE_COOP;
	if (g_Runtime.coop)
		InitializeCoop();
	// A late load or a same-map switch can miss round_start entirely.
	if (g_Runtime.roundStarted || g_Runtime.needsInitialSample)
		ScheduleBossUpdate(g_Runtime.roundStarted ? 5.0 : 1.0);
	g_Runtime.needsInitialSample = false;
}

public void LGO_OnMatchModeUnloaded()
{
	// The replacement profile may become ready without restarting the map.
	ResetBossMap(true);
}

public void OnMapEnd()
{
	g_bIsRemix = false;
	ResetBossMap(false);
}

void ResetBossMap(bool sameMap)
{
	if (sameMap && g_Runtime.hasReadyUp && g_iReadyUpFooterIndex >= 0 && IsInReady())
		EditFooterStringAtIndex(g_iReadyUpFooterIndex, "");

	g_Runtime.awaitingConfigs = false;
	g_Runtime.modeChangesEnabled = false;
	bool wasReady = g_Runtime.mapReady;
	StopEncounterWatch();
	g_Runtime.mapReady = false;
	g_Runtime.coop = false;
	g_Runtime.coopLayoutVerified = false;
	g_Runtime.needsInitialSample = sameMap;
	g_Runtime.roundStarted = false;
	ResetRound(wasReady);
	g_iRemixTank = -1;
	g_iRemixWitch = -1;
	g_bTankDisabled = false;
	g_bWitchDisabled = false;
}

void CancelBossTimers()
{
	delete g_hPercentTimer;
	delete g_hRefreshTimer;
	delete g_hUpdateFooterTimer;
}

void ResetRound(bool notify = true)
{
	g_Runtime.refreshPending = false;
	ResetEncounters();
	g_Train.Reset();
	g_Bride.Reset();
	ResetCoopAttempt();
	CancelBossTimers();
	g_iReadyUpFooterIndex = -1;
	g_Runtime.announcePending = false;
	g_Runtime.announced = false;
	g_iTankPercent = -1;
	g_iWitchPercent = -1;
	// Publish removals once when leaving an active mode. Idle resets have no listeners to update.
	if (notify)
		BroadcastBossPercentsUpdated();
}

void RoundStartEvent(Event event, const char[] name, bool dontBroadcast)
{
	if (!IsSupportedMode(L4D_GetGameModeType()))
		return;

	ResetRound();
	g_Runtime.roundStarted = true;
	if (g_Runtime.coop)
		StartActivation();
	// Tankifier adjusts the spawns asynchronously after round_start.
	ScheduleBossUpdate(5.0);
}

public void OnReadyUpInitiate()
{
	// ReadyUp clears its footer on every new preparation phase.
	g_iReadyUpFooterIndex = -1;
	UpdateReadyUpFooter();
}

void LeftStartAreaEvent(Event event, const char[] name, bool dontBroadcast)
{
	if (!g_Runtime.hasReadyUp)
		AnnounceBosses();
}

public void OnRoundIsLive()
{
	delete g_hUpdateFooterTimer;
	g_iReadyUpFooterIndex = -1;
	// A fast countdown or a last-second vote can finish before the timer.
	if (g_Runtime.mapReady && (g_hPercentTimer != null || g_hRefreshTimer != null))
	{
		delete g_hPercentTimer;
		delete g_hRefreshTimer;
		RefreshBossPercents();
	}
	AnnounceBosses();
}

void AnnounceBosses()
{
	if (g_Runtime.coop || g_Runtime.announced || L4D_GetGameModeType() != GAMEMODE_VERSUS)
		return;

	if (!g_Runtime.mapReady || g_hPercentTimer != null || g_hRefreshTimer != null
		|| (g_iTankPercent < 0 && g_iWitchPercent < 0))
	{
		g_Runtime.announcePending = true;
		return;
	}

	g_Runtime.announcePending = false;
	g_Runtime.announced = true;
	PrintBossPercents();
}

bool IsDKR()
{
	return StrEqual(g_sCurrentMap, "dkr_m1_motel")
		|| StrEqual(g_sCurrentMap, "dkr_m2_carnival")
		|| StrEqual(g_sCurrentMap, "dkr_m3_tunneloflove")
		|| StrEqual(g_sCurrentMap, "dkr_m4_ferris")
		|| StrEqual(g_sCurrentMap, "dkr_m5_stadium");
}

// Finds a percentage from a string
int GetPercentageFromText(const char[] text)
{
	int end = FindCharInString(text, '%');
	if (end < 1)
		return -1;

	int start = end;
	while (start > 0 && IsCharNumeric(text[start - 1]))
		start--;

	int digits = end - start;
	if (digits < 1 || digits > 3 || (start > 0 && (text[start - 1] == '-' || text[start - 1] == '.')))
		return -1;

	char number[4];
	strcopy(number, digits + 1, text[start]);
	int percentage = StringToInt(number);
	return percentage <= 100 ? percentage : -1;
}

void DKRWorkaround(Event event, const char[] name, bool dontBroadcast)
{
	if (!g_bIsRemix || L4D_GetGameModeType() != GAMEMODE_VERSUS || event.GetInt("userid") != 0)
		return;

	char text[128];
	event.GetString("text", text, sizeof(text));
	// Map scripts can speak before the profile finishes loading.
	if (StoreRemixMessage(text))
		RefreshBossPercents();
}

// Ignore malformed or unrelated script messages without losing a previous value.
bool StoreRemixMessage(const char[] text)
{
	bool tank = StrContains(text, "The Tank", false) != -1;
	bool witch = StrContains(text, "The Witch", false) != -1;
	if (tank == witch)
		return false;

	int percent = GetPercentageFromText(text);
	if (percent < 0)
		return false;

	if (tank)
		g_iRemixTank = percent;
	else
		g_iRemixWitch = percent;
	return true;
}

void ScheduleBossUpdate(float delay)
{
	if (!g_Runtime.mapReady || g_Runtime.coop)
		return;

	delete g_hPercentTimer;
	g_hPercentTimer = CreateTimer(delay, GetBossPercents, _, TIMER_FLAG_NO_MAPCHANGE);
}

Action GetBossPercents(Handle timer)
{
	if (timer == null || timer != g_hPercentTimer)
		return Plugin_Stop;
	g_hPercentTimer = null;
	delete g_hRefreshTimer;
	RefreshBossPercents();
	return Plugin_Stop;
}

Action RefreshRequestedPercents(Handle timer)
{
	if (timer == null || timer != g_hRefreshTimer)
		return Plugin_Stop;
	g_hRefreshTimer = null;
	RefreshBossPercents();
	return Plugin_Stop;
}

public void L4D2_OnStaticBossFlowsCleared(bool tank, bool witch)
{
	if (!g_Runtime.mapReady || g_Runtime.coop || g_bIsRemix)
		return;

	// Preserve the other boss even if the Director already consumed its flag.
	if (tank && g_iTankPercent > 0)
		g_iTankPercent = 0;
	if (witch && g_iWitchPercent > 0)
		g_iWitchPercent = 0;
	BroadcastBossPercentsUpdated();
	UpdateReadyUpFooter();
}

public void L4D2_OnBossFlowsForced()
{
	ReadAdjustedBossFlows();
}

public void L4D2_OnBossFlowsResumed()
{
	// A long pause can outlast the round sample or an early player query.
	if (g_iTankPercent >= 0 || g_iWitchPercent >= 0)
		ReadAdjustedBossFlows();
}

void ReadAdjustedBossFlows()
{
	if (!g_Runtime.mapReady || g_Runtime.coop || g_bIsRemix)
		return;

	// Both flows were just written. A cleared flag here is an explicit zero.
	g_iTankPercent = g_iWitchPercent = 0;
	RefreshBossPercents();
}

void RefreshBossPercents()
{
	if (!g_Runtime.mapReady || g_Runtime.coop)
		return;

	if (g_bIsRemix)
	{
		g_iTankPercent = g_bTankDisabled ? 0 : g_iRemixTank;
		g_iWitchPercent = g_bWitchDisabled ? 0 : g_iRemixWitch;
	}
	else
	{
		int half = InSecondHalfOfRound() ? 1 : 0;
		g_iTankPercent = ReadBossPercent(L4D2Direct_GetVSTankToSpawnThisRound(half),
			L4D2Direct_GetVSTankFlowPercent(half), g_iTankPercent, g_bTankDisabled);
		g_iWitchPercent = ReadBossPercent(L4D2Direct_GetVSWitchToSpawnThisRound(half),
			L4D2Direct_GetVSWitchFlowPercent(half), g_iWitchPercent, g_bWitchDisabled);
	}

	// A synchronous read (live, force or resume) also completes a requested refresh.
	g_Runtime.refreshPending = false;
	BroadcastBossPercentsUpdated();
	UpdateReadyUpFooter();
	if (g_Runtime.announcePending)
		AnnounceBosses();
}

int ReadBossPercent(bool pending, float flow, int previous, bool disabled)
{
	if (pending)
		return RoundToNearest(flow * 100.0);

	// A consumed spawn loses its pending flag. Tankifier also zeroes the flow
	// when disabling a boss, including between an early read and the round sample.
	if ((g_Runtime.announced || g_Runtime.announcePending) && flow > 0.0 && !disabled && previous > 0)
		return previous;
	return 0;
}

void UpdateReadyUpFooter()
{
	if (!g_Runtime.mapReady || g_Runtime.coop || !g_Runtime.hasReadyUp || g_hUpdateFooterTimer != null)
		return;
	if ((g_iTankPercent < 0 && g_iWitchPercent < 0) || !IsInReady())
		return;

	g_hUpdateFooterTimer = CreateTimer(0.1, Timer_UpdateReadyUpFooter, _, TIMER_FLAG_NO_MAPCHANGE);
}

Action Timer_UpdateReadyUpFooter(Handle timer)
{
	if (timer == null || timer != g_hUpdateFooterTimer)
		return Plugin_Stop;
	g_hUpdateFooterTimer = null;
	if (g_Runtime.mapReady && g_Runtime.hasReadyUp && IsInReady())
	{
		char p_sTankString[40];
		char p_sWitchString[40];
		char p_sNewFooter[65];
		bool p_bStaticTank = !g_bIsRemix && g_Runtime.hasWitchAndTankifier && IsStaticTankMap();
		bool p_bStaticWitch = !g_bIsRemix && g_Runtime.hasWitchAndTankifier && IsStaticWitchMap();

		// Format our Tank String
		if (g_bCvarTankPercent && ReadVersusTrain())
		{
			char values[48];
			FormatVersusStatic(values, sizeof(values), LANG_SERVER, false);
			FormatEx(p_sTankString, sizeof(p_sTankString), "%T", "TankValues", LANG_SERVER, values);
		}
		else if (g_iTankPercent > 0)    // If Tank percent is not 0
		{
			FormatEx(p_sTankString, sizeof(p_sTankString), "%T", "TankOn", LANG_SERVER, g_iTankPercent);
		}
		else if (g_bTankDisabled)    // If another plugin has disabled the tank
		{
			FormatEx(p_sTankString, sizeof(p_sTankString), "%T", "TankDisabled", LANG_SERVER);
		}
		else if (p_bStaticTank)    // If current map contains static Tank
		{
			FormatEx(p_sTankString, sizeof(p_sTankString), "%T", "TankStatic", LANG_SERVER);
		}
		else    // There is no Tank (Flow = 0)
		{
			FormatEx(p_sTankString, sizeof(p_sTankString), "%T", "TankNone", LANG_SERVER);
		}

		// Format our Witch String
		if (g_bCvarWitchPercent && ReadVersusBride())
		{
			char values[48];
			FormatVersusStatic(values, sizeof(values), LANG_SERVER, true);
			FormatEx(p_sWitchString, sizeof(p_sWitchString), "%T", "WitchValues", LANG_SERVER, values);
		}
		else if (g_iWitchPercent > 0)    // If Witch percent is not 0
		{
			FormatEx(p_sWitchString, sizeof(p_sWitchString), "%T", "WitchOn", LANG_SERVER, g_iWitchPercent);
		}
		else if (g_bWitchDisabled)    // If another plugin has disabled the witch
		{
			FormatEx(p_sWitchString, sizeof(p_sWitchString), "%T", "WitchDisabled", LANG_SERVER);
		}
		else if (p_bStaticWitch)    // If current map contains static Witch
		{
			FormatEx(p_sWitchString, sizeof(p_sWitchString), "%T", "WitchStatic", LANG_SERVER);
		}
		else    // There is no Witch (Flow = 0)
		{
			FormatEx(p_sWitchString, sizeof(p_sWitchString), "%T", "WitchNone", LANG_SERVER);
		}

		// Combine our Tank and Witch strings together
		bool showTank = g_bCvarTankPercent && g_iTankPercent >= 0;
		bool showWitch = g_bCvarWitchPercent && g_iWitchPercent >= 0;
		if (showTank && showWitch)
		{
			FormatEx(p_sNewFooter, sizeof(p_sNewFooter), "%s, %s", p_sTankString, p_sWitchString);
		}
		else if (showWitch)
		{
			FormatEx(p_sNewFooter, sizeof(p_sNewFooter), "%s", p_sWitchString);
		}
		else if (showTank)
		{
			FormatEx(p_sNewFooter, sizeof(p_sNewFooter), "%s", p_sTankString);
		}

		if (g_iReadyUpFooterIndex >= 0 && !EditFooterStringAtIndex(g_iReadyUpFooterIndex, p_sNewFooter))
			g_iReadyUpFooterIndex = -1;
		if (g_iReadyUpFooterIndex < 0 && p_sNewFooter[0])
		{
			// An individual plugin reload can leave the previous line on the panel.
			g_iReadyUpFooterIndex = FindIndexOfFooterString(p_sNewFooter);
			if (g_iReadyUpFooterIndex < 0)
				g_iReadyUpFooterIndex = AddStringToReadyFooter(p_sNewFooter);
		}
	}

	return Plugin_Stop;
}

// Commands

Action BossCmd(int client, int args)
{
	// Show our boss percents
	if (g_Runtime.mapReady && client && IsClientInGame(client))
	{
		// A player may ask before the scheduled round sample. Keep that sample
		// pending so an early query does not skip Tankifier's adjustment.
		if (g_hPercentTimer != null && g_iTankPercent < 0 && g_iWitchPercent < 0)
			RefreshBossPercents();

		PrintBossPercents(client);
		PrintCurrent(client);
	}

	return Plugin_Handled;
}

void ProcessBossString()
{
	// Create some variables
	bool p_bStaticTank;     // Private Variable - Stores if current map contains static tank spawn
	bool p_bStaticWitch;    // Private Variable - Stores if current map contains static witch spawn

	// Check if the current map is from Dark Carnival: Remix
	if (!g_bIsRemix && g_Runtime.hasWitchAndTankifier)
	{
		// Not part of the Dark Carnival: Remix Campaign -- Check to see if map contains static boss spawns - and store it to a bool variable
		p_bStaticTank  = IsStaticTankMap();
		p_bStaticWitch = IsStaticWitchMap();
	}

	// Store the second translation key
	if (g_iTankPercent > 0)
		g_sTankString[0] = '\0';
	else if (g_bTankDisabled)
		strcopy(g_sTankString, sizeof(g_sTankString), "Disabled");
	else if (p_bStaticTank)
		strcopy(g_sTankString, sizeof(g_sTankString), "StaticSpawn");
	else
		strcopy(g_sTankString, sizeof(g_sTankString), "None");

	if (g_iWitchPercent > 0)
		g_sWitchString[0] = '\0';
	else if (g_bWitchDisabled)
		strcopy(g_sWitchString, sizeof(g_sWitchString), "Disabled");
	else if (p_bStaticWitch)
		strcopy(g_sWitchString, sizeof(g_sWitchString), "StaticSpawn");
	else
		strcopy(g_sWitchString, sizeof(g_sWitchString), "None");
}

void PrintBossPercents(int client = 0)
{
	if (!g_bCvarTankPercent && !g_bCvarWitchPercent)
		return;

	BossReport report;
	if (g_Runtime.coop)
	{
		if (!client)
			return;
		BuildCoopReport(report);
	}
	else
	{
		if (g_iTankPercent < 0 && g_iWitchPercent < 0)
			return;

		// Automatic announcements and competitive profiles keep the stored schedule.
		if (client && !LGO_CanInitializeMap(g_Runtime.hasConfogl))
			return;
		if (client && !UsesStoredVersusSchedule())
			BuildVersusReport(report);
		else
			ProcessBossString();
	}

	int team = client && g_bCvarGlobalPercent ? GetClientTeam(client) : 0;
	if (client && team <= 1)
	{
		PrintBossReply(client, report);
		return;
	}

	for (int i = 1; i <= MaxClients; i++)
	{
		if (!IsClientInGame(i) || IsFakeClient(i))
			continue;
		int recipientTeam = GetClientTeam(i);
		if (recipientTeam && (!team || team == recipientTeam))
			PrintBossReply(i, report);
	}
}

void PrintBossReply(int client, BossReport report)
{
	if (report.dynamic)
	{
		if (g_bCvarTankPercent)
			PrintBossLine(client, "TagTank", report.tankLine, g_bTankDisabled, "None");
		if (g_bCvarWitchPercent)
			PrintBossLine(client, "TagWitch", report.witchLine, g_bWitchDisabled, "NoWitch");
		return;
	}

	if (g_bCvarTankPercent && g_iTankPercent >= 0)
	{
		if (ReadVersusTrain())
		{
			char values[48];
			FormatVersusStatic(values, sizeof(values), client, false);
			CPrintToChat(client, "%t {red}%s", "TagTank", values);
		}
		else if (g_sTankString[0] == '\0')
			CPrintToChat(client, "%t {red}%d%%", "TagTank", g_iTankPercent);
		else
			CPrintToChat(client, "%t {red}%t", "TagTank", g_sTankString);
	}
	if (g_bCvarWitchPercent && g_iWitchPercent >= 0)
	{
		if (ReadVersusBride())
		{
			char values[48];
			FormatVersusStatic(values, sizeof(values), client, true);
			CPrintToChat(client, "%t {red}%s", "TagWitch", values);
		}
		else if (g_sWitchString[0] == '\0')
			CPrintToChat(client, "%t {red}%d%%", "TagWitch", g_iWitchPercent);
		else
			CPrintToChat(client, "%t {red}%t", "TagWitch", g_sWitchString);
	}
}

void BroadcastBossPercentsUpdated()
{
	InvalidateEncounters();
	if (g_hBossPercentsUpdated == null)
		return;

	if (g_iLastForwardTankPercent == g_iTankPercent && g_iLastForwardWitchPercent == g_iWitchPercent)
		return;

	g_iLastForwardTankPercent = g_iTankPercent;
	g_iLastForwardWitchPercent = g_iWitchPercent;

	Call_StartForward(g_hBossPercentsUpdated);
	Call_PushCell(g_iTankPercent);
	Call_PushCell(g_iWitchPercent);
	Call_Finish();
}
