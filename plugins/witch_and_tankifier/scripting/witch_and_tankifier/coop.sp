#define TANKIFIER_GAMEDATA "witch_and_tankifier"
#define TANKIFIER_SELECT "Tankifier::GetThreatType"
#define TANKIFIER_SHUFFLE "Tankifier::ShuffleThreatRoster"
#define THREAT_ROSTER 0x444
#define THREAT_INDEX 0x450
#define THREAT_ALLOW_TANK 0x4F5
#define THREAT_LIMIT 126
#define NATIVE_LIMIT 75
#define COOP_ROSTER_QUEUE 32
#define COOP_GAP 9

enum struct CoopSelection
{
	DynamicDetour select;
	DynamicDetour shuffle;
	CodePageGuard selectPage;
	CodePageGuard shufflePage;
	MemoryPatch pass;
	MemoryPatch skip;
	MemoryPatch active;
	bool selectPre;
	bool selectPost;
	bool shufflePre;
	bool shufflePost;
	bool enabled;
	int depth;
	int generation;
	int roundGeneration;
	Address director;
	int plans[COOP_ROSTER_QUEUE];
	int head;
	int lastThreat;
	bool retryPending;
	int order;
	int slot;
	int limit;
}

CoopSelection g_Coop;

// The queue stays dormant in g_Coop while detached. Only a matching
// snapshot permits reusing it when the Coop hooks are reattached.
enum struct SuspendedDecision
{
	Address director;
	int order;
	int index;
	int limit;
}

SuspendedDecision g_Suspended;

int DirectorInt(Address base, int offset)
{
	return LoadFromAddress(base + view_as<Address>(offset), NumberType_Int32);
}

// Encode the three classes so a different order cannot inherit a pending roll.
int ReadRoster(Address director, int &index, int &slot, bool exhausted = false)
{
	if (director == Address_Null)
		return 0;

	index = DirectorInt(director, THREAT_INDEX);
	if (exhausted ? index != 3 : (index < 0 || index >= 3))
		return 0;

	int order, seen;
	for (int i = 0; i < 3; i++)
	{
		int type = DirectorInt(director, THREAT_ROSTER + 4 * i);
		if (type < L4D2_ZOMBIE_CLASS_WITCH || type > COOP_GAP || (seen & (1 << type)))
			return 0;
		seen |= 1 << type;
		order = order * 10 + type;
		if (type == L4D2_ZOMBIE_CLASS_TANK)
			slot = i;
	}
	return order;
}

bool EligibleTank(Address director, int &index)
{
	if (!g_Coop.enabled || !g_Coop.order || g_Coop.retryPending || L4D_GetGameModeType() != GAMEMODE_COOP
		|| director != g_Coop.director || director != L4D_GetPointer(POINTER_DIRECTOR) || L4D_IsFinaleActive())
		return false;

	int slot;
	return ReadRoster(director, index, slot) == g_Coop.order && index <= g_Coop.slot
		&& LoadFromAddress(director + view_as<Address>(THREAT_ALLOW_TANK), NumberType_Int8) == 1;
}

void SuspendCoopDecision()
{
	// Another pause or mode switch can arrive while we still await Ready.
	// The first pause already detached the hooks and saved the live roster.
	if (!g_Coop.enabled)
		return;

	g_Suspended.order = 0;
	if (!g_Coop.order || g_Coop.depth || g_Coop.retryPending)
		return;

	// During a mode switch Left 4 DHooks already reports the destination mode.
	Address director = L4D_GetPointer(POINTER_DIRECTOR);
	int index, slot;
	if (director != g_Coop.director || ReadRoster(director, index, slot) != g_Coop.order)
		return;

	g_Suspended.director = director;
	g_Suspended.order = g_Coop.order;
	g_Suspended.index = index;
	g_Suspended.limit = g_Coop.limit;
}

// Six permutations x two possible repeat-Tank swaps x four Tank rolls.
// Reject the last 32 values of the 31-bit stream to give each ticket equal weight.
int DrawRosterPlan()
{
	int draw;
	do
	{
		draw = GetURandomInt();
	}
	while (draw >= 0x7FFFFFE0);
	return draw % 48;
}

void SwapThreats(int roster[3], int a, int b)
{
	int temp = roster[a];
	roster[a] = roster[b];
	roster[b] = temp;
}

// The last threat is known only when the Director requests the next roster.
// Resolve the reserved choices without consuming random numbers.
int ResolveRoster(int plan, int lastThreat, int roster[3])
{
	roster[0] = L4D2_ZOMBIE_CLASS_WITCH;
	roster[1] = L4D2_ZOMBIE_CLASS_TANK;
	roster[2] = COOP_GAP;
	SwapThreats(roster, 2, plan % 3);
	SwapThreats(roster, 1, (plan / 3) % 2);
	if (lastThreat == L4D2_ZOMBIE_CLASS_TANK && roster[0] == L4D2_ZOMBIE_CLASS_TANK)
		SwapThreats(roster, 0, 1 + (plan / 6) % 2);
	return plan < 36 ? 100 : 0;
}

// A future roster can still contain a Witch after Tank eligibility expires.
bool CanPreviewRoster(int &index)
{
	int slot;
	return g_Coop.enabled && g_Coop.order && !g_Coop.depth && !g_Coop.retryPending
		&& L4D_GetGameModeType() == GAMEMODE_COOP && !L4D_IsFinaleActive()
		&& g_Coop.director == L4D_GetPointer(POINTER_DIRECTOR)
		&& ReadRoster(g_Coop.director, index, slot) == g_Coop.order;
}

int Native_GetCoopThreatRoster(Handle plugin, int numParams)
{
	int ahead = GetNativeCell(1);
	int lastThreat = GetNativeCell(2);
	int index;
	if (ahead < 1 || ahead > COOP_ROSTER_QUEUE || lastThreat < L4D2_ZOMBIE_CLASS_WITCH
		|| lastThreat > COOP_GAP || !CanPreviewRoster(index))
		return false;

	int roster[3];
	int plan = g_Coop.plans[(g_Coop.head + ahead - 1) % COOP_ROSTER_QUEUE];
	int limit = ResolveRoster(plan, lastThreat, roster);
	if (SetNativeArray(3, roster, sizeof(roster)) != SP_ERROR_NONE)
		return false;
	SetNativeCellRef(4, limit == 100);
	return true;
}

void PrintCoopRoster(int client)
{
	int index;
	if (!CanPreviewRoster(index))
		return;

	int next[3], afterTank[3];
	int plan = g_Coop.plans[g_Coop.head];
	int limit = ResolveRoster(plan, COOP_GAP, next);
	ResolveRoster(plan, L4D2_ZOMBIE_CLASS_TANK, afterTank);
	ReplyToCommand(client, "[Tankifier] Roster %d, index %d. Next %d%d%d (after Tank %d%d%d), threshold %d",
		g_Coop.order, index, next[0], next[1], next[2], afterTank[0], afterTank[1], afterTank[2], limit);
}

int DrawTankLimit()
{
	return GetURandomInt() < 0x60000000 ? 100 : 0;
}

void PlanRoster(Address director, bool resume = false)
{
	g_Coop.generation++;
	g_Coop.retryPending = false;
	g_Coop.director = director;
	int index;
	g_Coop.order = ReadRoster(director, index, g_Coop.slot);
	if (!g_Coop.order)
		return;

	if (resume && g_Suspended.director == director && g_Suspended.order == g_Coop.order
		&& g_Suspended.index == index)
		g_Coop.limit = g_Suspended.limit;
	else
	{
		// Keep the engine's initial permutation, including on late load.
		g_Coop.limit = index <= g_Coop.slot ? DrawTankLimit() : 0;
		g_Coop.head = 0;
		for (int i; i < COOP_ROSTER_QUEUE; i++)
			g_Coop.plans[i] = DrawRosterPlan();
	}
	PrintDebug("[Coop] generation %d, roster %d, Tank slot %d, threshold %d",
		g_Coop.generation, g_Coop.order, g_Coop.slot, g_Coop.limit);
}

void SyncCoopRound()
{
	if (!g_Coop.enabled)
		return;

	// Reset normally shuffled already. Never redraw just because round_start
	// followed the shuffle. Also support late load and a missed reset.
	if (g_Coop.roundGeneration == g_Coop.generation || !g_Coop.order)
		PlanRoster(L4D_GetPointer(POINTER_DIRECTOR));
	g_Coop.roundGeneration = g_Coop.generation;
}

bool HasCoopDecision(int &slot)
{
	int index;
	if (!g_Coop.enabled || g_Coop.depth || !EligibleTank(L4D_GetPointer(POINTER_DIRECTOR), index))
		return false;
	slot = g_Coop.slot;
	return true;
}

int Native_GetCoopTankDecision(Handle plugin, int numParams)
{
	int slot;
	if (!HasCoopDecision(slot))
		return false;
	SetNativeCellRef(1, slot);
	SetNativeCellRef(2, g_Coop.limit == 100);
	return true;
}

void DisableCoopSelection(const char[] reason)
{
	g_Coop.enabled = false;
	g_Coop.order = 0;
	LogError("[Coop] %s. Tank preselection disabled.", reason);
}

void RestoreLimit()
{
	if (g_Coop.active == null)
		return;

	g_Coop.active.Disable();
	g_Coop.active = null;
	if (!g_Coop.pass.Validate())
		DisableCoopSelection("Unexpected comparison after restoring GetThreatType");
}

void ApplyDecision(Address director)
{
	int index;
	if (!EligibleTank(director, index))
		return;

	// A script exclusion can skip the preceding class inside the same call.
	// The Director always rejects that class regardless of the comparison.
	if (g_Coop.slot > index + 1)
		return;

	MemoryPatch patch = g_Coop.limit == 100 ? g_Coop.pass : g_Coop.skip;
	if (!patch.Enable())
	{
		DisableCoopSelection("Could not apply the verified GetThreatType patch");
		return;
	}
	g_Coop.active = patch;
	if (LoadFromAddress(patch.Address, NumberType_Int8) != g_Coop.limit)
	{
		RestoreLimit();
		DisableCoopSelection("Unexpected active Tank threshold");
	}
}

MRESReturn OnSelectPre(Address director, DHookReturn result)
{
	if (++g_Coop.depth != 1)
	{
		RestoreLimit();
		DisableCoopSelection("Reentrant GetThreatType");
	}
	else
		ApplyDecision(director);
	return MRES_Ignored;
}

MRESReturn OnSelectPost(Address director, DHookReturn result)
{
	RestoreLimit();
	if (--g_Coop.depth == 0 && g_Coop.enabled && g_Coop.order && result.Value == L4D2_ZOMBIE_CLASS_TANK)
	{
		// Placement occurs after this function. Hide the consumed decision
		// until we know whether the same slot survived a failed placement.
		g_Coop.retryPending = true;
		RequestFrame(CheckTankRetry, g_Coop.generation);
	}
	return MRES_Ignored;
}

void CheckTankRetry(int generation)
{
	if (!g_Coop.enabled || generation != g_Coop.generation || !g_Coop.retryPending)
		return;
	g_Coop.retryPending = false;
	Address director = L4D_GetPointer(POINTER_DIRECTOR);
	int index;
	// A placement retry is a fresh Tank check in the same roster. Keep all
	// future orders, even after a successful Tank makes later Tanks ineligible.
	if (EligibleTank(director, index) && index == g_Coop.slot)
		g_Coop.limit = DrawTankLimit();
}

MRESReturn OnShufflePre(Address director, DHookParam params)
{
	RestoreLimit();
	g_Coop.lastThreat = 0;
	int index, slot;
	// Both runtime paths advance the cursor to 3 before calling Shuffle.
	// Startup and reset can shuffle repeatedly, even before round_start.
	if (g_Coop.enabled && g_Coop.order && director == g_Coop.director
		&& director == L4D_GetPointer(POINTER_DIRECTOR) && L4D_GetGameModeType() == GAMEMODE_COOP
		&& !L4D_IsFinaleActive() && ReadRoster(director, index, slot, true) == g_Coop.order)
	{
		int last = params.Get(1);
		if (last >= L4D2_ZOMBIE_CLASS_WITCH && last <= COOP_GAP)
			g_Coop.lastThreat = last;
	}
	g_Coop.order = 0;
	return MRES_Ignored;
}

void ConsumeRoster(Address director, int lastThreat)
{
	int roster[3];
	int limit = ResolveRoster(g_Coop.plans[g_Coop.head], lastThreat, roster);
	// Only replace the three writable data cells. The engine has performed
	// its own random calls and reset the cursor. Keep its eligibility byte.
	for (int i; i < 3; i++)
		StoreToAddress(director + view_as<Address>(THREAT_ROSTER + 4 * i), roster[i], NumberType_Int32, false);

	int index;
	g_Coop.order = ReadRoster(director, index, g_Coop.slot);
	g_Coop.limit = limit;
	g_Coop.retryPending = false;
	g_Coop.generation++;
	g_Coop.plans[g_Coop.head] = DrawRosterPlan();
	g_Coop.head = (g_Coop.head + 1) % COOP_ROSTER_QUEUE;
	PrintDebug("[Coop] generation %d, reserved roster %d, previous %d, Tank slot %d, threshold %d",
		g_Coop.generation, g_Coop.order, lastThreat, g_Coop.slot, limit);
}

MRESReturn OnShufflePost(Address director, DHookParam params)
{
	int last = g_Coop.lastThreat;
	g_Coop.lastThreat = 0;
	if (!g_Coop.enabled || director != L4D_GetPointer(POINTER_DIRECTOR)
		|| L4D_GetGameModeType() != GAMEMODE_COOP)
		return MRES_Ignored;

	int index, slot;
	if (last && director == g_Coop.director && !L4D_IsFinaleActive()
		&& ReadRoster(director, index, slot) && index == 0)
		ConsumeRoster(director, last);
	else
		PlanRoster(director);

	// A rejected final slot resumes the same selector at the new first slot.
	if (g_Coop.depth == 1)
		ApplyDecision(director);
	return MRES_Ignored;
}

bool RestoreDetourPages()
{
	bool selectOK = g_Coop.selectPage == null || g_Coop.selectPage.Restore();
	bool shuffleOK = g_Coop.shufflePage == null || g_Coop.shufflePage.Restore();
	return selectOK && shuffleOK;
}

bool AttachCoop(GameData config)
{
	Address select = config.GetMemSig(TANKIFIER_SELECT);
	Address shuffle = config.GetMemSig(TANKIFIER_SHUFFLE);
	if (select == Address_Null || shuffle == Address_Null || select == shuffle
		|| DirectorInt(select, 14) != THREAT_INDEX || DirectorInt(select, 21) != THREAT_ROSTER
		|| DirectorInt(select, 97) != THREAT_ALLOW_TANK
		|| DirectorInt(shuffle, 0x23) != THREAT_ROSTER || DirectorInt(shuffle, 0x2D) != THREAT_ROSTER + 4
		|| DirectorInt(shuffle, 0x37) != THREAT_ROSTER + 8 || DirectorInt(shuffle, 0xA8) != THREAT_INDEX)
		return false;

	g_Coop.pass = MemoryPatch.CreateFromConf(config, "Tankifier::PassTankRoll");
	g_Coop.skip = MemoryPatch.CreateFromConf(config, "Tankifier::SkipTankRoll");
	if (!g_Coop.pass || !g_Coop.skip || g_Coop.pass.Address != select + view_as<Address>(THREAT_LIMIT)
		|| g_Coop.skip.Address != g_Coop.pass.Address || !g_Coop.pass.Validate() || !g_Coop.skip.Validate()
		|| LoadFromAddress(g_Coop.pass.Address, NumberType_Int8) != NATIVE_LIMIT)
		return false;

	g_Coop.selectPage = CodePageGuard.Capture(config, TANKIFIER_SELECT);
	g_Coop.shufflePage = CodePageGuard.Capture(config, TANKIFIER_SHUFFLE);
	if (!g_Coop.selectPage || !g_Coop.shufflePage)
		return false;

	g_Coop.shuffle = new DynamicDetour(shuffle, CallConv_THISCALL, ReturnType_Void, ThisPointer_Address);
	g_Coop.select = new DynamicDetour(select, CallConv_THISCALL, ReturnType_Int, ThisPointer_Address);
	if (!g_Coop.shuffle || !g_Coop.select)
		return false;
	g_Coop.shuffle.AddParam(HookParamType_Int);
	g_Coop.shufflePost = g_Coop.shuffle.Enable(Hook_Post, OnShufflePost);
	g_Coop.shufflePre = g_Coop.shuffle.Enable(Hook_Pre, OnShufflePre);
	g_Coop.selectPost = g_Coop.select.Enable(Hook_Post, OnSelectPost);
	g_Coop.selectPre = g_Coop.select.Enable(Hook_Pre, OnSelectPre);
	return RestoreDetourPages() && g_Coop.selectPre && g_Coop.selectPost && g_Coop.shufflePre && g_Coop.shufflePost;
}

void StartCoop()
{
	AttachCoopSelection();
	g_Suspended.order = 0;
}

void AttachCoopSelection()
{
	if (L4D_GetServerOS() != SERVER_OS_LINUX)
	{
		LogMessage("[Coop] Tank preselection requires Linux. Keeping the Director's native random check.");
		return;
	}
	if (GetFeatureStatus(FeatureType_Native, "CodePageGuard.Capture") != FeatureStatus_Available
		|| GetFeatureStatus(FeatureType_Native, "CodePageGuard.Restore") != FeatureStatus_Available)
	{
		LogMessage("[Coop] Source Scramble 0.8.2 required for Tank preselection. Keeping the native check.");
		return;
	}

	char path[PLATFORM_MAX_PATH];
	BuildPath(Path_SM, path, sizeof(path), "gamedata/%s.txt", TANKIFIER_GAMEDATA);
	GameData config;
	if (FileExists(path))
		config = new GameData(TANKIFIER_GAMEDATA);
	bool attached = config != null && AttachCoop(config);
	delete config;
	if (!attached)
	{
		StopCoop();
		DisableCoopSelection("Check witch_and_tankifier.txt, signatures, Director offsets, threshold and detour pages");
		return;
	}

	g_Coop.enabled = true;
	PlanRoster(L4D_GetPointer(POINTER_DIRECTOR), true);
	if (g_Runtime.roundStarted)
		g_Coop.roundGeneration = g_Coop.generation;
}

void StopCoop()
{
	g_Coop.enabled = false;
	g_Coop.order = 0;
	g_Coop.depth = 0;
	g_Coop.lastThreat = 0;
	g_Coop.generation++;
	RestoreLimit();
	if (g_Coop.selectPre && !g_Coop.select.Disable(Hook_Pre, OnSelectPre))
		LogError("[Coop] Could not detach GetThreatType pre hook");
	if (g_Coop.selectPost && !g_Coop.select.Disable(Hook_Post, OnSelectPost))
		LogError("[Coop] Could not detach GetThreatType post hook");
	if (g_Coop.shufflePre && !g_Coop.shuffle.Disable(Hook_Pre, OnShufflePre))
		LogError("[Coop] Could not detach ShuffleThreatRoster pre hook");
	if (g_Coop.shufflePost && !g_Coop.shuffle.Disable(Hook_Post, OnShufflePost))
		LogError("[Coop] Could not detach ShuffleThreatRoster post hook");
	g_Coop.selectPre = g_Coop.selectPost = false;
	g_Coop.shufflePre = g_Coop.shufflePost = false;
	delete g_Coop.select;
	delete g_Coop.shuffle;
	if (!RestoreDetourPages())
		LogError("[Coop] Failed to restore detour page permissions");
	delete g_Coop.selectPage;
	delete g_Coop.shufflePage;
	delete g_Coop.pass;
	delete g_Coop.skip;
}
