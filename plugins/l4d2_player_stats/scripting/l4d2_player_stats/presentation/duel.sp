#if defined _l4d2_player_stats_presentation_duel_included
	#endinput
#endif
#define _l4d2_player_stats_presentation_duel_included

enum
{
	DuelHide_Kills = 1,
	DuelHide_Common = 2,
	DuelHide_Accuracy = 4,
	DuelHide_Skeets = 8,
	DuelHide_Melee = 32,
	DuelHide_Damage = 64
}

Action Command_Skeets(int client, int args)
{
	if (!Stats_HasRoundSnapshot() || !Stats_IsTrackingEnabled())
	{
		Announce_ReplyCommandPhrase(client, "StatsUnavailable");
	}
	else if (!Duel_IsEnabled())
	{
		Announce_ReplyCommandPhrase(client, "DuelOnly");
	}
	else if (client == 0)
	{
		Announce_BroadcastDuel();
	}
	else if (IsValidClient(client))
	{
		Announce_PrintDuel(client);
	}
	return Plugin_Handled;
}

void Announce_BroadcastDuel()
{
	for (int client = 1; client <= MaxClients; client++)
	{
		if (IsClientInGame(client) && !IsFakeClient(client))
		{
			Announce_PrintDuel(client);
		}
	}
}

void Announce_PrintDuel(int client)
{
	int hide = g_cvSkeetBrevity.IntValue;
	if (!(hide & DuelHide_Kills))
	{
		int damage = Queries_GetTotalSurvivorSiDamage();
		if (g_cvSkeetCountTank.BoolValue)
		{
			damage += g_Round.totals.survivorTotalTankDamage;
		}
		if (g_cvSkeetCountWitch.BoolValue)
		{
			damage += g_Round.totals.survivorTotalWitchDamage;
		}

		int kills = Queries_GetTotalSurvivorSpecialKills();
		int common = g_Round.totals.survivorTotalCommonKills;
		if (hide & DuelHide_Damage)
		{
			if (hide & DuelHide_Common)
			{
				CPrintToChat(client, "%t %t %t", "Tag", "DuelTagKills", "DuelKills", kills);
			}
			else
			{
				CPrintToChat(client, "%t %t %t", "Tag", "DuelTagKills", "DuelKillsCommon", kills, common);
			}
		}
		else if (hide & DuelHide_Common)
		{
			CPrintToChat(client, "%t %t %t", "Tag", "DuelTagKills", "DuelDamageKills", damage, kills);
		}
		else
		{
			CPrintToChat(client, "%t %t %t", "Tag", "DuelTagKills", "DuelDamageKillsCommon", damage, kills, common);
		}
	}

	if (g_Runtime.hasPlayerSkills && !(hide & DuelHide_Skeets))
	{
		CPrintToChat(client, "%t %t %t", "Tag", "DuelTagSkeet", "DuelSkeets",
			g_Round.duel.skeets, g_Round.duel.hurtSkeets, g_Round.duel.deadstops);
	}

	if (hide & DuelHide_Accuracy || !Stats_IsAccuracyEnabled())
	{
		return;
	}

	bool showMelee = g_Round.duel.swings > 0 && !(hide & DuelHide_Melee);
	if (g_Round.duel.shots == 0 && !showMelee)
	{
		CPrintToChat(client, "%t %t %t", "Tag", "DuelTagAcc", "DuelNoShots");
		return;
	}

	char line[256];
	int written = FormatEx(line, sizeof(line), "%T %T %T", "Tag", client, "DuelTagAcc", client, "DuelShots", client,
		Duel_Percent(g_Round.duel.hits, g_Round.duel.shots));
	if (g_Round.duel.pellets > 0)
	{
		written += FormatEx(line[written], sizeof(line) - written, "%T", "DuelPellets", client,
			Duel_Percent(g_Round.duel.pelletHits, g_Round.duel.pellets));
	}
	if (showMelee)
	{
		FormatEx(line[written], sizeof(line) - written, "%T", "DuelMelee", client,
			Duel_Percent(g_Round.duel.meleeHits, g_Round.duel.swings));
	}
	CPrintToChat(client, "%s", line);
}

int Duel_Percent(int hits, int attempts)
{
	return attempts > 0 ? RoundToNearest(100.0 * hits / attempts) : 0;
}
