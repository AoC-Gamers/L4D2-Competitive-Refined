Action CmdBonus(int client, int args)
{
	char	   sCmdType[64];
	char	   sCustomAmount[32];
	char	   sCustomPercent[32];
	int		   author		  = 0;
	SMPlusMode scoreMode	  = GetScoreMode();
	float	   fHealthBonus	  = 0.0;
	float	   fDamageBonus	  = 0.0;
	float	   fPillsBonus	  = 0.0;
	float	   fMaxPillsBonus = 0.0;
	float	   fBaseTotalBonus = 0.0;
	float	   fExternalTotalBonus = 0.0;
	float	   fEffectiveTotalBonus = 0.0;
	float	   fMaxTotalBonus = 0.0;

	if (!SMPlus_IsScoremodSupported() || g_Runtime.roundOver || !client || !IsClientInGame(client))
	{
		return Plugin_Handled;
	}

	GetCmdArg(1, sCmdType, sizeof(sCmdType));
	author = GetBonusMessageAuthor();

	if (scoreMode == SMPlusMode_Legacy)
	{
		int currentRound = GetLegacyCurrentRoundNumber();
		int maxBonus	 = GetLegacyMaxBonus();
		int currentBonus = GetLegacyCurrentRoundFinalBonus();
		fExternalTotalBonus = GetExternalBonus(SMPlusBonusType_Total);
		FormatSignedBonusValue(sCustomPercent, sizeof(sCustomPercent), CalculateBonusPercent(fExternalTotalBonus, float(maxBonus)), true);

		if (currentRound == 2)
		{
			PrintBonusMessage(client, author, "%t %t", "Tag", "RoundBonusSimplePrevious", 1, g_LegacyRound.firstScore, maxBonus, CalculateBonusPercent(float(g_LegacyRound.firstScore), float(maxBonus)));
		}

		currentBonus += RoundToFloor(fExternalTotalBonus);
		if (fExternalTotalBonus != 0.0)
		{
			PrintBonusMessage(client, author, "%t %t", "Tag", "RoundBonusLiteCustom", currentRound, currentBonus, maxBonus, CalculateBonusPercent(float(currentBonus), float(maxBonus)), sCustomPercent);
		}
		else
		{
			PrintBonusMessage(client, author, "%t %t", "Tag", "RoundBonusLite", currentRound, currentBonus, maxBonus, CalculateBonusPercent(float(currentBonus), float(maxBonus)));
		}
		return Plugin_Handled;
	}

	fHealthBonus   = GetSurvivorHealthBonus();
	fDamageBonus   = GetSurvivorDamageBonus();
	fPillsBonus	   = GetSurvivorPillBonus();
	fMaxPillsBonus = float(g_iPillWorth * g_iTeamSize);
	fBaseTotalBonus = fHealthBonus + fDamageBonus + fPillsBonus;
	fExternalTotalBonus = GetExternalBonus(SMPlusBonusType_Total);
	fEffectiveTotalBonus = fBaseTotalBonus + fExternalTotalBonus;
	fMaxTotalBonus = g_fMapHealthBonus + g_fMapDamageBonus + fMaxPillsBonus;
	FormatSignedBonusValue(sCustomAmount, sizeof(sCustomAmount), fExternalTotalBonus);
	FormatSignedBonusValue(sCustomPercent, sizeof(sCustomPercent), CalculateBonusPercent(fExternalTotalBonus, fMaxTotalBonus), true);

	if (StrEqual(sCmdType, "full"))
	{
		if (GameRules_GetProp("m_bInSecondHalfOfRound"))
		{
			PrintBonusSummary(client, author, 0, g_fSurvivorBonus[0] + fExternalTotalBonus,
				RoundToFloor(g_fMapBonus + fMaxPillsBonus), fExternalTotalBonus != 0.0 ? sCustomPercent : "");
		}

		if (fExternalTotalBonus != 0.0)
		{
			PrintBonusMessage(client, author, "%t %t", "Tag", "RoundBonusFullCustom", GameRules_GetProp("m_bInSecondHalfOfRound") + 1, RoundToFloor(fEffectiveTotalBonus), CalculateBonusPercent(fEffectiveTotalBonus, fMaxTotalBonus), RoundToFloor(fHealthBonus), CalculateBonusPercent(fHealthBonus, g_fMapHealthBonus), RoundToFloor(fDamageBonus), CalculateBonusPercent(fDamageBonus, g_fMapDamageBonus), RoundToFloor(fPillsBonus), CalculateBonusPercent(fPillsBonus, fMaxPillsBonus), sCustomAmount, sCustomPercent);
		}
		else
		{
			PrintBonusMessage(client, author, "%t %t", "Tag", "RoundBonusFull", GameRules_GetProp("m_bInSecondHalfOfRound") + 1, RoundToFloor(fBaseTotalBonus), CalculateBonusPercent(fBaseTotalBonus, fMaxTotalBonus), RoundToFloor(fHealthBonus), CalculateBonusPercent(fHealthBonus, g_fMapHealthBonus), RoundToFloor(fDamageBonus), CalculateBonusPercent(fDamageBonus, g_fMapDamageBonus), RoundToFloor(fPillsBonus), CalculateBonusPercent(fPillsBonus, fMaxPillsBonus));
		}
	}
	else if (StrEqual(sCmdType, "lite"))
	{
		if (fExternalTotalBonus != 0.0)
		{
			PrintBonusMessage(client, author, "%t %t", "Tag", "RoundBonusLiteCustom", GameRules_GetProp("m_bInSecondHalfOfRound") + 1, RoundToFloor(fEffectiveTotalBonus), RoundToFloor(fMaxTotalBonus), CalculateBonusPercent(fEffectiveTotalBonus, fMaxTotalBonus), sCustomPercent);
		}
		else
		{
			PrintBonusMessage(client, author, "%t %t", "Tag", "RoundBonusLite", GameRules_GetProp("m_bInSecondHalfOfRound") + 1, RoundToFloor(fBaseTotalBonus), RoundToFloor(fMaxTotalBonus), CalculateBonusPercent(fBaseTotalBonus, fMaxTotalBonus));
		}
	}
	else
	{
		if (GameRules_GetProp("m_bInSecondHalfOfRound"))
		{
			PrintBonusMessage(client, author, "%t %t", "Tag", "RoundBonusSimplePrevious", 1, RoundToFloor(g_fSurvivorBonus[0]), RoundToFloor(g_fMapBonus + fMaxPillsBonus), CalculateBonusPercent(g_fSurvivorBonus[0]));
		}

		if (fExternalTotalBonus != 0.0)
		{
			PrintBonusMessage(client, author, "%t %t", "Tag", "RoundBonusSimpleCustom", GameRules_GetProp("m_bInSecondHalfOfRound") + 1, RoundToFloor(fEffectiveTotalBonus), RoundToFloor(fMaxTotalBonus), CalculateBonusPercent(fEffectiveTotalBonus, fMaxTotalBonus), CalculateBonusPercent(fHealthBonus, g_fMapHealthBonus), CalculateBonusPercent(fDamageBonus, g_fMapDamageBonus), CalculateBonusPercent(fPillsBonus, fMaxPillsBonus), sCustomPercent);
		}
		else
		{
			PrintBonusMessage(client, author, "%t %t", "Tag", "RoundBonusSimple", GameRules_GetProp("m_bInSecondHalfOfRound") + 1, RoundToFloor(fBaseTotalBonus), RoundToFloor(fMaxTotalBonus), CalculateBonusPercent(fBaseTotalBonus, fMaxTotalBonus), CalculateBonusPercent(fHealthBonus, g_fMapHealthBonus), CalculateBonusPercent(fDamageBonus, g_fMapDamageBonus), CalculateBonusPercent(fPillsBonus, fMaxPillsBonus));
		}
	}

	return Plugin_Handled;
}

bool IsBonusRecipient(int recipient, int client, bool teamOnly)
{
	if (!IsClientInGame(recipient) || (IsFakeClient(recipient) && (client || !IsClientSourceTV(recipient))))
		return false;
	if (!client)
		return true;
	return teamOnly ? L4D_GetClientTeam(recipient) == L4D_GetClientTeam(client) : recipient == client;
}

void PrintBonusSummary(int client, int author, int team, float bonus, int maximum, const char[] custom)
{
	bool teamOnly = client > 0 && ShouldPrintBonusToTeam(client);
	float percent = CalculateBonusPercent(bonus);
	for (int target = 1; target <= MaxClients; target++)
	{
		if (!IsBonusRecipient(target, client, teamOnly))
			continue;

		char state[SURVIVOR_STATE_LENGTH];
		if (g_sStatePhrase[team][0])
			FormatEx(state, sizeof(state), "%T", g_sStatePhrase[team], target);
		else
			strcopy(state, sizeof(state), g_sSurvivorState[team]);

		CPrintToChatEx(target, author, "%t %t", "Tag", custom[0] ? "RoundBonusSummaryCustom" : "RoundBonusSummary",
			team + 1, RoundToFloor(bonus), maximum, percent, state, custom);
	}
}

void PrintBonusMessage(int client, int author, const char[] format, any ...)
{
	bool teamOnly = ShouldPrintBonusToTeam(client);
	for (int target = 1; target <= MaxClients; target++)
	{
		if (!IsBonusRecipient(target, client, teamOnly))
			continue;

		char message[512];
		SetGlobalTransTarget(target);
		VFormat(message, sizeof(message), format, 4);
		CPrintToChatEx(target, author, "%s", message);
	}
}

bool ShouldPrintBonusToTeam(int client)
{
	if (!g_cvBonusTeamPrint.BoolValue || !IsClientInGame(client) || IsFakeClient(client))
	{
		return false;
	}

	L4DTeam team = L4D_GetClientTeam(client);
	return team == L4DTeam_Survivor || team == L4DTeam_Infected;
}

void FormatSignedBonusValue(char[] buffer, int maxlen, float value, bool asPercent = false)
{
	float absValue = FloatAbs(value);

	if (asPercent)
	{
		FormatEx(buffer, maxlen, "%s%.1f%%", value >= 0.0 ? "+" : "-", absValue);
		return;
	}

	FormatEx(buffer, maxlen, "%s%d", value >= 0.0 ? "+" : "-", RoundToFloor(absValue));
}

Action CmdMapInfo(int client, int args)
{
	if (!SMPlus_IsScoremodSupported() || (client && !IsClientInGame(client)))
	{
		return Plugin_Handled;
	}

	int author = client ? GetBonusMessageAuthor() : 0;

	if (GetScoreMode() == SMPlusMode_Legacy)
	{
		float fTotalBonus = float(GetLegacyMaxBonus());

		CReplyToCommandEx(client, author, "%t %t", "Tag", "MapInfoTitle", g_iTeamSize, g_iTeamSize);
		CReplyToCommandEx(client, author, "%t %t", "Tag", "MapInfoDistance", g_iMapDistance);
		CReplyToCommandEx(client, author, "%t %t", "Tag", "MapInfoTotalBonus", RoundToFloor(fTotalBonus));
		CReplyToCommandEx(client, author, "%t %t", "Tag", "MapInfoTiebreaker", g_iPillWorth);
		return Plugin_Handled;
	}

	float fMaxPillsBonus = float(g_iPillWorth * g_iTeamSize);
	float fTotalBonus	 = g_fMapBonus + fMaxPillsBonus;

	CReplyToCommandEx(client, author, "%t %t", "Tag", "MapInfoTitle", g_iTeamSize, g_iTeamSize);
	CReplyToCommandEx(client, author, "%t %t", "Tag", "MapInfoDistance", g_iMapDistance);
	CReplyToCommandEx(client, author, "%t %t", "Tag", "MapInfoTotalBonus", RoundToFloor(fTotalBonus));
	CReplyToCommandEx(client, author, "%t %t", "Tag", "MapInfoHealthBonus", RoundToFloor(g_fMapHealthBonus), CalculateBonusPercent(g_fMapHealthBonus, fTotalBonus));
	CReplyToCommandEx(client, author, "%t %t", "Tag", "MapInfoDamageBonus", RoundToFloor(g_fMapDamageBonus), CalculateBonusPercent(g_fMapDamageBonus, fTotalBonus));
	CReplyToCommandEx(client, author, "%t %t", "Tag", "MapInfoPillsBonus", g_iPillWorth, RoundToFloor(fMaxPillsBonus), CalculateBonusPercent(fMaxPillsBonus, fTotalBonus));
	CReplyToCommandEx(client, author, "%t %t", "Tag", "MapInfoTiebreaker", g_iPillWorth);

	return Plugin_Handled;
}
