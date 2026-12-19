#if defined _l4d2_player_stats_modules_damage_report_included
	#endinput
#endif
#define _l4d2_player_stats_modules_damage_report_included

// Adapted from L4D2 Display Infected HP by Visor and A1m (see NOTICES.md).
// Skills owns damage. Only remember what this survivor has already seen.
enum struct PinReport
{
	int survivorUserid;
	int damage;
	float time;
}

static ArrayList g_PinReports[MAXPLAYERS + 1];
static Handle g_DragTimers[MAXPLAYERS + 1];

void DamageReport_ResetInfected(int infected)
{
	delete g_DragTimers[infected];
	delete g_PinReports[infected];
}

void DamageReport_ResetAll()
{
	for (int infected = 1; infected <= MaxClients; infected++)
	{
		DamageReport_ResetInfected(infected);
	}
}

bool DamageReport_CanPrint(int infected, int survivor)
{
	return g_cvDamageReport.BoolValue && g_Runtime.hasPlayerSkills
		&& Stats_IsRoundLive() && Stats_IsTrackingEnabled() && Stats_IsTrackingAnnounceEnabled()
		&& IsValidInfected(infected) && IsPlayerAlive(infected)
		&& IsValidSurvivor(survivor) && !IsFakeClient(survivor) && IsPlayerAlive(survivor);
}

void DamageReport_OnPin(int infected, int survivor, bool dragging)
{
	if (!DamageReport_CanPrint(infected, survivor))
	{
		return;
	}

	delete g_DragTimers[infected];
	if (!dragging)
	{
		DamageReport_Print(infected, survivor);
		return;
	}

	// A tongue can paralyze a survivor without reaching choke_start.
	DataPack data;
	g_DragTimers[infected] = CreateDataTimer(1.1, DamageReport_CheckDrag, data, TIMER_FLAG_NO_MAPCHANGE);
	data.WriteCell(GetClientUserId(infected));
	data.WriteCell(GetClientUserId(survivor));
}

Action DamageReport_CheckDrag(Handle timer, DataPack data)
{
	data.Reset();
	int infected = GetClientOfUserId(data.ReadCell());
	int survivor = GetClientOfUserId(data.ReadCell());
	if (!infected || g_DragTimers[infected] != timer)
	{
		return Plugin_Stop;
	}

	g_DragTimers[infected] = null;
	if (DamageReport_CanPrint(infected, survivor)
		&& GetEntPropEnt(survivor, Prop_Send, "m_tongueOwner") == infected
		&& GetGameTime() - GetEntPropFloat(survivor, Prop_Send, "m_tongueVictimTimer", 0) >= 1.0)
	{
		DamageReport_Print(infected, survivor);
	}
	return Plugin_Stop;
}

void DamageReport_Print(int infected, int survivor)
{
	// Skills versions before 1.2 register the same library without this native.
	if (GetFeatureStatus(FeatureType_Native, "PlayerSkills_GetSiLifeDamage") != FeatureStatus_Available)
	{
		return;
	}

	int total = PlayerSkills_GetSiLifeDamage(infected, survivor);
	if (total <= 0)
	{
		return;
	}

	// Only allocate history for infected who actually triggered a message.
	if (g_PinReports[infected] == null)
	{
		g_PinReports[infected] = new ArrayList(sizeof(PinReport));
	}

	PinReport report;
	int userid = GetClientUserId(survivor);
	int index = g_PinReports[infected].FindValue(userid, PinReport::survivorUserid);
	float now = GetGameTime();
	if (index != -1)
	{
		g_PinReports[infected].GetArray(index, report, sizeof(report));
		if (total <= report.damage || now - report.time <= g_cvGhostDelayMin.FloatValue)
		{
			return;
		}
	}

	int damage = total - report.damage;
	report.survivorUserid = userid;
	report.damage = total;
	report.time = now;
	if (index == -1)
	{
		g_PinReports[infected].PushArray(report, sizeof(report));
	}
	else
	{
		g_PinReports[infected].SetArray(index, report, sizeof(report));
	}

	int zombieClass = view_as<int>(GetClientZombieClass(infected));
	CPrintToChat(survivor, "%t %t", "Tag", "PinDamageReport", infected, L4D2_InfectedNames[zombieClass], damage);
}
