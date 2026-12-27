#pragma semicolon 1
#pragma newdecls required

#define DEBUG 0

#include <sourcemod>
#include <sdktools>
#include <left4dhooks>
#define L4D2UTIL_STOCKS_ONLY
#include <l4d2util_rounds>
#include <dhooks>

#undef REQUIRE_PLUGIN
#include <l4d2lib>
#include <confogl>
#define REQUIRE_PLUGIN

#undef REQUIRE_EXTENSIONS
#include <sourcescramble>
#define REQUIRE_EXTENSIONS

#if DEBUG
#include <profiler>
#endif

public Plugin myinfo = {
	name = "Tank and Witch ifier!",
	author = "CanadaRox, Sir, devilesk, Derpduck, Forgetest, AoC-Gamers",
	version = "2.5.6",
	description = "Controls Versus boss flow and preselects Coop threat rosters and Tank checks",
	url = "https://github.com/devilesk/rl4d2l-plugins"
};

// ======================================
// Variables
// ======================================

ConVar
	g_hVsBossBuffer,
	g_hVsBossFlowMax,
	g_hVsBossFlowMin;
	
StringMap
	hStaticTankMaps,
	hStaticWitchMaps;
	
ConVar
	g_hCvarDebug = null,
	g_hCvarTankCanSpawn = null,
	g_hCvarWitchCanSpawn = null,
	g_hCvarWitchAvoidTank = null;
	
char
	g_sCurrentMap[64];
	
ArrayList
	hValidTankFlows,
	hValidWitchFlows;

// ======================================
// Plugin Setup
// ======================================

enum FlowAdjustment
{
	Adjustment_None,
	Adjustment_Round,
	Adjustment_ResumedRound,
	Adjustment_Rebuild
}

GlobalForward g_hBossFlowsForced;
GlobalForward g_hBossFlowsResumed;
GlobalForward g_hStaticBossFlowsCleared;

enum struct PluginRuntimeState
{
	int previousMapStart;
	bool awaitingConfigs;
	bool hasConfogl;
	bool hasL4D2Lib;
	bool configured;
	bool competitive;
	bool roundStarted;
	bool lateLoad;
	bool syncQueued;
	bool needsRulesSync;
	bool needsFlowSync;
	bool resumeCoop;
	int mode;
	bool modeDeferred;
	Handle adjustTimer;
	FlowAdjustment pendingAdjustment;
	bool pendingForce;
}

PluginRuntimeState g_Runtime;

#include "witch_and_tankifier/coop.sp"
#include "witch_and_tankifier/versus.sp"

public APLRes AskPluginLoad2(Handle myself, bool late, char[] error, int err_max)
{
	g_Runtime.lateLoad = late;

	// MemoryPatch is only used by the optional Coop path.
	MarkNativeAsOptional("MemoryPatch.CreateFromConf");
	MarkNativeAsOptional("MemoryPatch.Address.get");
	MarkNativeAsOptional("MemoryPatch.Validate");
	MarkNativeAsOptional("MemoryPatch.Enable");
	MarkNativeAsOptional("MemoryPatch.Disable");
	CreateNative("GetCoopTankDecision", Native_GetCoopTankDecision);
	CreateNative("GetCoopThreatRoster", Native_GetCoopThreatRoster);
	CreateNative("IsStaticTankMap", Native_IsStaticTankMap);
	CreateNative("IsStaticWitchMap", Native_IsStaticWitchMap);
	CreateNative("IsTankPercentValid", Native_IsTankPercentValid);
	CreateNative("IsWitchPercentValid", Native_IsWitchPercentValid);
	CreateNative("IsWitchPercentBlockedForTank", Native_IsWitchPercentBlockedForTank);
	CreateNative("SetTankPercent", Native_SetTankPercent);
	CreateNative("SetWitchPercent", Native_SetWitchPercent);

	g_hBossFlowsForced = new GlobalForward("L4D2_OnBossFlowsForced", ET_Ignore);
	g_hBossFlowsResumed = new GlobalForward("L4D2_OnBossFlowsResumed", ET_Ignore);
	g_hStaticBossFlowsCleared = new GlobalForward("L4D2_OnStaticBossFlowsCleared", ET_Ignore, Param_Cell, Param_Cell);

	RegPluginLibrary("witch_and_tankifier");
	return APLRes_Success;
}

public void OnPluginStart() {
	LoadTranslations("witch_and_tankifier.phrases");
	g_hCvarDebug = CreateConVar("sm_tank_witch_debug", "0", "Tank and Witch ifier debug mode", FCVAR_DONTRECORD, true, 0.0, true, 1.0);
	g_hCvarTankCanSpawn = CreateConVar("sm_tank_can_spawn", "1", "Tank and Witch ifier enables tanks to spawn", FCVAR_NOTIFY, true, 0.0, true, 1.0);
	g_hCvarWitchCanSpawn = CreateConVar("sm_witch_can_spawn", "1", "Tank and Witch ifier enables witches to spawn", FCVAR_NOTIFY, true, 0.0, true, 1.0);
	g_hCvarWitchAvoidTank = CreateConVar("sm_witch_avoid_tank_spawn", "20", "Minimum flow amount witches should avoid tank spawns by, by half the value given on either side of the tank spawn", FCVAR_NOTIFY, true, 0.0, true, 100.0);

	g_hVsBossBuffer = FindConVar("versus_boss_buffer");
	g_hVsBossFlowMax = FindConVar("versus_boss_flow_max");
	g_hVsBossFlowMin = FindConVar("versus_boss_flow_min");
	RegisterVersusConfig();

	hStaticTankMaps = new StringMap();
	hStaticWitchMaps = new StringMap();

	hValidTankFlows = new ArrayList(2);
	hValidWitchFlows = new ArrayList(2);

	HookEvent("round_start", RoundStartEvent, EventHookMode_PostNoCopy);

	RegServerCmd("static_tank_map", StaticTank_Command);
	RegServerCmd("static_witch_map", StaticWitch_Command);
	RegServerCmd("reset_static_maps", Reset_Command);

	RegAdminCmd("sm_tank_witch_debug_info", Info_Cmd, ADMFLAG_KICK, "Dump spawn state info");
	
#if DEBUG
	RegConsoleCmd("sm_tank_witch_debug_test", Test_Cmd);
	RegConsoleCmd("sm_tank_witch_debug_profiler", Profiler_Cmd);
#endif
}

// ======================================
// Boss Spawn Control
// ======================================

bool IsSupportedMode(int mode)
{
	return mode == GAMEMODE_COOP || mode == GAMEMODE_VERSUS;
}

bool CanControlBossFlow()
{
	return g_Runtime.hasL4D2Lib && L4D_GetGameModeType() == GAMEMODE_VERSUS;
}

public Action L4D_OnSpawnTank(const float vecPos[3], const float vecAng[3])
{
	return !CanControlBossFlow() || g_hCvarTankCanSpawn.BoolValue ? Plugin_Continue : Plugin_Handled;
}

public Action L4D_OnSpawnWitch(const float vecPos[3], const float vecAng[3])
{
	return !CanControlBossFlow() || g_hCvarWitchCanSpawn.BoolValue ? Plugin_Continue : Plugin_Handled;
}

public Action L4D2_OnSpawnWitchBride(const float vecPos[3], const float vecAng[3])
{
	return !CanControlBossFlow() || g_hCvarWitchCanSpawn.BoolValue ? Plugin_Continue : Plugin_Handled;
}

// ======================================
// Current Map Cache
// ======================================

public void OnMapStart()
{
	CacheCurrentMap(false);
}

void CacheCurrentMap(bool resuming)
{
	char map[sizeof(g_sCurrentMap)];
	GetCurrentMapLower(map, sizeof(map));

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
		ResetMode();
	}

	g_Runtime.previousMapStart = previousStart;
	g_Runtime.awaitingConfigs = true;
	strcopy(g_sCurrentMap, sizeof(g_sCurrentMap), map);
}

// ======================================
// Flow Handling
// ======================================

public void OnAllPluginsLoaded()
{
	RefreshProviders();
}

void RefreshProviders()
{
	g_Runtime.hasConfogl = LibraryExists(CONFOGL_LIBRARY);
	bool hasL4D2Lib = LibraryExists(L4D2LIB_LIBRARY);
	if (g_Runtime.configured && hasL4D2Lib != g_Runtime.hasL4D2Lib)
		g_Runtime.needsFlowSync = true;
	g_Runtime.hasL4D2Lib = hasL4D2Lib;
}

public void OnLibraryAdded(const char[] name)
{
	if (StrEqual(name, CONFOGL_LIBRARY))
		g_Runtime.hasConfogl = true;
	else if (StrEqual(name, L4D2LIB_LIBRARY) && !g_Runtime.hasL4D2Lib)
	{
		g_Runtime.hasL4D2Lib = true;
		// A late provider can still be waiting for its own OnMapStart.
		if (g_Runtime.configured && g_Runtime.mode == GAMEMODE_VERSUS)
		{
			g_Runtime.needsFlowSync = true;
			g_Runtime.syncQueued = true;
		}
	}
}

public void OnLibraryRemoved(const char[] name)
{
	if (StrEqual(name, CONFOGL_LIBRARY))
		g_Runtime.hasConfogl = false;
	else if (StrEqual(name, L4D2LIB_LIBRARY))
	{
		g_Runtime.hasL4D2Lib = false;
		g_Runtime.needsFlowSync = true;
	}
}

public void OnConfigsExecuted()
{
	if (LGO_CanInitializeMap(g_Runtime.hasConfogl))
		InitializeMode(L4D_GetGameModeType());
}

public void LGO_OnMatchModeReady(const char[] config)
{
	// Confogl has already applied its MapInfo and ConVars.
	g_Runtime.syncQueued = false;
	InitializeMode(L4D_GetGameModeType(), true);
}

public void L4D_OnGameModeChange(int gamemode)
{
	if (g_Runtime.configured && g_Runtime.mode != gamemode)
	{
		ResetMode(gamemode);
		if (LGO_CanInitializeMap(g_Runtime.hasConfogl))
			InitializeMode(gamemode);
		else
		{
			// Unknown is a real intermediate mode, not an absence of pending work.
			g_Runtime.mode = gamemode;
			g_Runtime.modeDeferred = true;
		}
	}
	else if (g_Runtime.modeDeferred && g_Runtime.mode != gamemode)
	{
		// Confogl can span several mode changes. Discard the previous mode's round.
		g_Runtime.mode = gamemode;
		g_Runtime.roundStarted = false;
		if (gamemode == GAMEMODE_UNKNOWN)
			g_Suspended.order = 0;
	}
}

void InitializeMode(int mode, bool competitive = false)
{
	competitive = competitive || (g_Runtime.hasConfogl && LGO_IsMatchReady());
	if (g_Runtime.configured)
	{
		if (g_Runtime.mode == mode)
		{
			if (!IsSupportedMode(mode))
				return;
			// Readiness can precede OnConfigsExecuted. Never reroll the same round.
			if (competitive && !g_Runtime.competitive)
			{
				g_Runtime.competitive = true;
				ClearVersusRules();
				// The selected MapInfo can change even without standalone rules.
				if (mode == GAMEMODE_VERSUS)
					g_Runtime.needsFlowSync = true;
			}
			// A pause may have ended while Confogl was still configuring.
			if (mode == GAMEMODE_COOP)
			{
				if (g_Runtime.resumeCoop)
				{
					g_Runtime.resumeCoop = false;
					StartCoop();
				}
				return;
			}
			if (g_Runtime.adjustTimer == null && (g_Runtime.pendingAdjustment != Adjustment_None || g_Runtime.pendingForce))
				RestartAdjustmentTimer();
			else if (g_Runtime.needsFlowSync)
				SyncFlowIntervals();
			return;
		}
		ResetMode(mode);
	}

	bool deferredSwitch = g_Runtime.modeDeferred;
	if (deferredSwitch)
	{
		// A pause may have hidden the final mode change from this plugin.
		if (g_Runtime.mode != mode)
			g_Runtime.roundStarted = false;
		g_Runtime.lateLoad = mode == GAMEMODE_VERSUS && !g_Runtime.roundStarted;
		g_Runtime.modeDeferred = false;
	}
	g_Runtime.awaitingConfigs = false;
	g_Runtime.configured = true;
	g_Runtime.mode = mode;
	g_Runtime.competitive = competitive;
	// Keep mode changes enabled even when this map has no active boss logic.
	if (!IsSupportedMode(mode))
	{
		g_Runtime.roundStarted = false;
		g_Runtime.lateLoad = false;
		return;
	}
	if (mode == GAMEMODE_COOP)
		StartCoop();
	else
	{
		if (CanLoadVersusRules())
			LoadVersusRules();
		if (g_Runtime.roundStarted)
			ScheduleAdjustment();
		else if (g_Runtime.lateLoad)
		{
			// A ready profile has finished loading MapInfo. Its consumers may
			// validate or set percentages in the same readiness callback.
			if (competitive && deferredSwitch)
			{
				g_Runtime.needsFlowSync = true;
				SyncFlowIntervals();
			}
			else
				ScheduleAdjustment(Adjustment_Rebuild);
		}
	}
}

void ResetMode(int nextMode = GAMEMODE_UNKNOWN)
{
	// Map and profile teardown pass no destination. Keep the original snapshot
	// across same-map mode switches until StartCoop validates the live roster.
	if (nextMode == GAMEMODE_UNKNOWN)
		g_Suspended.order = 0;
	else if (g_Runtime.mode == GAMEMODE_COOP)
		SuspendCoopDecision();

	// A round_start belongs to the previous mode. Entering Versus on the
	// same map must not reroll flows until Versus starts its own round.
	g_Runtime.roundStarted = false;
	g_Runtime.lateLoad = nextMode == GAMEMODE_VERSUS;
	g_Runtime.syncQueued = false;
	g_Runtime.needsFlowSync = false;
	g_Runtime.resumeCoop = false;

	ClearVersusRules();
	g_Runtime.competitive = false;
	g_Runtime.awaitingConfigs = false;
	g_Runtime.configured = false;
	g_Runtime.mode = GAMEMODE_UNKNOWN;
	g_Runtime.modeDeferred = false;
	delete g_Runtime.adjustTimer;
	g_Runtime.pendingAdjustment = Adjustment_None;
	StopCoop();
	hValidTankFlows.Clear();
	hValidWitchFlows.Clear();
}

public void OnMapEnd()
{
	ResetMode();
}

public void LGO_OnMatchModeUnloaded()
{
	ResetMode();
}

public void OnPluginPauseChange(bool paused)
{
	if (paused)
	{
		if (g_Runtime.configured && g_Runtime.mode == GAMEMODE_VERSUS && !g_Runtime.competitive)
		{
			g_ConfigPath.GetString(g_ConfigPathBeforePause, sizeof(g_ConfigPathBeforePause));
			g_GameMode.GetString(g_ModeBeforePause, sizeof(g_ModeBeforePause));
		}
		g_Runtime.resumeCoop = g_Runtime.configured && g_Runtime.mode == GAMEMODE_COOP;
		if (g_Runtime.resumeCoop)
			SuspendCoopDecision();
		else if (g_Runtime.mode == GAMEMODE_VERSUS || g_Runtime.mode == GAMEMODE_UNKNOWN)
			g_Suspended.order = 0;
		delete g_Runtime.adjustTimer;
		DeferAdjustment();
		StopCoop();
		return;
	}

	// SourceMod skips library forwards while paused, including mode switches.
	RefreshProviders();
	if (!L4D_HasMapStarted())
	{
		ResetMode();
		return;
	}
	CacheCurrentMap(true);
	// A missed standalone configuration is a late load, not a new round.
	if (g_Runtime.awaitingConfigs)
		g_Runtime.lateLoad = true;
	else if (!g_Runtime.configured && !(g_Runtime.hasConfogl && LGO_IsMatchReady()))
		return;
	if (!LGO_CanInitializeMap(g_Runtime.hasConfogl))
		return;

	int mode = L4D_GetGameModeType();
	if (mode == GAMEMODE_VERSUS && mode == g_Runtime.mode)
	{
		// Flow limits and even the MapInfo provider may have changed while paused.
		g_Runtime.needsFlowSync = true;
		if (CanLoadVersusRules())
			ResumeVersusConfig();
	}
	InitializeMode(mode);
}

public void OnPluginEnd()
{
	StopCoop();
}

void RoundStartEvent(Event event, const char[] name, bool dontBroadcast)
{
	if (!IsSupportedMode(L4D_GetGameModeType()))
		return;

	g_Suspended.order = 0;
	g_Runtime.roundStarted = true;
	g_Runtime.lateLoad = false;
	if (!g_Runtime.configured)
		return;

	if (g_Runtime.mode == GAMEMODE_COOP)
		SyncCoopRound();
	else if (g_Runtime.mode == GAMEMODE_VERSUS)
		ScheduleAdjustment();
}

// Let the mode profile finish loading MapInfo and the standalone rules.
// A real round_start supersedes a pending late-load rebuild.
void ScheduleAdjustment(FlowAdjustment adjustment = Adjustment_Round)
{
	g_Runtime.pendingAdjustment = adjustment;
	g_Runtime.pendingForce = false;
	RestartAdjustmentTimer();
}

void RestartAdjustmentTimer()
{
	delete g_Runtime.adjustTimer;
	g_Runtime.adjustTimer = CreateTimer(0.5, AdjustBossFlow, _, TIMER_FLAG_NO_MAPCHANGE);
}

void DeferAdjustment()
{
	// Boss Percents may have sampled the round before the delayed adjustment.
	if (g_Runtime.pendingAdjustment == Adjustment_Round)
		g_Runtime.pendingAdjustment = Adjustment_ResumedRound;
}

// Coalesce library and ConVar changes outside their callbacks. A provider
// can arrive without any config changes or a subsequent round_start.
public void OnGameFrame()
{
	if (!g_Runtime.syncQueued)
		return;
	g_Runtime.syncQueued = false;
	if (!g_Runtime.configured || g_Runtime.mode != GAMEMODE_VERSUS
		|| L4D_GetGameModeType() != GAMEMODE_VERSUS || !LGO_CanInitializeMap(g_Runtime.hasConfogl))
		return;

	SyncVersusRules();
	if (!g_Runtime.hasL4D2Lib || g_Runtime.adjustTimer != null)
		return;
	if (g_Runtime.pendingAdjustment != Adjustment_None || g_Runtime.pendingForce)
		ApplyPendingAdjustment();
	else
		SyncFlowIntervals();
}

Action AdjustBossFlow(Handle timer) {
	if (timer == null || timer != g_Runtime.adjustTimer)
		return Plugin_Stop;
	g_Runtime.adjustTimer = null;
	// Hibernation can make the timer expire before MapInfo becomes available.
	if (!g_Runtime.hasL4D2Lib || g_Runtime.syncQueued || !LGO_CanInitializeMap(g_Runtime.hasConfogl))
	{
		if (!g_Runtime.hasL4D2Lib)
		{
			CancelPendingForce();
			g_Runtime.needsFlowSync = true;
			PrintDebug("Waiting for L4D2Lib before adjusting Versus boss flows.");
		}
		DeferAdjustment();
		return Plugin_Stop;
	}
	ApplyPendingAdjustment();
	return Plugin_Stop;
}

void ApplyPendingAdjustment()
{
	FlowAdjustment adjustment = g_Runtime.pendingAdjustment;
	bool forced = g_Runtime.pendingForce;
	g_Runtime.pendingAdjustment = Adjustment_None;
	g_Runtime.pendingForce = false;
	if (!g_Runtime.configured || g_Runtime.mode != GAMEMODE_VERSUS || L4D_GetGameModeType() != GAMEMODE_VERSUS)
		return;

	if (forced && (g_Rules.staticMaps == null || !CanLoadVersusRules()))
		return;
	// Never replay a delayed roll after survivors have left the start area.
	bool rebuildOnly = !forced && (adjustment == Adjustment_Rebuild
		|| (adjustment == Adjustment_ResumedRound && L4D_HasAnySurvivorLeftSafeArea()));
	if (!rebuildOnly && InSecondHalfOfRound())
		return;

	UpdateFlowIntervals(rebuildOnly);
	if (forced || (!rebuildOnly && adjustment == Adjustment_ResumedRound))
	{
		Call_StartForward(forced ? g_hBossFlowsForced : g_hBossFlowsResumed);
		Call_Finish();
	}
	PrintDebugInfoDump();
}

// A query can rebuild stale intervals, but must never replay a round roll.
bool SyncFlowIntervals()
{
	// Even a zero-percent setter can write both halves before intervals exist.
	if (g_Runtime.syncQueued || !g_Runtime.configured || g_Runtime.mode != GAMEMODE_VERSUS || !g_Runtime.hasL4D2Lib
		|| L4D_GetGameModeType() != GAMEMODE_VERSUS || !LGO_CanInitializeMap(g_Runtime.hasConfogl))
		return false;
	if (!g_Runtime.needsFlowSync)
		return true;
	if (g_Runtime.adjustTimer != null || (!g_Runtime.roundStarted && !g_Runtime.lateLoad))
		return false;

	UpdateFlowIntervals(true);
	return true;
}

void UpdateFlowIntervals(bool rebuildOnly)
{
	hValidTankFlows.Clear();
	hValidWitchFlows.Clear();
	delete g_WitchMapFlows;

	g_Runtime.needsFlowSync = false;
	bool wasBlocked = g_WitchBlockedByTank;
	g_WitchBlockedByTank = false;
	bool standalone = g_Rules.staticMaps != null;
	if (standalone)
		g_WitchMapFlows = new ArrayList(2);

	int iCvarMinFlow = RoundToCeil(g_hVsBossFlowMin.FloatValue * 100);
	int iCvarMaxFlow = RoundToFloor(g_hVsBossFlowMax.FloatValue * 100);
	
	// mapinfo override
	iCvarMinFlow = L4D2_GetMapValueInt("versus_boss_flow_min", iCvarMinFlow);
	iCvarMaxFlow = L4D2_GetMapValueInt("versus_boss_flow_max", iCvarMaxFlow);
	PrintDebug("[AdjustBossFlow] flow: (%i, %i).", iCvarMinFlow, iCvarMaxFlow);
	
	// Static bosses belong to the map. Clear any stale Director Tank before
	// computing the Witch exclusion, even when rebuilding without a roll.
	bool staticTank = IsStaticTankMap(g_sCurrentMap);
	bool staticWitch = IsStaticWitchMap(g_sCurrentMap);
	bool clearedTank, clearedWitch;
	if (rebuildOnly)
	{
		for (int half; half < 2; half++)
		{
			if (staticTank && (L4D2Direct_GetVSTankToSpawnThisRound(half) || L4D2Direct_GetVSTankFlowPercent(half) != 0.0))
				clearedTank = true;
			if (staticWitch && (L4D2Direct_GetVSWitchToSpawnThisRound(half) || L4D2Direct_GetVSWitchFlowPercent(half) != 0.0))
				clearedWitch = true;
		}
	}
	bool rollTank = !staticTank && g_hCvarTankCanSpawn.BoolValue;
	if (rollTank && (!standalone || g_Rules.tank < 0)) {
		PrintDebug("[AdjustBossFlow] Not static tank map. Flow tank enabled.");
		
		ArrayList hBannedFlows = standalone ? StandaloneBans(g_Rules.tankBans) : new ArrayList(2);
		
		int interval[2];
		interval[0] = 0, interval[1] = iCvarMinFlow - 1;
		if (IsValidInterval(interval)) hBannedFlows.PushArray(interval);
		interval[0] = iCvarMaxFlow + 1, interval[1] = 100;
		if (IsValidInterval(interval)) hBannedFlows.PushArray(interval);
	
		KeyValues kv = new KeyValues("tank_ban_flow");
		L4D2_CopyMapSubsection(kv, "tank_ban_flow");
		
		if (kv.GotoFirstSubKey()) {
			do {
				interval[0] = kv.GetNum("min", -1);
				interval[1] = kv.GetNum("max", -1);
				PrintDebug("[AdjustBossFlow] ban (%i, %i).", interval[0], interval[1]);
				if (IsValidInterval(interval)) hBannedFlows.PushArray(interval);
			} while (kv.GotoNextKey());
		}
		delete kv;
		
		MergeIntervals(hBannedFlows);
		MakeComplementaryIntervals(hBannedFlows, hValidTankFlows);
		
		delete hBannedFlows;

		if (!rebuildOnly)
			SetTankPercent(hValidTankFlows.Length ? GetRandomIntervalNum(hValidTankFlows) : 0);
	}
	else if (!rebuildOnly || staticTank)
		SetTankPercent(rollTank ? g_Rules.tank : 0);
	
	bool rollWitch = !staticWitch && g_hCvarWitchCanSpawn.BoolValue;
	if (rollWitch && (!standalone || g_Rules.witch < 0)) {
		PrintDebug("[AdjustBossFlow] Not static witch map. Flow witch enabled.");

		ArrayList hBannedFlows = standalone ? StandaloneBans(g_Rules.witchBans) : new ArrayList(2);
		
		int interval[2];
		interval[0] = 0, interval[1] = iCvarMinFlow - 1;
		if (IsValidInterval(interval)) hBannedFlows.PushArray(interval);
		interval[0] = iCvarMaxFlow + 1, interval[1] = 100;
		if (IsValidInterval(interval)) hBannedFlows.PushArray(interval);
	
		KeyValues kv = new KeyValues("witch_ban_flow");
		L4D2_CopyMapSubsection(kv, "witch_ban_flow");
		
		if (kv.GotoFirstSubKey()) {
			do {
				interval[0] = kv.GetNum("min", -1);
				interval[1] = kv.GetNum("max", -1);
				PrintDebug("[AdjustBossFlow] ban (%i, %i).", interval[0], interval[1]);
				if (IsValidInterval(interval)) hBannedFlows.PushArray(interval);
			} while (kv.GotoNextKey());
		}
		delete kv;
		
		if (standalone)
		{
			MergeIntervals(hBannedFlows);
			MakeComplementaryIntervals(hBannedFlows, g_WitchMapFlows);
			UpdateStandaloneWitchFlows(StandaloneTankFlow(), interval);
			// Only a real adjustment can disable a Witch because the Tank blocked it.
			g_WitchBlockedByTank = g_WitchMapFlows.Length > 0 && (rebuildOnly ? wasBlocked : !hValidWitchFlows.Length);
		}
		else
		{
			if (GetTankAvoidInterval(interval))
			{
				PrintDebug("[AdjustBossFlow] tank avoid (%i, %i)", interval[0], interval[1]);
				if (IsValidInterval(interval)) hBannedFlows.PushArray(interval);
			}
			MergeIntervals(hBannedFlows);
			MakeComplementaryIntervals(hBannedFlows, hValidWitchFlows);
		}

		delete hBannedFlows;

		if (!rebuildOnly)
			SetWitchPercent(hValidWitchFlows.Length ? GetRandomIntervalNum(hValidWitchFlows) : 0);
	}
	else if (!rebuildOnly || staticWitch)
		SetWitchPercent(rollWitch ? g_Rules.witch : 0);

	// The rebuild may run from a query long after consumers sampled the round.
	if (clearedTank || clearedWitch)
	{
		Call_StartForward(g_hStaticBossFlowsCleared);
		Call_PushCell(clearedTank);
		Call_PushCell(clearedWitch);
		Call_Finish();
	}
}

// ======================================
// Dynamic Adjust Witch
// ======================================

// Must be called before tank flow is changed
void DynamicAdjustWitchFlow(int iNewTankFlow) {
	// Restoring the old Tank exclusion must never create a flow for a static Witch.
	if (!g_hCvarWitchCanSpawn.BoolValue || IsStaticWitchMap(g_sCurrentMap))
		return;
	if (g_WitchMapFlows != null)
	{
		AdjustStandaloneWitch(iNewTankFlow);
		return;
	}
		
	int interval[2];
	if (!GetTankAvoidInterval(interval)) return;
	if (!IsValidInterval(interval)) return;
	
	// Restore the avoidance flow
	hValidWitchFlows.PushArray(interval);
	MergeIntervals(hValidWitchFlows);
	
	// Convert valid flows into banned flows
	ArrayList hBannedFlows = new ArrayList(2);
	MakeComplementaryIntervals(hValidWitchFlows, hBannedFlows);
	
	// New avoidance flow
	interval[0] = RoundToFloor(iNewTankFlow - (g_hCvarWitchAvoidTank.FloatValue / 2));
	interval[1] = RoundToCeil(iNewTankFlow + (g_hCvarWitchAvoidTank.FloatValue / 2));
	PrintDebug("[DynamicAdjustWitchFlow] new tank avoid (%i, %i)", interval[0], interval[1]);
	if (IsValidInterval(interval)) hBannedFlows.PushArray(interval);
	
	// Convert it back
	MakeComplementaryIntervals(hBannedFlows, hValidWitchFlows);
	
	// You're done here
	delete hBannedFlows;
	
	// Sanity checks
	int iValidSpawnTotal = hValidWitchFlows.Length;
	if (iValidSpawnTotal == 0) {
		SetWitchPercent(0);
		PrintDebug("[DynamicAdjustWitchFlow] Ban range covers entire flow range. Flow witch disabled.");
	}
	else {
		// Check if old witch flow is banned this time
		int iWitchFlow = RoundFloat(L4D2Direct_GetVSWitchFlowPercent(0) * 100);
		if (interval[0] <= iWitchFlow <= interval[1]) {
			// Change it next to the borders first
			if (
				!IsWitchPercentValid((iWitchFlow = interval[1] + 1))
				&& !IsWitchPercentValid((iWitchFlow = interval[0] - 1))
			) {
				// Move onto a random flow otherwise
				iWitchFlow = GetRandomIntervalNum(hValidWitchFlows);
			}
			
			// Just do it
			PrintDebug("[DynamicAdjustWitchFlow] iWitchFlow: %i. iValidSpawnTotal: %i", iWitchFlow, iValidSpawnTotal);
			SetWitchPercent(iWitchFlow);
		}
	}
}

// ======================================
// Tank Avoid Flow
// ======================================

// The Director may retain a percentage after clearing the spawn flag.
float CurrentTankFlow()
{
	int half = InSecondHalfOfRound() ? 1 : 0;
	return L4D2Direct_GetVSTankToSpawnThisRound(half) ? L4D2Direct_GetVSTankFlowPercent(half) : 0.0;
}

bool GetTankAvoidInterval(int interval[2]) {
	if (g_hCvarWitchAvoidTank.FloatValue == 0.0) {
		return false;
	}
	
	float flow = CurrentTankFlow();
	if (flow == 0.0) {
		return false;
	}
	
	interval[0] = RoundToFloor((flow * 100) - (g_hCvarWitchAvoidTank.FloatValue / 2));
	interval[1] = RoundToCeil((flow * 100) + (g_hCvarWitchAvoidTank.FloatValue / 2));
	
	return true;
}

// ======================================
// Interval Methods
//   - based on ArrayList and int[2]
// ======================================

bool IsValidInterval(int interval[2]) {
	return interval[0] > -1 && interval[1] >= interval[0];
}

void MergeIntervals(ArrayList merged) {
	if (merged.Length < 2) return;
	
	ArrayList intervals = merged.Clone();
	SortADTArray(intervals, Sort_Ascending, Sort_Integer);

	merged.Clear();
	
	int current[2];
	intervals.GetArray(0, current);
	merged.PushArray(current);
	
	int intv_size = intervals.Length;
	for (int i = 1; i < intv_size; ++i) {
		intervals.GetArray(i, current);
		
		int back_index = merged.Length - 1;
		int back_R = merged.Get(back_index, 1);
		
		if (back_R < current[0]) { // not coincide
			merged.PushArray(current);
		} else {
			back_R = (back_R > current[1] ? back_R : current[1]); // override the right value with maximum
			merged.Set(back_index, back_R, 1);
		}
	}
	
	delete intervals;
}

void MakeComplementaryIntervals(ArrayList intervals, ArrayList dest) {
	int intv_size = intervals.Length;
	if (intv_size < 2) return;
	
	int intv[2];
	for (int i = 1; i < intv_size; ++i) {
		intv[0] = intervals.Get(i-1, 1) + 1;
		intv[1] = intervals.Get(i, 0) - 1;
		if (IsValidInterval(intv)) dest.PushArray(intv);
	}
}

int GetRandomIntervalNum(ArrayList aList) {
	int total_length = 0, size = aList.Length;
	int[] arrLength = new int[size];
	for (int i = 0; i < size; ++i) {
		arrLength[i] = aList.Get(i, 1) - aList.Get(i, 0) + 1;
		total_length += arrLength[i];
	}
	
	int random = Math_GetRandomInt(0, total_length-1);
	
	PrintDebug("GetRandomIntervalNum - random: %i, total_length: %i", random, total_length);
	
	for (int i = 0; i < size; ++i) {
		if (random < arrLength[i]) {
			return aList.Get(i, 0) + random;
		} else {
			random -= arrLength[i];
		}
	}
	return 0;
}

// ======================================
// Boss Spawn Scheme Commands
// ======================================

// Confogl can register static maps before the target mode becomes active.
bool CanRegisterStaticMaps()
{
	return IsSupportedMode(L4D_GetGameModeType()) || !LGO_CanInitializeMap(g_Runtime.hasConfogl);
}

Action StaticTank_Command(int args)
{
	return RegisterStaticMap(hStaticTankMaps);
}

Action StaticWitch_Command(int args)
{
	return RegisterStaticMap(hStaticWitchMaps);
}

Action RegisterStaticMap(StringMap maps)
{
	if (!CanRegisterStaticMaps())
		return Plugin_Handled;

	char map[sizeof(g_sCurrentMap)];
	GetCmdArg(1, map, sizeof(map));
	StrToLower(map);
	if (map[0] && maps.SetValue(map, true, false)
		&& g_Runtime.configured && g_Runtime.mode == GAMEMODE_VERSUS && StrEqual(map, g_sCurrentMap))
		g_Runtime.needsFlowSync = true;
#if DEBUG
	PrintDebug("[RegisterStaticMap] Added: %s", map);
#endif
	return Plugin_Handled;
}

Action Reset_Command(int args) {
	// confogl_off.cfg must still clear the previous profile after unload.
	if (g_Runtime.configured && !IsSupportedMode(g_Runtime.mode))
		return Plugin_Handled;

	// A late command can change eligibility after the round's intervals were built.
	bool registered;
	if (g_Runtime.configured && g_Runtime.mode == GAMEMODE_VERSUS
		&& (hStaticTankMaps.GetValue(g_sCurrentMap, registered) || hStaticWitchMaps.GetValue(g_sCurrentMap, registered)))
		g_Runtime.needsFlowSync = true;
	hStaticTankMaps.Clear();
	hStaticWitchMaps.Clear();
	SyncVersusRules();
	if (g_Rules.staticMaps != null && CanLoadVersusRules())
	{
		CancelPendingForce();
		g_Rules.staticMaps.Clear();
		g_Rules.tank = g_Rules.witch = -1;
		g_Runtime.needsFlowSync = true;
	}
	return Plugin_Handled;
}

// ======================================
// Debug Commands
// ======================================

Action Info_Cmd(int client, int args) {
	if (L4D_GetGameModeType() == GAMEMODE_COOP)
	{
		int slot;
		if (HasCoopDecision(slot))
			ReplyToCommand(client, "%T", "CoopSlot", client, slot, g_Coop.limit);
		else
			ReplyToCommand(client, "%T", "NoCoopDecision", client);
		PrintCoopRoster(client);
		return Plugin_Handled;
	}
	if (SyncFlowIntervals())
		PrintDebugInfoDump();
	return Plugin_Handled;
}

#if DEBUG
Action Test_Cmd(int client, int args) {
	if (L4D_GetGameModeType() != GAMEMODE_VERSUS)
		return Plugin_Handled;

	PrintDebug("[Test_Cmd] Starting AdjustBossFlow timer...");
	ScheduleAdjustment();
	return Plugin_Handled;
}

Action Profiler_Cmd(int client, int args) {
	if (L4D_GetGameModeType() != GAMEMODE_VERSUS)
		return Plugin_Handled;

	if (args != 1) {
		ReplyToCommand(client, "%T", "ProfilerUsage", client);
		return Plugin_Handled;
	}
	char buffer[32];
	GetCmdArg(1, buffer, sizeof buffer);
	
	int times = StringToInt(buffer);
	FormatEx(buffer, sizeof buffer, "%i time%s", times, times > 1 ? "s" : "");
	PrintDebug("[Profiler_Cmd] Starting AdjustBossFlow profiler (%s)...", buffer);
	
	bool temp = g_hCvarDebug.BoolValue;
	g_hCvarDebug.BoolValue = false;
	
	Profiler profiler = new Profiler();
	profiler.Start();
	for (int i = 0; i < times; ++i) {
		AdjustBossFlow(null);
	}
	
	profiler.Stop();
	
	g_hCvarDebug.BoolValue = temp;
	PrintDebug("[Profiler_Cmd] Spent %f seconds (%s)...", profiler.Time, buffer);
	
	delete profiler;
	return Plugin_Handled;
}
#endif

// ======================================
// Natives
// ======================================

int Native_IsStaticTankMap(Handle plugin, int numParams) {
	if (!IsSupportedMode(L4D_GetGameModeType()))
		return false;

	int bytes = 0;
	
	char mapname[64];
	GetNativeString(1, mapname, sizeof mapname, bytes);
	
	if (bytes) {
		StrToLower(mapname);
		return IsStaticTankMap(mapname);
	} else {
		return IsStaticTankMap(g_sCurrentMap);
	}
}

int Native_IsStaticWitchMap(Handle plugin, int numParams) {
	if (!IsSupportedMode(L4D_GetGameModeType()))
		return false;

	int bytes = 0;
	
	char mapname[64];
	GetNativeString(1, mapname, sizeof mapname, bytes);
	
	if (bytes) {
		StrToLower(mapname);
		return IsStaticWitchMap(mapname);
	} else {
		return IsStaticWitchMap(g_sCurrentMap);
	}
}

int Native_IsTankPercentValid(Handle plugin, int numParams) {
	if (!SyncFlowIntervals())
		return false;
	int flow = GetNativeCell(1);
	return IsTankPercentValid(flow);
}

int Native_IsWitchPercentValid(Handle plugin, int numParams) {
	if (!SyncFlowIntervals())
		return false;
	int flow = GetNativeCell(1);
	bool ignoreBlock = GetNativeCell(2);
	
	if (ignoreBlock && IsStaticWitchMap(g_sCurrentMap))
		return flow == 0;
	if (ignoreBlock && g_WitchMapFlows != null)
		return IsBossPercentValid(flow, g_WitchMapFlows);
	if (ignoreBlock) {
		ArrayList p_hValidFlows = hValidWitchFlows.Clone(), p_hTemp = hValidWitchFlows;
		
		int interval[2];
		if (GetTankAvoidInterval(interval) && IsValidInterval(interval)) {
			// Restore the avoidance flow
			p_hValidFlows.PushArray(interval);
			MergeIntervals(p_hValidFlows);
			hValidWitchFlows = p_hValidFlows;
		}
		
		bool result = IsWitchPercentValid(flow);
		
		hValidWitchFlows = p_hTemp;
		delete p_hValidFlows;
		
		return result;
	} else {
		return IsWitchPercentValid(flow);
	}
}

int Native_IsWitchPercentBlockedForTank(Handle plugin, int numParams) {
	if (!SyncFlowIntervals() || IsStaticWitchMap(g_sCurrentMap))
		return false;
	int interval[2];
	if (g_WitchMapFlows != null)
	{
		int flow = GetNativeCell(1);
		return flow > 0 && StandaloneAvoidance(StandaloneTankFlow(), interval)
			&& interval[0] <= flow <= interval[1];
	}
	if (GetTankAvoidInterval(interval) && IsValidInterval(interval)) {
		int flow = GetNativeCell(1);
		return (interval[0] <= flow <= interval[1]);
	}
	return false;
}

int Native_SetTankPercent(Handle plugin, int numParams) {
	if (!SyncFlowIntervals())
		return false;
	int flow = GetNativeCell(1);
	if (!IsTankPercentValid(flow)) return false;
	DynamicAdjustWitchFlow(flow);
	SetTankPercent(flow);
	return true;
}

int Native_SetWitchPercent(Handle plugin, int numParams) {
	if (!SyncFlowIntervals())
		return false;
	int flow = GetNativeCell(1);
	if (!IsWitchPercentValid(flow)) return false;
	g_WitchBlockedByTank = false;
	SetWitchPercent(flow);
	return true;
}

// ======================================
// Helper Functions
// ======================================

bool IsStaticInMapInfo(const char[] map, const char[] key)
{
	if (!map[0] || g_Runtime.syncQueued || !CanControlBossFlow() || !LGO_CanInitializeMap(g_Runtime.hasConfogl))
		return false;

	// Keep the active-map fast path and support providers predating L4D2Lib 3.4.0.
	if (StrEqual(map, g_sCurrentMap))
		return L4D2_GetMapValueInt(key, 0) != 0;

	return GetFeatureStatus(FeatureType_Native, "L4D2_GetMapValueIntByName") == FeatureStatus_Available
		&& L4D2_GetMapValueIntByName(map, key, 0) != 0;
}

bool IsStaticTankMap(const char[] map) {
	bool dummy;
	return hStaticTankMaps.GetValue(map, dummy) || g_Rules.IsStatic(map, STATIC_TANK)
		|| IsStaticInMapInfo(map, "static_tank_map");
}

bool IsStaticWitchMap(const char[] map) {
	bool dummy;
	return hStaticWitchMaps.GetValue(map, dummy) || g_Rules.IsStatic(map, STATIC_WITCH)
		|| IsStaticInMapInfo(map, "static_witch_map");
}

bool IsTankPercentValid(int flow)
{
	return IsBossPercentValid(flow, hValidTankFlows);
}

bool IsWitchPercentValid(int flow)
{
	return IsBossPercentValid(flow, hValidWitchFlows);
}

bool IsBossPercentValid(int flow, ArrayList flows)
{
	if (flow == 0)
		return true;
	int size = flows.Length;
	if (!size || flow > flows.Get(size - 1, 1) || flow < flows.Get(0, 0))
		return false;
	for (int i; i < size; i++)
	{
		if (flow <= flows.Get(i, 1))
			return flow >= flows.Get(i, 0);
	}
	return false;
}

void SetTankPercent(int percent) {
	if (percent == 0) {
		L4D2Direct_SetVSTankFlowPercent(0, 0.0);
		L4D2Direct_SetVSTankFlowPercent(1, 0.0);
		L4D2Direct_SetVSTankToSpawnThisRound(0, false);
		L4D2Direct_SetVSTankToSpawnThisRound(1, false);
	} else {
		float p_newPercent = (float(percent)/100);
		L4D2Direct_SetVSTankFlowPercent(0, p_newPercent);
		L4D2Direct_SetVSTankFlowPercent(1, p_newPercent);
		L4D2Direct_SetVSTankToSpawnThisRound(0, true);
		L4D2Direct_SetVSTankToSpawnThisRound(1, true);
	}
}

void SetWitchPercent(int percent) {
	if (percent == 0) {
		L4D2Direct_SetVSWitchFlowPercent(0, 0.0);
		L4D2Direct_SetVSWitchFlowPercent(1, 0.0);
		L4D2Direct_SetVSWitchToSpawnThisRound(0, false);
		L4D2Direct_SetVSWitchToSpawnThisRound(1, false);
	} else {
		float p_newPercent = (float(percent)/100);
		L4D2Direct_SetVSWitchFlowPercent(0, p_newPercent);
		L4D2Direct_SetVSWitchFlowPercent(1, p_newPercent);
		L4D2Direct_SetVSWitchToSpawnThisRound(0, true);
		L4D2Direct_SetVSWitchToSpawnThisRound(1, true);
	}
}

// ======================================
// Stock Functions
// ======================================

stock float GetTankProgressFlow(int round) {
	return L4D2Direct_GetVSTankFlowPercent(round) - GetBossBuffer();
}

stock float GetWitchProgressFlow(int round) {
	return L4D2Direct_GetVSWitchFlowPercent(round) - GetBossBuffer();
}

stock float GetBossBuffer() {
	return g_hVsBossBuffer.FloatValue / L4D2Direct_GetMapMaxFlowDistance();
}

stock void PrintDebugInfoDump() {
	if (g_hCvarDebug.BoolValue) {
		PrintDebug("[Round 1] tank enabled: %i, tank flow: %f, display: %f, witch enabled: %i, witch flow: %f, display: %f", L4D2Direct_GetVSTankToSpawnThisRound(0), L4D2Direct_GetVSTankFlowPercent(0), GetTankProgressFlow(0), L4D2Direct_GetVSWitchToSpawnThisRound(0), L4D2Direct_GetVSWitchFlowPercent(0), GetWitchProgressFlow(0));
		PrintDebug("[Round 2] tank enabled: %i, tank flow: %f, display: %f, witch enabled: %i, witch flow: %f, display: %f", L4D2Direct_GetVSTankToSpawnThisRound(1), L4D2Direct_GetVSTankFlowPercent(1), GetTankProgressFlow(1), L4D2Direct_GetVSWitchToSpawnThisRound(1), L4D2Direct_GetVSWitchFlowPercent(1), GetWitchProgressFlow(0));
		
		char buffer[256] = "Valid Tank Intervals: ";
		
		int size = hValidTankFlows.Length;
		for (int i = 0; i < size; ++i) {
			char sInterval[16];
			FormatEx(sInterval, 16, "[%i, %i]", hValidTankFlows.Get(i, 0), hValidTankFlows.Get(i, 1));
			StrCat(buffer, 256, sInterval);
			if (i != size - 1) StrCat(buffer, 256, ", ");
		}
		PrintDebug(buffer);
		
		strcopy(buffer, 256, "Valid Witch Intervals: ");
		
		size = hValidWitchFlows.Length;
		for (int i = 0; i < size; ++i) {
			char sInterval[16];
			FormatEx(sInterval, 16, "[%i, %i]", hValidWitchFlows.Get(i, 0), hValidWitchFlows.Get(i, 1));
			StrCat(buffer, 256, sInterval);
			if (i != size - 1) StrCat(buffer, 256, ", ");
		}
		PrintDebug(buffer);
	}
}

stock void PrintDebug(const char[] Message, any ...) {
	if (g_hCvarDebug.BoolValue) {
		char DebugBuff[256];
		VFormat(DebugBuff, sizeof(DebugBuff), Message, 2);
		LogMessage(DebugBuff);
#if DEBUG
		PrintToChatAll(DebugBuff);
#endif
	}
}

#define SIZE_OF_INT		 2147483647 // without 0
stock int Math_GetRandomInt(int min, int max)
{
	int random = GetURandomInt();

	if (random == 0) {
		random++;
	}

	return RoundToCeil(float(random) / (float(SIZE_OF_INT) / float(max - min + 1))) + min - 1;
}

stock void StrToLower(char[] arg) {
	int length = strlen(arg);
	for (int i = 0; i < length; i++) {
		arg[i] = CharToLower(arg[i]);
	}
}

stock int GetCurrentMapLower(char[] buffer, int buflen) {
	int iBytesWritten = GetCurrentMap(buffer, buflen);
	StrToLower(buffer);
	return iBytesWritten;
}
