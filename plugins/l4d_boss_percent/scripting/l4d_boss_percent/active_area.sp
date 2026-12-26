// Coop Active Area Set. Only the server's directed ladder and elevator links
// require private NAV fields. Keep the ordinary threat report independent.
#define ACTIVE_MAX_AREAS 16384
#define ACTIVE_MAX_LINKS 65536
#define ACTIVE_MAX_MARKERS 32
#define ACTIVE_BATCH 96
#define ACTIVE_SEARCH_BATCH 256

enum struct ActiveNode
{
	float center[3];
	float low[3];
	float high[3];
	float routeFlow;
	bool blocked;
	int first;
	int groundEnd;
	int end;
	int incoming;
	int incomingCount;

	int stamp;
	float distance;
	int order;
	int heapIndex;
}

enum struct ActiveLink
{
	int from;
	int to;
	int next;
	float length;
}

enum struct Activation
{
	int id;
	int node;
	float flow;
}

enum ActiveStage
{
	ActiveIdle,
	ActiveStart,
	ActiveGeometry,
	ActiveLinks,
	ActiveReverse,
	ActiveForward
}

enum struct ActiveSearch
{
	int generation;
	ActiveStage stage;
	float range;
	float maxFlow;
	int cursor;
	int links;
	int markerCount;
	int marker;
	int source;
	int stamp;
	int serial;
	int heapSize;
	ArrayList areas;
	ArrayList neighbors;
	ArrayList candidates;
	StringMap indices;
}

ActiveSearch g_Active;
ActiveNode g_Nav[ACTIVE_MAX_AREAS];
ActiveLink g_Links[ACTIVE_MAX_LINKS];
// Reports keep reading the last set while geometry is enumerated in batches.
Activation g_Activation[ACTIVE_MAX_MARKERS];
int g_ActivationCount;
Activation g_ScannedMarkers[ACTIVE_MAX_MARKERS];
int g_Heap[ACTIVE_MAX_AREAS];
ConVar g_cvSpawnRange;

bool MatchesActiveLayout(File file, bool linux)
{
	// CNavArea + 0x68/0x6C, CNavLadder forward/left/right/bottom,
	// elevator bit and the 8-byte landing records at CNavArea + 0x88.
	if (linux)
		return MatchesOperand(file, 0x9E0FE2, 0x8B68478B)
			&& MatchesOperand(file, 0x9E128E, 0x0488748B)
			&& MatchesOperand(file, 0x9E1292, 0x85245E8B)
			&& MatchesOperand(file, 0x9E1090, 0x85285E8B)
			&& MatchesOperand(file, 0x9E1180, 0x852C5E8B)
			&& MatchesOperand(file, 0x9E152A, 0x316C578B)
			&& MatchesOperand(file, 0x9E15E4, 0x8534588B)
			&& MatchesOperand(file, 0x9E16C9, 0x405747F6)
			&& MatchesOperand(file, 0x9E16CF, 0x88)
			&& MatchesOperand(file, 0x9E179C, 0x04F05C8B);

	return MatchesOperand(file, 0x32F988, 0x8568478D)
		&& MatchesOperand(file, 0x32F9A9, 0x0498748B)
		&& MatchesOperand(file, 0x32F9AD, 0x8324468B)
		&& MatchesOperand(file, 0x32F9DC, 0x8328468B)
		&& MatchesOperand(file, 0x32FA04, 0x832C468B)
		&& MatchesOperand(file, 0x32FA2B, 0x856C778D)
		&& MatchesOperand(file, 0x32FA49, 0x0498448B)
		&& MatchesOperand(file, 0x32FA4D, 0x8334488B)
		&& MatchesOperand(file, 0x32FAB9, 0xC154478B)
		&& MatchesOperand(file, 0x32FACA, 0x88)
		&& MatchesOperand(file, 0x32FAE9, 0x04D8548B);
}

void ReleaseActiveGraph()
{
	delete g_Active.areas;
	delete g_Active.neighbors;
	delete g_Active.candidates;
	delete g_Active.indices;
	g_Active.stage = ActiveIdle;
}

void ResetActivation(bool keepEstimates = false)
{
	g_Active.generation++;
	ReleaseActiveGraph();
	g_Active.markerCount = 0;
	if (!keepEstimates)
		g_ActivationCount = 0;
}

void StartActivation()
{
	bool supported = g_Runtime.coop && g_Runtime.coopLayoutVerified && g_cvSpawnRange != null;
	ResetActivation(supported);
	if (!supported)
		return;

	InvalidateEncounters();
	g_Active.stage = ActiveStart;
	RequestFrame(BuildActivation, g_Active.generation);
}

void NavBlocked(Event event, const char[] name, bool dontBroadcast)
{
	// A door can change many areas in the same tick.
	if (g_Runtime.coop && g_Active.stage != ActiveStart)
		StartActivation();
}

float SpawnRange()
{
	return L4D2_GetScriptValueFloat("ZombieSpawnRange", g_cvSpawnRange.FloatValue);
}

float ActivationFlow(int areaID)
{
	for (int i; i < g_ActivationCount; i++)
		if (g_Activation[i].id == areaID)
			return g_Activation[i].flow;
	return -1.0;
}

bool ReadActiveNode(int i)
{
	Address area = g_Active.areas.Get(i);
	if (area == Address_Null)
		return false;
	char key[16];
	IntToString(view_as<int>(area), key, sizeof(key));
	if (!g_Active.indices.SetValue(key, i, false))
		return false;

	L4D_GetNavAreaCenter(area, g_Nav[i].center);
	L4D_GetNavAreaPos(area, g_Nav[i].low);
	L4D_GetNavAreaSize(area, g_Nav[i].high);
	for (int axis; axis < 2; axis++)
		g_Nav[i].high[axis] += g_Nav[i].low[axis];

	int flags = L4D_GetNavArea_SpawnAttributes(area);
	g_Nav[i].incoming = -1;
	g_Nav[i].incomingCount = 0;
	g_Nav[i].blocked = (flags & NAV_SPAWN_STOP_SCAN) != 0 || L4D_NavArea_IsBlocked(area, -1, false);
	g_Nav[i].routeFlow = -1.0;
	if (g_Nav[i].blocked)
		return true;

	if (flags & NAV_SPAWN_ESCAPE_ROUTE)
	{
		float flow = L4D2Direct_GetTerrorNavAreaFlow(area);
		if (flow >= 0.0 && flow <= g_Active.maxFlow)
			g_Nav[i].routeFlow = flow;
	}
	if (IsThreatMarker(flags))
	{
		if (g_Active.markerCount >= ACTIVE_MAX_MARKERS)
			return false;
		int marker = g_Active.markerCount++;
		int id = L4D_GetNavAreaID(area);
		g_ScannedMarkers[marker].id = id;
		g_ScannedMarkers[marker].node = i;
		g_ScannedMarkers[marker].flow = ActivationFlow(id);
	}
	return true;
}

bool LinkActiveNode(int from, Address area)
{
	int to;
	char key[16];
	IntToString(view_as<int>(area), key, sizeof(key));
	if (!g_Active.indices.GetValue(key, to))
		return false;
	if (g_Nav[to].blocked || from == to)
		return true;
	if (g_Active.links >= ACTIVE_MAX_LINKS || ++g_Nav[to].incomingCount > 256)
		return false;

	int link = g_Active.links++;
	g_Links[link].from = from;
	g_Links[link].to = to;
	g_Links[link].length = GetVectorDistance(g_Nav[from].center, g_Nav[to].center);
	g_Links[link].next = g_Nav[to].incoming;
	g_Nav[to].incoming = link;
	return true;
}

Address NavPointer(Address base, int offset)
{
	return view_as<Address>(LoadFromAddress(base + view_as<Address>(offset), NumberType_Int32));
}

bool ReadSpecialLinks(int from, Address area, int offset)
{
	Address list = NavPointer(area, offset);
	if (list == Address_Null)
		return false;
	int count = LoadFromAddress(list, NumberType_Int32);
	if (count < 0 || count > 64)
		return false;

	for (int i; i < count; i++)
	{
		if (offset == 0x88)
		{
			Address landing = NavPointer(list, 4 + i * 8);
			if (landing != Address_Null && !LinkActiveNode(from, landing))
				return false;
			continue;
		}

		Address ladder = NavPointer(list, 4 + i * 4);
		if (ladder == Address_Null)
			return false;
		// Behind (0x30) is never an ascent target.
		int last = offset == 0x68 ? 0x2C : 0x34;
		for (int field = offset == 0x68 ? 0x24 : 0x34; field <= last; field += 4)
		{
			Address target = NavPointer(ladder, field);
			if (target != Address_Null && !LinkActiveNode(from, target))
				return false;
		}
	}
	return true;
}

bool ReadActiveLinks(int i)
{
	if (g_Nav[i].blocked)
		return true;
	Address area = g_Active.areas.Get(i);
	g_Nav[i].first = g_Active.links;
	g_Active.neighbors.Clear();
	for (int dir; dir < 4; dir++)
		L4D_NavArea_GetAdjacentAreas(area, dir, g_Active.neighbors);
	int count = g_Active.neighbors.Length;
	if (count > 256)
		return false;
	for (int j; j < count; j++)
		if (!LinkActiveNode(i, g_Active.neighbors.Get(j)))
			return false;

	g_Nav[i].groundEnd = g_Active.links;
	if (!ReadSpecialLinks(i, area, 0x68) || !ReadSpecialLinks(i, area, 0x6C))
		return false;
	if ((L4D_GetNavArea_AttributeFlags(area) & NAV_BASE_HAS_ELEVATOR) && !ReadSpecialLinks(i, area, 0x88))
		return false;
	g_Nav[i].end = g_Active.links;
	return true;
}

// Reuse the distance heap. Reverse relaxation only filters origins. The
// forward pass marks on first discovery and breaks ties in insertion order.
bool EarlierNode(int a, int b)
{
	return g_Nav[a].distance < g_Nav[b].distance
		|| (g_Nav[a].distance == g_Nav[b].distance && g_Nav[a].order < g_Nav[b].order);
}

void SetHeapNode(int pos, int node)
{
	g_Heap[pos] = node;
	g_Nav[node].heapIndex = pos;
}

void QueueNode(int node, float cost)
{
	int pos;
	if (g_Nav[node].stamp == g_Active.stamp)
		pos = g_Nav[node].heapIndex;
	else
	{
		g_Nav[node].stamp = g_Active.stamp;
		g_Nav[node].order = g_Active.serial++;
		pos = g_Active.heapSize++;
	}
	g_Nav[node].distance = cost;
	while (pos > 0)
	{
		int parent = (pos - 1) / 2;
		if (!EarlierNode(node, g_Heap[parent]))
			break;
		SetHeapNode(pos, g_Heap[parent]);
		pos = parent;
	}
	SetHeapNode(pos, node);
}

int PopNode()
{
	int top = g_Heap[0];
	int last = g_Heap[--g_Active.heapSize];
	int pos;
	while (2 * pos + 1 < g_Active.heapSize)
	{
		int child = 2 * pos + 1;
		if (child + 1 < g_Active.heapSize && EarlierNode(g_Heap[child + 1], g_Heap[child]))
			child++;
		if (!EarlierNode(g_Heap[child], last))
			break;
		SetHeapNode(pos, g_Heap[child]);
		pos = child;
	}
	SetHeapNode(pos, last);
	g_Nav[top].heapIndex = -1;
	return top;
}

void BeginScan(int source)
{
	g_Active.source = source;
	g_Active.stamp++;
	g_Active.serial = 0;
	g_Active.heapSize = 0;
	QueueNode(source, 0.0);
}

// Horizontal distance from the survivor area's center to the target rectangle.
bool WithinSpawnRange(int source, int target)
{
	float squared;
	for (int axis; axis < 2; axis++)
	{
		float p = g_Nav[source].center[axis];
		float d = g_Nav[target].low[axis] - p;
		if (d < 0.0)
			d = p - g_Nav[target].high[axis];
		if (d > 0.0)
			squared += d * d;
	}
	return squared < g_Active.range * g_Active.range;
}

void VisitNeighbor(int from, int to, float length, bool reverse)
{
	bool seen = g_Nav[to].stamp == g_Active.stamp;
	if (seen && (!reverse || g_Nav[to].heapIndex < 0))
		return;

	float cost = g_Nav[from].distance + length;
	float limit = g_Active.range * 1.5;
	if (reverse)
	{
		// Allow for float summation in the opposite order. Only the forward
		// pass enforces the strict limit and intermediate rectangle tests.
		if (cost > limit + 1.0 || (seen && cost >= g_Nav[to].distance))
			return;
	}
	else if (cost >= limit || !WithinSpawnRange(g_Active.source, to))
	{
		g_Nav[to].stamp = g_Active.stamp;
		return;
	}
	QueueNode(to, cost);
}

void ExpandNode(int node, bool reverse)
{
	// Ground connections work both ways. Ladder and elevator links are
	// reversed only for the candidate filter.
	int edge = g_Nav[node].first;
	for (; edge < g_Nav[node].groundEnd; edge++)
		VisitNeighbor(node, g_Links[edge].to, g_Links[edge].length, reverse);
	for (int i = g_Nav[node].incoming; i != -1; i = g_Links[i].next)
	{
		int from = g_Links[i].from;
		if (reverse || i < g_Nav[from].groundEnd)
			VisitNeighbor(node, from, g_Links[i].length, reverse);
	}
	if (!reverse)
		for (; edge < g_Nav[node].end; edge++)
			VisitNeighbor(node, g_Links[edge].to, g_Links[edge].length, false);
}

void BeginMarker()
{
	g_Active.stage = ActiveReverse;
	g_Active.candidates.Clear();
	BeginScan(g_Activation[g_Active.marker].node);
}

void FinishMarker(float flow = -1.0)
{
	// A completed search with no route also supersedes the previous result.
	g_Activation[g_Active.marker].flow = flow;
	InvalidateEncounters();
	if (++g_Active.marker < g_Active.markerCount)
		BeginMarker();
	else
		ReleaseActiveGraph();
}

// Confirm candidate origins by increasing flow. The first success is the
// earliest activation on the escape route, regardless of the eventual path.
void SearchActivation()
{
	int target = g_Activation[g_Active.marker].node;
	for (int work; work < ACTIVE_SEARCH_BATCH; work++)
	{
		if (!g_Active.heapSize)
		{
			if (g_Active.stage == ActiveReverse)
			{
				g_Active.candidates.Sort(Sort_Ascending, Sort_Float);
				g_Active.stage = ActiveForward;
				g_Active.cursor = 0;
			}
			if (g_Active.cursor == g_Active.candidates.Length)
			{
				FinishMarker();
				return;
			}
			BeginScan(g_Active.candidates.Get(g_Active.cursor++, 1));
		}

		int node = PopNode();
		bool reverse = g_Active.stage == ActiveReverse;
		if (reverse && g_Nav[node].routeFlow >= 0.0 && WithinSpawnRange(node, target))
		{
			int pos = g_Active.candidates.Push(g_Nav[node].routeFlow);
			g_Active.candidates.Set(pos, node, 1);
		}
		if (!reverse && node == target)
		{
			FinishMarker(g_Nav[g_Active.source].routeFlow);
			return;
		}
		ExpandNode(node, reverse);
	}
}

void BuildActivation(any generation)
{
	if (generation != g_Active.generation || !g_Runtime.coop || !g_Runtime.mapReady)
		return;

	if (g_Active.stage == ActiveStart)
	{
		if (!L4D_HasMapStarted() || L4D_GetGameModeType() != GAMEMODE_COOP)
		{
			ResetActivation();
			return;
		}
		float range = SpawnRange();
		float maxFlow = L4D2Direct_GetMapMaxFlowDistance();
		if (range != g_Active.range || maxFlow != g_Active.maxFlow)
			g_ActivationCount = 0;
		g_Active.range = range;
		g_Active.maxFlow = maxFlow;
		if (!(g_Active.range > 0.0 && g_Active.maxFlow > 0.0))
		{
			ResetActivation();
			return;
		}
		g_Active.areas = new ArrayList();
		L4D_GetAllNavAreas(g_Active.areas);
		if (!g_Active.areas.Length || g_Active.areas.Length > ACTIVE_MAX_AREAS)
		{
			ResetActivation();
			return;
		}
		g_Active.indices = new StringMap();
		g_Active.neighbors = new ArrayList();
		g_Active.cursor = g_Active.links = 0;
		g_Active.stage = ActiveGeometry;
	}
	else if (g_Active.stage == ActiveGeometry || g_Active.stage == ActiveLinks)
	{
		bool geometry = g_Active.stage == ActiveGeometry;
		int count = g_Active.areas.Length;
		for (int n; n < ACTIVE_BATCH && g_Active.cursor < count; n++, g_Active.cursor++)
		{
			bool ok = geometry ? ReadActiveNode(g_Active.cursor) : ReadActiveLinks(g_Active.cursor);
			if (!ok)
			{
				ResetActivation();
				return;
			}
		}
		if (g_Active.cursor == count)
		{
			if (!g_Active.markerCount)
			{
				ResetActivation();
				return;
			}
			if (geometry)
			{
				// Publish only surviving IDs. An interrupted scan cannot erase later entries.
				g_ActivationCount = g_Active.markerCount;
				for (int i; i < g_ActivationCount; i++)
					g_Activation[i] = g_ScannedMarkers[i];
				g_Active.cursor = 0;
				g_Active.stage = ActiveLinks;
			}
			else
			{
				delete g_Active.indices;
				delete g_Active.neighbors;
				delete g_Active.areas;
				g_Active.candidates = new ArrayList(2);
				g_Active.marker = 0;
				BeginMarker();
			}
		}
	}
	else if (g_Active.stage != ActiveIdle)
		SearchActivation();

	if (g_Active.stage != ActiveIdle)
		RequestFrame(BuildActivation, generation);
}
