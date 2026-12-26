#if defined _match_vote_included
	#endinput
#endif
#define _match_vote_included

#define MATCH_VOTE_LIBRARY "match_vote"

enum MatchVoteType
{
	MatchVote_Load = 0,
	MatchVote_Change,
	MatchVote_Reset
}

enum MatchVoteAccessType
{
	MatchVoteAccess_Menu = 0,
	MatchVoteAccess_Execute
}

#if !defined MATCH_VOTE_PROVIDER
/**
 * Opens the match configuration menu.
 *
 * @param client          Client index of the recipient.
 * @param voteType        MatchVote_Load or MatchVote_Change.
 */
native bool MatchVote_ShowMenu(int client, MatchVoteType voteType = MatchVote_Load);

/**
 * Starts a match vote for the requesting player.
 *
 * @param client          Client index of the caller.
 * @param config          Configuration key in matchmodes.txt, ignored for reset votes.
 * @param voteType        Vote to start. Defaults to MatchVote_Load.
 */
native bool MatchVote_StartVote(int client, const char[] config, MatchVoteType voteType = MatchVote_Load);

/**
 * Starts a vote to reset the match.
 *
 * @param client          Client index of the caller.
 */
native bool MatchVote_StartResetVote(int client);

/**
 * Checks whether a configuration exists.
 *
 * @param config          Configuration key in matchmodes.txt.
 */
native bool MatchVote_ConfigExists(const char[] config);

/**
 * Looks up a configuration display name.
 *
 * @param config          Configuration key in matchmodes.txt.
 * @param displayName     Receives the display name on success.
 * @param maxlen          Output buffer size, including the null terminator.
 */
native bool MatchVote_GetConfigDisplayName(const char[] config, char[] displayName, int maxlen);

/**
 * Reads a numeric configuration setting.
 *
 * @param config          Configuration key in matchmodes.txt.
 * @param key             Setting name.
 * @param defaultValue    Fallback when the configuration or setting is missing.
 */
native int MatchVote_GetConfigNum(const char[] config, const char[] key, int defaultValue = 0);

/**
 * Reads a string setting. Returns false if the configuration is missing.
 *
 * @param config          Configuration key in matchmodes.txt.
 * @param key             Setting name.
 * @param value           Receives the setting or an empty string for a missing key on success.
 * @param maxlen          Output buffer size, including the null terminator.
 */
native bool MatchVote_GetConfigString(const char[] config, const char[] key, char[] value, int maxlen);

/**
 * Return Plugin_Handled or Plugin_Stop to deny access at the requested stage.
 *
 * @param client          Client index of the requesting player.
 * @param config          Configuration key in matchmodes.txt.
 * @param voteType        Vote type used for the access check.
 * @param accessType      Menu visibility or execution check.
 */
forward Action MatchVote_OnCanAccessConfig(int client, const char[] config, MatchVoteType voteType, MatchVoteAccessType accessType);

public SharedPlugin __pl_match_vote =
{
	name = MATCH_VOTE_LIBRARY,
	file = "match_vote.smx",
#if defined REQUIRE_PLUGIN
	required = 1,
#else
	required = 0,
#endif
};

#if !defined REQUIRE_PLUGIN
public void __pl_match_vote_SetNTVOptional()
{
	MarkNativeAsOptional("MatchVote_ShowMenu");
	MarkNativeAsOptional("MatchVote_StartVote");
	MarkNativeAsOptional("MatchVote_StartResetVote");
	MarkNativeAsOptional("MatchVote_ConfigExists");
	MarkNativeAsOptional("MatchVote_GetConfigDisplayName");
	MarkNativeAsOptional("MatchVote_GetConfigNum");
	MarkNativeAsOptional("MatchVote_GetConfigString");
}
#endif
#endif
