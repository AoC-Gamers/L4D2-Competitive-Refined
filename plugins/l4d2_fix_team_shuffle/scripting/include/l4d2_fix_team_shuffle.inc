#if defined _l4d2_fix_team_shuffle_included
	#endinput
#endif
#define _l4d2_fix_team_shuffle_included

#define L4D2_FIX_TEAM_SHUFFLE_LIBRARY "l4d2_fix_team_shuffle"

/**
 * Returns whether team organization is in progress.
 */
native bool L4D2FixTeamShuffle_IsOrganizationActive();

/**
 * Checks whether a player has a saved team.
 *
 * @param client          Client index to check.
 */
native bool L4D2FixTeamShuffle_HasSavedTeam(int client);

/**
 * Returns the expected team index, or zero if the client has no saved team.
 *
 * @param client          Client index to check.
 */
native int L4D2FixTeamShuffle_GetSavedTeam(int client);

/**
 * Checks whether team organization blocks a join request.
 *
 * @param client          Client index to check.
 * @param team            Requested team index.
 */
native bool L4D2FixTeamShuffle_IsClientBlocked(int client, int team);

/**
 * Returns the number of absent players from the saved roster.
 */
native int L4D2FixTeamShuffle_GetAbandonedPlayerCount();

/**
 * Replaces abandoned_players and returns the number of entries.
 * Each zero-based entry contains account_id, expected_team and name.
 *
 * @param kv              Destination KeyValues tree.
 */
native int L4D2FixTeamShuffle_FillAbandonedPlayers(KeyValues kv);

/**
 * Called when team organization begins.
 */
forward void L4D2FixTeamShuffle_OnOrganizationStart();

/**
 * Called when team organization ends, including cancellation.
 */
forward void L4D2FixTeamShuffle_OnOrganizationEnd();

/**
 * Called when team organization blocks a team change.
 *
 * @param client          Client index of the player.
 * @param team            Requested team index.
 * @param oldTeam         Previous team index.
 */
forward void L4D2FixTeamShuffle_OnBlockedJoin(int client, int team, int oldTeam);

/**
 * Called on normal completion before the saved roster is updated.
 *
 * @param abandonedCount  Number of absent players from the previous map.
 */
forward void L4D2FixTeamShuffle_OnSafeToMovePlayers(int abandonedCount);

public SharedPlugin __pl_l4d2_fix_team_shuffle =
{
	name = L4D2_FIX_TEAM_SHUFFLE_LIBRARY,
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
