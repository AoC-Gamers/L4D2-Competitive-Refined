#if defined _match_vote_included
	#endinput
#endif
#define _match_vote_included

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

// Use the config key from matchmodes.txt. Reset votes have a separate entry point.
native bool MatchVote_ShowMenu(int client, MatchVoteType voteType = MatchVote_Load);
native bool MatchVote_StartVote(int client, const char[] config, MatchVoteType voteType = MatchVote_Load);
native bool MatchVote_StartResetVote(int client);
native bool MatchVote_ConfigExists(const char[] config);
native bool MatchVote_GetConfigDisplayName(const char[] config, char[] displayName, int maxlen);
native int MatchVote_GetConfigNum(const char[] config, const char[] key, int defaultValue = 0);
native bool MatchVote_GetConfigString(const char[] config, const char[] key, char[] value, int maxlen);

// Plugin_Handled or Plugin_Stop denies access at the requested stage.
forward Action MatchVote_OnCanAccessConfig(int client, const char[] config, MatchVoteType voteType, MatchVoteAccessType accessType);

public SharedPlugin __pl_match_vote =
{
	name = "match_vote",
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
