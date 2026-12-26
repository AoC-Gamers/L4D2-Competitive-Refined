// Survivor progress by CanadaRox and Visor, adapted for Refined.

// Returns 0–100 for the leading living survivor, or -1 when unavailable.
// The Director's furthest flow is a high-water mark. Current progress can decrease.
int GetSurvivorProgressPercent(ConVar bossBuffer)
{
	int leader = L4D_GetHighestFlowSurvivor();
	if (leader < 1 || leader > MaxClients || !IsClientInGame(leader)
		|| L4D_GetClientTeam(leader) != L4DTeam_Survivor || !IsPlayerAlive(leader))
		return -1;

	Address area = L4D_GetLastKnownArea(leader);
	if (area == Address_Null)
		return -1;

	float flow = L4D2Direct_GetTerrorNavAreaFlow(area);
	float mapFlow = L4D2Direct_GetMapMaxFlowDistance();
	if (flow < 0.0 || mapFlow <= 0.0)
		return -1;

	float progress = flow;
	if (L4D_IsVersusMode())
	{
		if (bossBuffer == null)
			return -1;
		progress += bossBuffer.FloatValue;
	}
	if (progress <= 0.0)
		return 0;
	if (progress >= mapFlow)
		return 100;

	return RoundToNearest(100.0 * progress / mapFlow);
}
