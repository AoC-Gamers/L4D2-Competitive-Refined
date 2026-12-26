// One snapshot for both types. Keep the same observation bound as the Coop
// reply, plus one independent map encounter and one Director prediction.
#define BOSS_ROWS (2 * COOP_RECENT_SPAWNS + 2)

BossEncounter g_Encounters[2][BOSS_ROWS];
BossEncounter g_Published[2][BOSS_ROWS];
int g_EncounterCount[2], g_PublishedCount[2];
BossPredictionStatus g_Prediction[2], g_PublishedPrediction[2];
Handle g_EncounterWatch;
bool g_EncountersDirty, g_EncountersQueued, g_PublishingEncounters;
bool g_RefreshObserved;
float g_EncounterExpiry;

// Keep observed positions separate from the stored Versus schedule.
void TankSpawnEvent(Event event, const char[] name, bool dontBroadcast)
{
	if (!g_Runtime.mapReady)
		return;

	int userID = event.GetInt("userid");
	int client = GetClientOfUserId(userID);
	if (!client || !IsClientInGame(client))
		return;

	float origin[3];
	GetClientAbsOrigin(client, origin);
	float maxFlow = L4D2Direct_GetMapMaxFlowDistance();
	int percent = GetPositionPercent(origin, maxFlow);
	InvalidateEncounters();
	ReadTrain(g_Runtime.coop, maxFlow);
	// Match the actual spawn near the train, never by rounded flow alone.
	if (g_Train.found && !g_Train.observed && GetVectorDistance(origin, g_Train.origin) <= 64.0)
	{
		g_Train.observed = true;
		g_Train.identity = userID;
		if (percent >= 0)
			g_Train.percent = percent;
		return;
	}
	if (g_Runtime.coop)
		g_CoopTanks.Record(percent, userID);
	else
		g_VersusTanks.Record(percent, userID);
}

void TankDeathEvent(Event event, const char[] name, bool dontBroadcast)
{
	if (!g_Runtime.mapReady)
		return;

	int userID = event.GetInt("userid");
	if (userID <= 0)
		return;
	int client = GetClientOfUserId(userID);
	if (!client || !IsClientInGame(client) || L4D2_GetPlayerZombieClass(client) != L4D2ZombieClass_Tank)
		return;

	InvalidateEncounters();
	if (g_Train.observed && !g_Train.killed && g_Train.identity == userID)
	{
		g_Train.killed = true;
		return;
	}

	if (g_Runtime.coop)
		g_CoopTanks.Kill(userID, true);
	else
		g_VersusTanks.Kill(userID, true);
}

// Preserve the original spawn position across a change of Tank controller.
public void L4D_OnReplaceTank(int tank, int newtank)
{
	if (!g_Runtime.mapReady || tank < 1 || newtank < 1 || tank > MaxClients || newtank > MaxClients
		|| !IsClientInGame(tank) || !IsClientInGame(newtank))
		return;

	int oldID = GetClientUserId(tank);
	int newID = GetClientUserId(newtank);
	if (g_Train.observed && !g_Train.killed && g_Train.identity == oldID)
		g_Train.identity = newID;
	else
	{
		int slot = g_Runtime.coop ? g_CoopTanks.Find(oldID) : g_VersusTanks.Find(oldID);
		if (slot < 0)
			return;
		if (g_Runtime.coop)
			g_CoopTanks.refs[slot] = newID;
		else
			g_VersusTanks.refs[slot] = newID;
	}
}

void WitchSpawnEvent(Event event, const char[] name, bool dontBroadcast)
{
	if (!g_Runtime.mapReady)
		return;

	int witch = event.GetInt("witchid");
	if (witch <= MaxClients || !IsValidEntity(witch))
		return;

	// The Witch may not have a last known area yet during witch_spawn.
	float maxFlow = L4D2Direct_GetMapMaxFlowDistance();
	InvalidateEncounters();
	ReadBride(maxFlow);
	if (IsMapBride(witch))
		return;
	int percent = GetWitchPositionPercent(witch, maxFlow);
	int ref = EntIndexToEntRef(witch);
	if (g_Runtime.coop)
		g_CoopWitches.Record(percent, ref);
	else
		g_VersusWitches.Record(percent, ref);
}

void WitchKilledEvent(Event event, const char[] name, bool dontBroadcast)
{
	if (!g_Runtime.mapReady)
		return;

	int witch = event.GetInt("witchid");
	if (witch <= MaxClients || !IsValidEntity(witch))
		return;

	InvalidateEncounters();
	if (IsMapBride(witch))
	{
		g_Bride.killed = true;
		return;
	}

	int ref = EntIndexToEntRef(witch);
	if (g_Runtime.coop)
		g_CoopWitches.Kill(ref);
	else
		g_VersusWitches.Kill(ref);
}

void RegisterEncounterNatives()
{
	CreateNative("L4D2_GetSurvivorProgress", Native_SurvivorProgress);
	CreateNative("L4D2_GetBossCount", Native_BossCount);
	CreateNative("L4D2_GetBossEncounter", Native_BossEncounter);
	CreateNative("L4D2_GetNextBoss", Native_NextBoss);
	CreateNative("L4D2_GetBossPredictionStatus", Native_PredictionStatus);
}

bool ValidBoss(BossType type)
{
	return type == Boss_Tank || type == Boss_Witch;
}

int Native_SurvivorProgress(Handle plugin, int numParams)
{
	return L4D_HasMapStarted() && IsSupportedMode(L4D_GetGameModeType()) ? GetSurvivorProgressPercent(g_cvBossBuffer) : -1;
}

int Native_BossCount(Handle plugin, int numParams)
{
	BossType type = GetNativeCell(1);
	if (!ValidBoss(type))
		return 0;

	EnsureEncounters();
	return g_EncounterCount[type];
}

int Native_PredictionStatus(Handle plugin, int numParams)
{
	BossType type = GetNativeCell(1);
	if (!ValidBoss(type))
		return view_as<int>(Prediction_Unavailable);

	EnsureEncounters();
	return view_as<int>(g_Prediction[type]);
}

int Native_BossEncounter(Handle plugin, int numParams)
{
	BossType type = GetNativeCell(1);
	int index = GetNativeCell(2);
	if (!ValidBoss(type) || index < 0)
		return false;

	EnsureEncounters();
	if (index >= g_EncounterCount[type])
		return false;
	return SetNativeArray(3, g_Encounters[type][index], sizeof(BossEncounter)) == SP_ERROR_NONE;
}

int Native_NextBoss(Handle plugin, int numParams)
{
	BossType type = GetNativeCell(1);
	if (!ValidBoss(type))
		return false;

	EnsureEncounters();
	for (int i; i < g_EncounterCount[type]; i++)
	{
		if (g_Encounters[type][i].state == Boss_Predicted)
			return SetNativeArray(2, g_Encounters[type][i], sizeof(BossEncounter)) == SP_ERROR_NONE;
	}
	return false;
}

void AddEncounter(BossType type, BossState state, int percent, bool fixedSpawn, bool estimated, int activation = -1)
{
	if (g_EncounterCount[type] >= BOSS_ROWS)
		return;
	int index = g_EncounterCount[type]++;
	g_Encounters[type][index].type = type;
	g_Encounters[type][index].state = state;
	g_Encounters[type][index].spawnPercent = percent;
	g_Encounters[type][index].activationPercent = activation;
	g_Encounters[type][index].isStatic = fixedSpawn;
	g_Encounters[type][index].estimated = estimated;
}

void CollectEncounters(BossType type, BossSpawns records, StaticEncounter fixedBoss,
	float maxFlow, int spawn, int activation, BossPredictionStatus status, bool storedSchedule = false)
{
	bool coop = g_Runtime.coop;
	bool witch = type == Boss_Witch;
	ArrayList positions = new ArrayList(PositionWidth);
	records.Collect(positions);
	if (witch && maxFlow > 0.0)
		ReadLivingWitches(positions, maxFlow, records);

	int count = positions.Length;
	if (count > 2 * COOP_RECENT_SPAWNS)
		count = 2 * COOP_RECENT_SPAWNS;
	for (int i; i < count; i++)
	{
		AddEncounter(type, positions.Get(i, PositionKilled) ? Boss_Dead : Boss_Alive,
			positions.Get(i, PositionPercent), false, positions.Get(i, PositionEstimated) != 0);
	}
	delete positions;

	int fixedPercent = fixedBoss.found ? fixedBoss.percent : -1;
	bool hasStatic = fixedBoss.found;
	if (!coop && !hasStatic && !g_bIsRemix && g_Runtime.hasWitchAndTankifier && spawn == 0 && !count)
		hasStatic = witch ? IsStaticWitchMap() : IsStaticTankMap();

	if (hasStatic && fixedBoss.observed)
		AddEncounter(type, fixedBoss.killed ? Boss_Dead : Boss_Alive, fixedPercent, true, false);

	// Keep predictions together at the end. An unlocated static spawn sorts last.
	bool pending = hasStatic && !fixedBoss.observed;
	// Only a stored schedule needs an observation to infer that it was consumed.
	// A refresh invalidates only the flow prediction. Keep map spawns and observations.
	bool planned = coop ? spawn >= 0 : !g_Runtime.refreshPending && spawn > 0 && (!storedSchedule || !count);
	int at = activation >= 0 ? activation : spawn;
	if (pending && fixedPercent >= 0 && (!planned || fixedPercent <= at))
	{
		AddEncounter(type, Boss_Predicted, fixedPercent, true, false);
		pending = false;
	}
	if (planned)
		AddEncounter(type, Boss_Predicted, spawn, false, coop, activation);
	if (pending)
		AddEncounter(type, Boss_Predicted, fixedPercent, true, false);

	if (g_Runtime.refreshPending)
		status = Prediction_Pending;
	else if ((hasStatic && fixedPercent < 0) || (status != Prediction_Ready && g_EncounterCount[type] > 0))
		status = Prediction_Partial;
	g_Prediction[type] = status;
}

bool UsesStoredVersusSchedule()
{
	return g_bIsRemix || (g_Runtime.hasConfogl && LGO_IsMatchReady());
}

void EnsureEncounters()
{
	if (g_PublishingEncounters)
		return;

	if (!g_Runtime.mapReady || !L4D_HasMapStarted() || !LGO_CanInitializeMap(g_Runtime.hasConfogl)
		|| L4D_GetGameModeType() != (g_Runtime.coop ? GAMEMODE_COOP : GAMEMODE_VERSUS))
	{
		g_EncounterCount[0] = g_EncounterCount[1] = 0;
		g_Prediction[0] = g_Prediction[1] = (g_Runtime.awaitingConfigs || g_Runtime.mapReady)
			&& IsSupportedMode(L4D_GetGameModeType()) ? Prediction_Pending : Prediction_Unavailable;
		g_EncountersDirty = true;
		return;
	}

	float now = GetGameTime();
	if (!g_EncountersDirty && now < g_EncounterExpiry)
		return;

	g_EncountersDirty = false;
	g_EncounterExpiry = now + 0.25;
	g_EncounterCount[0] = g_EncounterCount[1] = 0;
	float maxFlow = L4D2Direct_GetMapMaxFlowDistance();
	ReadTrain(g_Runtime.coop, maxFlow);
	ReadBride(maxFlow);
	if (g_Runtime.coop)
	{
		BossReport report;
		report.tank = report.witch = report.tankActivation = report.witchActivation = -1;
		BossPredictionStatus status = maxFlow > 0.0 ? EstimateThreats(report, maxFlow) : Prediction_Pending;
		if (g_Active.stage != ActiveIdle && status == Prediction_Ready)
			status = report.tank < 0 && report.witch < 0 ? Prediction_Pending : Prediction_Partial;
		CollectEncounters(Boss_Tank, g_CoopTanks, g_Train, maxFlow, report.tank, report.tankActivation, status);
		CollectEncounters(Boss_Witch, g_CoopWitches, g_Bride, maxFlow, report.witch, report.witchActivation, status);
	}
	else
	{
		// Confogl and Remix supply their own schedule. Standalone Versus can have
		// another pending boss even after an earlier encounter of the same type.
		bool storedSchedule = UsesStoredVersusSchedule();
		int tank = g_iTankPercent;
		int witch = g_iWitchPercent;
		if (g_Runtime.refreshPending)
			g_RefreshObserved = true;
		else if (!storedSchedule && (tank >= 0 || witch >= 0))
		{
			// Wait for the normal first sample and preserve the legacy announced values.
			int half = InSecondHalfOfRound() ? 1 : 0;
			if (tank >= 0)
				tank = L4D2Direct_GetVSTankToSpawnThisRound(half)
					? RoundToNearest(L4D2Direct_GetVSTankFlowPercent(half) * 100.0) : 0;
			if (witch >= 0)
				witch = L4D2Direct_GetVSWitchToSpawnThisRound(half)
					? RoundToNearest(L4D2Direct_GetVSWitchFlowPercent(half) * 100.0) : 0;
		}
		CollectEncounters(Boss_Tank, g_VersusTanks, g_Train, maxFlow, tank, -1,
			tank < 0 ? Prediction_Pending : Prediction_Ready, storedSchedule);
		CollectEncounters(Boss_Witch, g_VersusWitches, g_Bride, maxFlow, witch, -1,
			witch < 0 ? Prediction_Pending : Prediction_Ready, storedSchedule);
	}
}

// Sort only the chat view. API indexes and equal-flow encounters keep their order.
void FormatVersusLine(BossType type, char[] line, int size)
{
	int order[BOSS_ROWS];
	int count = g_EncounterCount[type];
	for (int i; i < count; i++)
	{
		int percent = g_Encounters[type][i].spawnPercent;
		int at = i;
		while (at > 0 && percent >= 0)
		{
			int previous = g_Encounters[type][order[at - 1]].spawnPercent;
			if (previous >= 0 && previous <= percent)
				break;
			order[at] = order[at - 1];
			at--;
		}
		order[at] = i;
	}

	int used;
	bool pending;
	line[0] = '\0';
	for (int i; i < count; i++)
	{
		BossEncounter row;
		row = g_Encounters[type][order[i]];
		if (used)
			used += strcopy(line[used], size - used, ", ");
		if (!i || pending != (row.state == Boss_Predicted))
		{
			pending = row.state == Boss_Predicted;
			used += strcopy(line[used], size - used, pending ? "{red}" : "{olive}");
		}
		if (row.spawnPercent >= 0)
			used += WriteBossPercent(line[used], size - used, row.spawnPercent, row.state == Boss_Dead);
		if (row.isStatic)
			used += strcopy(line[used], size - used, row.spawnPercent >= 0 ? " ({static})" : "{static}");
	}
}

void BuildVersusReport(BossReport report)
{
	EnsureEncounters();
	report.dynamic = true;
	if (g_bCvarTankPercent && !g_bTankDisabled)
		FormatVersusLine(Boss_Tank, report.tankLine, sizeof(report.tankLine));
	if (g_bCvarWitchPercent && !g_bWitchDisabled)
		FormatVersusLine(Boss_Witch, report.witchLine, sizeof(report.witchLine));
}

bool HasEncounterListeners()
{
	return g_PredictionChanged != null && (g_PredictionChanged.FunctionCount || g_EncounterChanged.FunctionCount);
}

void StartEncounterWatch()
{
	if (g_EncounterWatch == null && g_PredictionChanged != null)
		g_EncounterWatch = CreateTimer(0.5, WatchEncounters, _, TIMER_REPEAT);
}

void StopEncounterWatch()
{
	delete g_EncounterWatch;
	g_EncountersQueued = false;
	g_EncountersDirty = true;
}

void ResetEncounters()
{
	g_RefreshObserved = false;
	g_CoopTanks.count = g_CoopWitches.count = 0;
	g_VersusTanks.count = g_VersusWitches.count = 0;
}

void InvalidateEncounters()
{
	g_EncountersDirty = true;
	if (g_EncountersQueued || !HasEncounterListeners())
		return;
	g_EncountersQueued = true;
	RequestFrame(PublishEncounters);
}

// Gaps can consume a threat area without generating any spawn event.
// Only sample on behalf of listeners. Getters work without subscriptions.
Action WatchEncounters(Handle timer)
{
	if (timer != g_EncounterWatch)
		return Plugin_Stop;
	if (g_Runtime.mapReady && !g_EncountersQueued && HasEncounterListeners())
		PublishEncounters(0);
	return Plugin_Continue;
}

bool SameEncounter(BossEncounter a, BossEncounter b)
{
	return a.state == b.state && a.activationPercent == b.activationPercent
		&& a.spawnPercent == b.spawnPercent && a.isStatic == b.isStatic && a.estimated == b.estimated;
}

bool PredictionsChanged(int type)
{
	// A reader can see Pending and defer an announcement even if the refresh
	// finishes before the next frame and returns the previous percentage.
	if (g_RefreshObserved && g_Prediction[type] != Prediction_Pending)
		return true;
	if (g_PublishedPrediction[type] != g_Prediction[type])
		return true;

	// An observation can shift the prediction indices without changing a prediction.
	int old = g_PublishedCount[type] - 1;
	int row = g_EncounterCount[type] - 1;
	while (row >= 0 && g_Encounters[type][row].state == Boss_Predicted)
	{
		if (old < 0 || !SameEncounter(g_Published[type][old], g_Encounters[type][row]))
			return true;
		row--;
		old--;
	}
	return old >= 0 && g_Published[type][old].state == Boss_Predicted;
}

void PublishEncounters(any data)
{
	g_EncountersQueued = false;
	if (g_PublishingEncounters || !HasEncounterListeners())
		return;

	EnsureEncounters();
	// Callbacks may read every row or request another update. Expose a
	// consistent snapshot throughout both forwards and defer new changes.
	g_PublishingEncounters = true;
	for (int type; type < 2; type++)
	{
		if (PredictionsChanged(type))
		{
			g_PublishedPrediction[type] = g_Prediction[type];
			Call_StartForward(g_PredictionChanged);
			Call_PushCell(type);
			Call_Finish();
		}
		int count = g_EncounterCount[type];
		for (int i; i < count || i < g_PublishedCount[type]; i++)
		{
			BossState state = Boss_Unknown;
			if (i < count)
			{
				if (i < g_PublishedCount[type] && SameEncounter(g_Published[type][i], g_Encounters[type][i]))
					continue;
				g_Published[type][i] = g_Encounters[type][i];
				state = g_Encounters[type][i].state;
			}
			Call_StartForward(g_EncounterChanged);
			Call_PushCell(type);
			Call_PushCell(i);
			Call_PushCell(state);
			Call_Finish();
		}
		g_PublishedCount[type] = count;
	}
	g_RefreshObserved = false;
	g_PublishingEncounters = false;
}
