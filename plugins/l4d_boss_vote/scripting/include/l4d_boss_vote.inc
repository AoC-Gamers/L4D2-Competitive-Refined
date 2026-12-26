#if !defined L4D_BOSS_VOTE_LIBRARY
	#define L4D_BOSS_VOTE_LIBRARY "l4d_boss_vote"
#endif

#if defined _l4d_boss_vote_included || defined L4D_BOSS_VOTE_LIBRARY_ONLY
	#endinput
#endif
#define _l4d_boss_vote_included

/**
 * @brief Called when the boss percents are updated.
 * @remarks Triggered via boss votes, force tanks, force witches.
 *
 * @param iTankFlow     Tank percentage, -1 to keep the current value or 0 to disable.
 * @param iWitchFlow    Witch percentage, -1 to keep the current value or 0 to disable.
 */
forward void OnUpdateBosses(int iTankFlow, int iWitchFlow);

public SharedPlugin __pl_l4d_boss_vote =
{
	name = L4D_BOSS_VOTE_LIBRARY,
	file = "l4d_boss_vote.smx",
#if defined REQUIRE_PLUGIN
	required = 1,
#else
	required = 0,
#endif
};
