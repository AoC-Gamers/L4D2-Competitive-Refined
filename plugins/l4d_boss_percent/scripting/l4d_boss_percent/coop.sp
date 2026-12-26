// Keep each command reply to one chat line per boss, even on custom campaigns.
#define COOP_RECENT_SPAWNS 10

// Ten recorded spawns can each need 12 bytes including the separator and
// U+0336 on three digits. Allow another ten live readings, a pair and a static label.
#define BOSS_LINE_SIZE (COOP_RECENT_SPAWNS * 18 + 96)

enum
{
	PositionPercent,
	PositionKilled,
	PositionEstimated,
	PositionWidth
}

void AddCoopPosition(ArrayList positions, int percent, bool killed = false, bool estimated = false)
{
	int row = positions.Push(percent);
	positions.Set(row, killed, PositionKilled);
	positions.Set(row, estimated, PositionEstimated);
}

enum struct BossSpawns
{
	int count;
	int percent[COOP_RECENT_SPAWNS];
	int refs[COOP_RECENT_SPAWNS]; // Tank user IDs or Witch entity references.
	bool killed[COOP_RECENT_SPAWNS];

	int Find(int ref)
	{
		for (int i; i < this.count && i < COOP_RECENT_SPAWNS; i++)
			if (this.refs[i] == ref)
				return i;
		return -1;
	}

	void Record(int flow, int ref = INVALID_ENT_REFERENCE)
	{
		if (flow < 0 || (ref != INVALID_ENT_REFERENCE && this.Find(ref) >= 0))
			return;

		int slot = this.count++ % COOP_RECENT_SPAWNS;
		this.percent[slot] = flow;
		this.refs[slot] = ref;
		this.killed[slot] = false;
	}

	void Kill(int ref, bool reusable = false)
	{
		int slot = this.Find(ref);
		if (slot < 0)
			return;
		this.killed[slot] = true;
		// A Tank client can spawn again during the same round.
		if (reusable)
			this.refs[slot] = INVALID_ENT_REFERENCE;
	}

	void Collect(ArrayList positions)
	{
		for (int i; i < this.count && i < COOP_RECENT_SPAWNS; i++)
			AddCoopPosition(positions, this.percent[i], this.killed[i]);
	}
}

BossSpawns g_CoopTanks;
BossSpawns g_CoopWitches;
BossSpawns g_VersusTanks;
BossSpawns g_VersusWitches;

int GetBossFlowPercent(float flow, float maxFlow)
{
	if (maxFlow > 0.0 && flow >= 0.0 && flow <= maxFlow)
		return RoundToNearest(100.0 * flow / maxFlow);
	return -1;
}

int GetPositionPercent(float origin[3], float maxFlow)
{
	Address area = L4D2Direct_GetTerrorNavArea(origin);
	if (area == Address_Null)
		return -1;

	return GetBossFlowPercent(L4D2Direct_GetTerrorNavAreaFlow(area), maxFlow);
}

int GetWitchPositionPercent(int witch, float maxFlow)
{
	float origin[3];
	GetEntPropVector(witch, Prop_Send, "m_vecOrigin", origin);
	return GetPositionPercent(origin, maxFlow);
}

int GetLivingWitchPercent(int witch, float maxFlow)
{
	if (maxFlow <= 0.0)
		return -1;

	// The AI retains its last known area while a roaming Witch crosses NAV gaps.
	int percent = GetBossFlowPercent(L4D_GetInfectedFlowDistance(witch), maxFlow);
	return percent >= 0 ? percent : GetWitchPositionPercent(witch, maxFlow);
}

// Verify the x86 field displacements before reading the Director.
// Never call CDirector::GetThreatType. Even a query can advance its roster.
#define COOP_ROSTER_OFFSET 0x444
#define COOP_INDEX_OFFSET  0x450
#define COOP_ALLOW_OFFSET  0x4F5
#define COOP_GAP           9

enum struct BossReport
{
	bool dynamic;
	int tank;
	int witch;
	int tankActivation;
	int witchActivation;
	char tankLine[BOSS_LINE_SIZE];
	char witchLine[BOSS_LINE_SIZE];
}

ArrayList g_ThreatAreaIds;
ConVar g_cvNoBosses;
ConVar g_cvNoSpecials;
ConVar g_cvForceTank;
ConVar g_cvForceWitch;

bool MatchesOperand(File file, int offset, int expected)
{
	int value;
	return file.Seek(offset, SEEK_SET) && file.ReadInt32(value) && value == expected;
}

#include "active_area.sp"

bool MatchesDirectorLayout(const char[] path, int indexPos, int rosterPos, int allowPos)
{
	File file = OpenFile(path, "rb");
	if (file == null)
		return false;

	bool match = MatchesOperand(file, indexPos, COOP_INDEX_OFFSET)
		&& MatchesOperand(file, rosterPos, COOP_ROSTER_OFFSET)
		&& MatchesOperand(file, allowPos, COOP_ALLOW_OFFSET);
	if (match && MatchesActiveLayout(file, L4D_GetServerOS() == SERVER_OS_LINUX))
		g_cvSpawnRange = FindConVar("z_spawn_range");
	delete file;
	return match;
}

void InitializeCoop()
{
	g_cvNoBosses = FindConVar("director_no_bosses");
	g_cvNoSpecials = FindConVar("director_no_specials");
	g_cvForceTank = FindConVar("director_force_tank");
	g_cvForceWitch = FindConVar("director_force_witch");

	g_cvSpawnRange = null;
	g_Runtime.coopLayoutVerified = false;
	switch (L4D_GetServerOS())
	{
		case SERVER_OS_LINUX:
			g_Runtime.coopLayoutVerified = MatchesDirectorLayout("bin/server_srv.so", 0x86CA9E, 0x86CAA5, 0x86CAF1);
		case SERVER_OS_WINDOWS:
			g_Runtime.coopLayoutVerified = MatchesDirectorLayout("bin/server.dll", 0x265527, 0x26552E, 0x26554B);
	}
	StartActivation();
}

void ResetCoopAttempt()
{
	ResetActivation();
	delete g_ThreatAreaIds;
}

// Collect already added recorded spawns. Only a Witch without a valid
// spawn location needs a live estimate, for example after a late load.
void ReadLivingWitches(ArrayList positions, float maxFlow, BossSpawns records)
{
	int brideSlot = g_Bride.observed ? records.Find(g_Bride.identity) : -1;
	int witch = -1;
	while ((witch = FindEntityByClassname(witch, "witch")) != -1)
	{
		if (GetEntProp(witch, Prop_Data, "m_iHealth") <= 0)
			continue;

		int slot = records.Find(EntIndexToEntRef(witch));
		if (IsMapBride(witch))
		{
			// A spawn event may have preceded model or spawner initialization.
			brideSlot = slot;
			if (g_Bride.percent < 0)
				g_Bride.percent = slot >= 0 ? records.percent[slot] : GetLivingWitchPercent(witch, maxFlow);
			continue;
		}
		if (slot >= 0)
			continue;

		int percent = GetLivingWitchPercent(witch, maxFlow);
		if (percent >= 0)
			AddCoopPosition(positions, percent, false, true);
	}
	if (brideSlot >= 0)
		positions.Erase(brideSlot);
}

bool EligibleThreat(Address area)
{
	return area != Address_Null && IsThreatMarker(L4D_GetNavArea_SpawnAttributes(area));
}

bool IsThreatMarker(int flags)
{
	return (flags & NAV_SPAWN_THREAT) != 0 && !(flags & (NAV_SPAWN_PLAYER_START | NAV_SPAWN_CHECKPOINT
		| NAV_SPAWN_EMPTY | NAV_SPAWN_RESCUE_CLOSET | NAV_SPAWN_FINALE));
}

// Only cache IDs within an attempt. A disappearing marker can be a gap with
// no spawn event, so recheck the flags before assigning the remaining slots.
void FindThreatAreas()
{
	ArrayList areas = new ArrayList();
	L4D_GetAllNavAreas(areas);
	g_ThreatAreaIds = new ArrayList();
	int count = areas.Length;
	for (int i = 0; i < count; i++)
	{
		Address area = areas.Get(i);
		if (EligibleThreat(area))
			g_ThreatAreaIds.Push(L4D_GetNavAreaID(area));
	}
	delete areas;
}

bool ValidRoster(const int roster[3])
{
	int seen;
	for (int i = 0; i < 3; i++)
	{
		if (roster[i] < L4D2_ZOMBIE_CLASS_WITCH || roster[i] > COOP_GAP)
			return false;
		seen |= 1 << roster[i];
	}
	return seen == ((1 << L4D2_ZOMBIE_CLASS_WITCH) | (1 << L4D2_ZOMBIE_CLASS_TANK) | (1 << COOP_GAP));
}

bool IsCoopTankRejected(int rosterIndex, bool &known)
{
	known = false;
	// Older Tankifier versions provide the Versus natives only.
	if (!g_Runtime.hasWitchAndTankifier
		|| GetFeatureStatus(FeatureType_Native, "GetCoopTankDecision") != FeatureStatus_Available)
		return false;

	int slot;
	bool accepted;
	known = GetCoopTankDecision(slot, accepted) && slot == rosterIndex;
	return known && !accepted;
}

enum
{
	ZoneSpawn,
	ZoneActivation,
	ZoneID,
	ZoneWidth
}

int CompareZoneSpawn(int a, int b, Handle array, Handle data)
{
	ArrayList zones = view_as<ArrayList>(array);
	float first = zones.Get(a, ZoneSpawn);
	float second = zones.Get(b, ZoneSpawn);
	if (first != second)
		return first < second ? -1 : 1;

	int firstID = zones.Get(a, ZoneID);
	int secondID = zones.Get(b, ZoneID);
	return (firstID > secondID) - (firstID < secondID);
}

int CompareZoneActivation(int a, int b, Handle array, Handle data)
{
	ArrayList zones = view_as<ArrayList>(array);
	float first = zones.Get(a, ZoneActivation);
	float second = zones.Get(b, ZoneActivation);
	if (first != second)
		return first < second ? -1 : 1;

	return CompareZoneSpawn(a, b, array, data);
}

// Simulate only the remaining markers. Never advance the Director or the
// provider's queue. Each report starts again from the live cursor.
bool PredictEncounters(BossReport report, ArrayList flows, float maxFlow, int roster[3], int index, bool allowTank)
{
	int blocked = L4D2_GetScriptValueInt("DisallowThreatType", 0);
	int zones = flows.Length;
	int ahead, zone;
	int lastThreat = COOP_GAP;
	bool accepted;
	bool decisionKnown = true;
	bool needTank = allowTank && blocked != L4D2_ZOMBIE_CLASS_TANK;
	bool needWitch = blocked != L4D2_ZOMBIE_CLASS_WITCH;
	while (zone < zones && (needTank || needWitch))
	{
		if (index == sizeof(roster))
		{
			// Older providers can supply the current Tank check alone.
			if (!ahead && (!g_Runtime.hasWitchAndTankifier
				|| GetFeatureStatus(FeatureType_Native, "GetCoopThreatRoster") != FeatureStatus_Available))
				break;
			ahead++;
			if (!GetCoopThreatRoster(ahead, lastThreat, roster, accepted) || !ValidRoster(roster))
				break;
			index = 0;
		}

		// A skipped final slot shuffles with 9 and retries the same marker.
		// A placed boss or gap shuffles with its own class and spends the marker.
		int slot = index++;
		int type = roster[slot];
		lastThreat = COOP_GAP;
		if (type == blocked)
			continue;
		if (type == L4D2_ZOMBIE_CLASS_TANK && (!needTank || (ahead ? !accepted : IsCoopTankRejected(slot, decisionKnown))))
			continue;

		lastThreat = type;
		int row = zone++;
		if (type == COOP_GAP || (type == L4D2_ZOMBIE_CLASS_WITCH && !needWitch))
			continue;

		int percent = GetBossFlowPercent(flows.Get(row, ZoneSpawn), maxFlow);
		int activation = GetBossFlowPercent(flows.Get(row, ZoneActivation), maxFlow);
		if (type == L4D2_ZOMBIE_CLASS_TANK)
		{
			report.tank = percent;
			report.tankActivation = activation;
			needTank = false;
		}
		else
		{
			report.witch = percent;
			report.witchActivation = activation;
			needWitch = false;
		}
	}
	return decisionKnown && (zone == zones || (!needTank && !needWitch));
}

BossPredictionStatus EstimateThreats(BossReport report, float maxFlow)
{
	if (!g_Runtime.coopLayoutVerified || L4D_IsFinaleActive())
		return Prediction_Unavailable;
	if (g_cvNoSpecials != null && g_cvNoSpecials.BoolValue)
		return Prediction_Ready;
	if ((g_cvForceTank != null && g_cvForceTank.BoolValue) || (g_cvForceWitch != null && g_cvForceWitch.BoolValue))
		return Prediction_Unavailable;

	Address director = L4D_GetPointer(POINTER_DIRECTOR);
	if (director == Address_Null)
		return Prediction_Unavailable;
	if (L4D2_GetScriptValueInt("ProhibitBosses", g_cvNoBosses != null && g_cvNoBosses.BoolValue))
		return Prediction_Ready;

	int index = LoadFromAddress(director + view_as<Address>(COOP_INDEX_OFFSET), NumberType_Int32);
	int allowTank = LoadFromAddress(director + view_as<Address>(COOP_ALLOW_OFFSET), NumberType_Int8);
	int roster[3];
	for (int i = 0; i < sizeof(roster); i++)
		roster[i] = LoadFromAddress(director + view_as<Address>(COOP_ROSTER_OFFSET + i * 4), NumberType_Int32);
	if (index < 0 || index >= sizeof(roster) || (allowTank != 0 && allowTank != 1) || !ValidRoster(roster))
		return Prediction_Unavailable;

	if (g_ThreatAreaIds == null)
		FindThreatAreas();

	if (g_cvSpawnRange != null && (g_Active.range != SpawnRange() || g_Active.maxFlow != maxFlow))
	{
		g_ActivationCount = 0;
		if (g_Active.stage != ActiveStart)
			StartActivation();
	}

	// Compare unrounded distances. A single missing estimate makes the
	// whole snapshot use spawn order, including markers consumed by gaps.
	bool complete = true;
	ArrayList flows = new ArrayList(ZoneWidth);
	for (int i = g_ThreatAreaIds.Length - 1; i >= 0; i--)
	{
		int id = g_ThreatAreaIds.Get(i);
		Address area = L4D_GetNavAreaByID(id);
		if (!EligibleThreat(area))
		{
			g_ThreatAreaIds.Erase(i);
			continue;
		}

		float flow = L4D2Direct_GetTerrorNavAreaFlow(area);
		if (!(flow >= 0.0 && flow <= maxFlow))
		{
			// An unplaced area could shift every subsequent prediction.
			delete flows;
			return Prediction_Unavailable;
		}
		float activation = ActivationFlow(id);
		if (!(activation >= 0.0 && activation <= maxFlow))
			complete = false;

		int row = flows.Push(flow);
		flows.Set(row, activation, ZoneActivation);
		flows.Set(row, id, ZoneID);
	}
	if (flows.Length > 1)
		flows.SortCustom(complete ? CompareZoneActivation : CompareZoneSpawn);

	bool covered = PredictEncounters(report, flows, maxFlow, roster, index, allowTank != 0);
	delete flows;
	return covered && complete ? Prediction_Ready : Prediction_Partial;
}

// U+0336 is a two-byte combining mark. Leave the percent sign unmarked.
int WriteBossPercent(char[] output, int size, int percent, bool killed)
{
	if (!killed)
		return FormatEx(output, size, "%d%%", percent);

	char digits[4], marked[11];
	int length = IntToString(percent, digits, sizeof(digits));
	int used;
	for (int i; i < length; i++)
	{
		marked[used++] = digits[i];
		marked[used++] = 0xCC;
		marked[used++] = 0xB6;
	}
	marked[used++] = '%';
	marked[used] = '\0';
	return strcopy(output, size, marked);
}

// Sort a prediction by its activation, keeping the NAV estimate in the same item.
void FormatCoopLine(ArrayList positions, int activation, int spawn, char[] line, int size, StaticEncounter encounter)
{
	int prediction = activation >= 0 ? activation : spawn;
	bool pendingStatic = encounter.found;
	positions.Sort(Sort_Ascending, Sort_Integer);
	int count = positions.Length;
	if (count > 2 * COOP_RECENT_SPAWNS)
		count = 2 * COOP_RECENT_SPAWNS;

	int used;
	bool green;
	line[0] = '\0';
	for (int i; i < count || prediction >= 0 || pendingStatic;)
	{
		if (used)
			used += FormatEx(line[used], size - used, ", ");
		int next = i < count ? positions.Get(i, PositionPercent) : 101;
		if (pendingStatic && encounter.percent < next && (prediction < 0 || encounter.percent < prediction))
		{
			green = encounter.observed;
			if (encounter.percent >= 0)
			{
				used += strcopy(line[used], size - used, green ? "{olive}" : "{red}");
				used += WriteBossPercent(line[used], size - used, encounter.percent, encounter.killed);
				used += strcopy(line[used], size - used, " ({static})");
			}
			else
				used += FormatEx(line[used], size - used, "{static}");
			pendingStatic = false;
		}
		else if (prediction >= 0 && prediction < next)
		{
			if (activation >= 0)
				used += FormatEx(line[used], size - used, "{red}[%d%%, ~%d%%]", activation, spawn);
			else
				used += FormatEx(line[used], size - used, "{red}~%d%%", spawn);
			prediction = -1;
			green = false;
		}
		else
		{
			if (!green)
				used += strcopy(line[used], size - used, "{olive}");
			used += WriteBossPercent(line[used], size - used, next, positions.Get(i, PositionKilled));
			i++;
			green = true;
		}
	}
}

void BuildCoopReport(BossReport report)
{
	report.dynamic = true;
	report.tank = -1;
	report.witch = -1;
	report.tankActivation = -1;
	report.witchActivation = -1;
	report.tankLine[0] = '\0';
	report.witchLine[0] = '\0';

	bool showWitch = g_bCvarWitchPercent && !g_bWitchDisabled;
	bool showTank = g_bCvarTankPercent && !g_bTankDisabled;
	if (!showWitch && !showTank)
		return;

	float maxFlow;
	if (L4D_HasMapStarted() && L4D_GetGameModeType() == GAMEMODE_COOP)
		maxFlow = L4D2Direct_GetMapMaxFlowDistance();
	if (maxFlow > 0.0)
		EstimateThreats(report, maxFlow);

	ArrayList positions = new ArrayList(PositionWidth);
	if (showTank)
	{
		if (maxFlow > 0.0)
			ReadTrain(true, maxFlow);
		g_CoopTanks.Collect(positions);
		FormatCoopLine(positions, report.tankActivation, report.tank,
			report.tankLine, sizeof(report.tankLine), g_Train);
	}
	if (showWitch)
	{
		positions.Clear();
		g_CoopWitches.Collect(positions);
		if (maxFlow > 0.0)
		{
			ReadBride(maxFlow);
			ReadLivingWitches(positions, maxFlow, g_CoopWitches);
		}
		FormatCoopLine(positions, report.witchActivation, report.witch,
			report.witchLine, sizeof(report.witchLine), g_Bride);
	}
	delete positions;
}

void PrintBossLine(int client, const char[] tag, const char[] line, bool disabled, const char[] empty)
{
	if (disabled || !line[0])
		CPrintToChat(client, "%t %t", tag, disabled ? "Disabled" : empty);
	else if (StrContains(line, "{static}") != -1)
	{
		char localized[BOSS_LINE_SIZE];
		strcopy(localized, sizeof(localized), line);
		LocalizeStaticLine(localized, sizeof(localized), client, StrEqual(tag, "TagWitch"));
		CPrintToChat(client, "%t %s", tag, localized);
	}
	else
		CPrintToChat(client, "%t %s", tag, line);
}
