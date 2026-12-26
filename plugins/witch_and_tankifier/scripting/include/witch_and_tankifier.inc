#if defined _witch_and_tankifier_included
 #endinput
#endif
#define _witch_and_tankifier_included

#define WITCH_AND_TANKIFIER_LIBRARY "witch_and_tankifier"

/**
 * Fired once after a standalone Versus force or reset command has written
 * both boss flows. A cleared spawn flag means the boss is disabled.
 */
forward void L4D2_OnBossFlowsForced();

/**
 * Fired after a Versus round adjustment interrupted by a plugin pause
 * writes both flows. Force commands have their own notification.
 */
forward void L4D2_OnBossFlowsResumed();

/**
 * Fired once after a passive Versus rebuild clears a static boss's Director
 * flow or spawn flag in either half. Only the indicated bosses were cleared.
 *
 * @param tank          True if the static Tank's Director flow or spawn flag was cleared.
 * @param witch         True if the static Witch's Director flow or spawn flag was cleared.
 */
forward void L4D2_OnStaticBossFlowsCleared(bool tank, bool witch);

/**
 * @brief Check if the current map contains a static witch spawn.
 * @remarks Map string will be converted to lowercase internally.
 *
 * @param	map				Specific map to query, or current map if empty.
 *
 * @return					True on contains a static spawn, false otherwise.
 */
native bool IsStaticWitchMap(const char[] map = "");

/**
 * @brief Check if the current map contains a static tank spawn.
 * @remarks Map string will be converted to lowercase internally.
 *
 * @param	map				Specific map to query, or current map if empty.
 *
 * @return					True on contains a static spawn, false otherwise.
 */
native bool IsStaticTankMap(const char[] map = "");

/**
 * @brief Validate the flow percentage of tank on current map.
 * @remarks Passing 0 is allowed and considered disabling.
 *
 * @param	percent			Flow percentage to check.
 *
 * @return					True on valid, false otherwise.
 */
native bool IsTankPercentValid(int percent);

/**
 * @brief Validate the flow percentage of witch on current map.
 * @remarks Passing 0 is allowed and considered disabling.
 *
 * @param	percent			Flow percentage to check.
 * @param	ignoreBlock		Ignore percent block due to tank percent.
 *
 * @return					True on valid, false otherwise.
 */
native bool IsWitchPercentValid(int percent, bool ignoreBlock = false);

/**
 * @brief Check if the flow percentage of witch is blocked due to current tank percent.
 * @remarks The blocked range covers as much as the value of convar "sm_witch_avoid_tank_spawn",
 *			taking current tank percent as middle point.
 *
 * @param	percent			Flow percentage to check.
 *
 * @return					True on blocked, false otherwise.
 */
native bool IsWitchPercentBlockedForTank(int percent);

/**
 * @brief Set the flow percentage of tank on current map.
 * @remarks Passing 0 is allowed and will disable flow tank.
 *
 * @param	percent			Flow percentage to check.
 *
 * @return					True on success, false otherwise.
 */
native bool SetTankPercent(int percent);

/**
 * @brief Set the flow percentage of witch on current map.
 * @remarks Passing 0 is allowed and will disable flow witch.
 *
 * @param	percent			Flow percentage to check.
 *
 * @return					True on success, false otherwise.
 */
native bool SetWitchPercent(int percent);

/**
 * Read the pending Coop Tank random check without consuming a draw.
 * Returns false outside a verified, eligible roster or during selection.
 * Scripts, forced encounters and placement remain Director decisions.
 *
 * @param slot          Output for the zero-based Tank slot on success.
 * @param accepted      Output for whether the Tank roll passed on success.
 */
native bool GetCoopTankDecision(int &slot, bool &accepted);

/**
 * Preview a reserved Coop roster without advancing the queue or drawing again.
 * Returns false for invalid arguments or an unavailable or unstable plan.
 *
 * @param ahead         Shuffle to preview, from 1 (next shuffle) to 32.
 * @param lastThreat    Class that consumed the preceding final slot (7, 8 or 9),
 *                      or 9 if that slot was skipped.
 * @param roster        Output for Witch (7), Tank (8) and gap (9) in roster order
 *                      on success.
 * @param accepted      Output for whether the Tank roll passed on success,
 *                      regardless of current Tank eligibility.
 */
native bool GetCoopThreatRoster(int ahead, int lastThreat, int roster[3], bool &accepted);

public SharedPlugin __pl_witch_and_tankifier =
{
	name = WITCH_AND_TANKIFIER_LIBRARY,
	file = "witch_and_tankifier.smx",
#if defined REQUIRE_PLUGIN
	required = 1,
#else
	required = 0,
#endif
};

#if !defined REQUIRE_PLUGIN
public void __pl_witch_and_tankifier_SetNTVOptional()
{
	MarkNativeAsOptional("IsStaticWitchMap");
	MarkNativeAsOptional("IsStaticTankMap");
	MarkNativeAsOptional("IsTankPercentValid");
	MarkNativeAsOptional("IsWitchPercentValid");
	MarkNativeAsOptional("GetCoopTankDecision");
	MarkNativeAsOptional("GetCoopThreatRoster");
	MarkNativeAsOptional("SetTankPercent");
	MarkNativeAsOptional("SetWitchPercent");
}
#endif
