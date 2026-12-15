#if defined _l4d2_fix_team_shuffle_included
	#endinput
#endif
#define _l4d2_fix_team_shuffle_included

native bool L4D2FixTeamShuffle_IsOrganizationActive();
native bool L4D2FixTeamShuffle_HasSavedTeam(int client);
// Returns the expected team index, or zero if the client has no saved team.
native int L4D2FixTeamShuffle_GetSavedTeam(int client);
native bool L4D2FixTeamShuffle_IsClientBlocked(int client, int team);
native int L4D2FixTeamShuffle_GetAbandonedPlayerCount();

// Replaces abandoned_players in the caller's KeyValues and returns the count.
// Each zero-based entry contains account_id, expected_team and name.
native int L4D2FixTeamShuffle_FillAbandonedPlayers(KeyValues kv);

forward void L4D2FixTeamShuffle_OnOrganizationStart();
forward void L4D2FixTeamShuffle_OnOrganizationEnd();
forward void L4D2FixTeamShuffle_OnBlockedJoin(int client, int team, int oldTeam);
forward void L4D2FixTeamShuffle_OnSafeToMovePlayers(int abandonedCount);

public SharedPlugin __pl_l4d2_fix_team_shuffle =
{
	name = "l4d2_fix_team_shuffle",
	file = "l4d2_fix_team_shuffle.smx",
#if defined REQUIRE_PLUGIN
	required = 1,
#else
	required = 0,
#endif
};

#if !defined REQUIRE_PLUGIN
public void __pl_l4d2_fix_team_shuffle_SetNTVOptional()
{
	MarkNativeAsOptional("L4D2FixTeamShuffle_IsOrganizationActive");
	MarkNativeAsOptional("L4D2FixTeamShuffle_HasSavedTeam");
	MarkNativeAsOptional("L4D2FixTeamShuffle_GetSavedTeam");
	MarkNativeAsOptional("L4D2FixTeamShuffle_IsClientBlocked");
	MarkNativeAsOptional("L4D2FixTeamShuffle_GetAbandonedPlayerCount");
	MarkNativeAsOptional("L4D2FixTeamShuffle_FillAbandonedPlayers");
}
#endif
