// These named map encounters are independent of the Director's flow schedule.
enum struct StaticEncounter
{
	bool found;
	bool observed;
	bool killed;
	int identity; // Tank user ID or Witch entity reference.
	float origin[3];
	int percent;

	void Reset()
	{
		this.found = false;
		this.observed = false;
		this.killed = false;
		this.identity = INVALID_ENT_REFERENCE;
		this.percent = -1;
	}

	void Locate(const char[] target)
	{
		if (this.found)
			return;

		int entity = -1;
		char name[64];
		while ((entity = FindEntityByClassname(entity, "info_zombie_spawn")) != -1)
		{
			GetEntPropString(entity, Prop_Data, "m_iName", name, sizeof(name));
			if (!StrEqual(name, target))
				continue;

			GetEntPropVector(entity, Prop_Data, "m_vecOrigin", this.origin);
			this.found = true;
			this.percent = -1;
			return;
		}
	}

	void Read(const char[] target, float maxFlow)
	{
		this.Locate(target);
		if (!this.found || this.percent >= 0 || maxFlow <= 0.0)
			return;

		this.percent = GetPositionPercent(this.origin, maxFlow);
		if (this.percent < 0)
		{
			Address area = L4D_GetNearestNavArea(this.origin, 100.0);
			if (area != Address_Null)
				this.percent = GetBossFlowPercent(L4D2Direct_GetTerrorNavAreaFlow(area), maxFlow);
		}
	}
}

StaticEncounter g_Train;
StaticEncounter g_Bride;

void ReadTrain(bool coop, float maxFlow)
{
	if (StrEqual(g_sCurrentMap, "c7m1_docks", false))
		g_Train.Read(coop ? "spawn_train_tank_coop" : "spawn_train_tank_versus", maxFlow);
}

void ReadBride(float maxFlow)
{
	if (StrEqual(g_sCurrentMap, "c6m1_riverbank", false))
		g_Bride.Read("bridewitch", maxFlow);
}

// The map spawns the bride before a late plugin load can observe witch_spawn.
// Match the model, then keep its entity reference even if the Witch moves.
bool IsMapBride(int witch)
{
	if (!g_Bride.found)
		return false;
	int ref = EntIndexToEntRef(witch);
	if (g_Bride.observed)
		return g_Bride.identity == ref;

	char model[PLATFORM_MAX_PATH];
	GetEntPropString(witch, Prop_Data, "m_ModelName", model, sizeof(model));
	if (!StrEqual(model, "models/infected/witch_bride.mdl", false))
		return false;

	g_Bride.identity = ref;
	g_Bride.observed = true;
	return true;
}

bool ReadVersusBride()
{
	if (g_bWitchDisabled || !StrEqual(g_sCurrentMap, "c6m1_riverbank", false))
		return false;

	ReadBride(L4D2Direct_GetMapMaxFlowDistance());
	return g_Bride.found;
}

bool ReadVersusTrain()
{
	if (g_bTankDisabled || !StrEqual(g_sCurrentMap, "c7m1_docks", false))
		return false;

	ReadTrain(false, L4D2Direct_GetMapMaxFlowDistance());
	return g_Train.found;
}

// A report can be shared by several players. Translate only at delivery time.
void LocalizeStaticLine(char[] line, int size, int language, bool witch)
{
	char label[32];
	FormatEx(label, sizeof(label), "%T", witch ? "BrideWitchStatic" : "TrainTankStatic", language);
	ReplaceString(line, size, "{static}", label);
}

void FormatVersusStatic(char[] values, int size, int language, bool witch)
{
	int fixedPercent = witch ? g_Bride.percent : g_Train.percent;
	int scheduled = witch ? g_iWitchPercent : g_iTankPercent;
	if (fixedPercent < 0)
	{
		if (scheduled > 0)
			FormatEx(values, size, "%d%%, {static}", scheduled);
		else
			strcopy(values, size, "{static}");
	}
	else if (scheduled <= 0)
		FormatEx(values, size, "%d%% ({static})", fixedPercent);
	else if (scheduled <= fixedPercent)
		FormatEx(values, size, "%d%%, %d%% ({static})", scheduled, fixedPercent);
	else
		FormatEx(values, size, "%d%% ({static}), %d%%", fixedPercent, scheduled);
	LocalizeStaticLine(values, size, language, witch);
}
