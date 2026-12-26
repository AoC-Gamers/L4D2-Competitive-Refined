/*
** https://github.com/spoon-l4d2/Plugins
*/

#if defined _l4d2_boss_percents_included
 #endinput
#endif
#define _l4d2_boss_percents_included

#define L4D2_BOSS_PERCENTS_LIBRARY "l4d_boss_percent"

enum BossType
{
	Boss_Tank,
	Boss_Witch
}

enum BossState
{
	Boss_Unknown,
	Boss_Predicted,
	Boss_Alive,
	Boss_Dead
}

enum BossPredictionStatus
{
	Prediction_Unavailable, // Unsupported mode or prediction source unavailable.
	Prediction_Pending,     // Waiting for configuration, the initial sample or a flow refresh.
	Prediction_Partial,     // Some data is usable, but coverage is incomplete.
	Prediction_Ready        // A complete sample, possibly with no upcoming boss.
}

enum struct BossEncounter
{
	BossType type;
	BossState state;
	int activationPercent; // Coop activation estimate, -1 when unavailable.
	int spawnPercent;      // 0..100 or -1. Zero is a valid observed position.
	bool isStatic;         // Map encounter, independent of the Director's schedule.
	bool estimated;        // Predicted Coop location or live fallback for a missed spawn.
}

#if !defined L4D2_BOSS_PERCENTS_PROVIDER
/** Current progress as shown by !cur, or -1 if unavailable. */
native int L4D2_GetSurvivorProgress();

/**
 * Number of observed and predicted entries for this type. Invalid types return zero.
 *
 * @param type          Boss type to count.
 */
native int L4D2_GetBossCount(BossType type);

/**
 * Read a zero-based index in the current snapshot. Indices can change on refresh.
 * Returns false without changing encounter for an invalid type or index.
 *
 * @param type          Boss type to query.
 * @param index         Zero-based index in the current snapshot for this type.
 * @param encounter     Output buffer for the encounter.
 */
native bool L4D2_GetBossEncounter(BossType type, int index, BossEncounter encounter);

/**
 * Earliest predicted encounter by activation, falling back to spawn.
 * Leaves output unchanged on failure.
 *
 * @param type          Boss type to query.
 * @param encounter     Output buffer for the predicted encounter.
 */
native bool L4D2_GetNextBoss(BossType type, BossEncounter encounter);

/**
 * Availability of future predictions. Observations can still exist with incomplete data.
 *
 * @param type          Boss type to query.
 */
native BossPredictionStatus L4D2_GetBossPredictionStatus(BossType type);

/**
 * Prediction status or the set of predicted encounters changed. Re-read the current snapshot.
 *
 * @param type          Boss type whose predictions changed.
 */
forward void L4D2_OnBossPredictionChanged(BossType type);

/**
 * A snapshot row changed.
 *
 * @param type          Boss type whose snapshot changed.
 * @param index         Zero-based index of the changed row for this type.
 * @param state         New encounter state, or Boss_Unknown if the index disappeared.
 */
forward void L4D2_OnBossEncounterChanged(BossType type, int index, BossState state);

/**
 * @brief Fired whenever the stored tank or witch percentages change.
 *
 * @param tankPercent		Stored tank percentage, or -1 if unavailable.
 * @param witchPercent		Stored witch percentage, or -1 if unavailable.
 *
 * @noreturn
 */
forward void L4D2_OnBossPercentsUpdated(int tankPercent, int witchPercent);

/**
 * @brief Set the tank as "disabled" on the ready up, and when the !boss command is used.
 * @remarks YOU NEED TO SET THIS EVERY MAP.
 *
 * @param disable			Boolean to set
 *
 * @noreturn
 */
native void SetTankDisabled(bool disable);

/**
 * @brief Set the witch as "disabled" on the ready up, and when the !boss command is used.
 * @remarks YOU NEED TO SET THIS EVERY MAP.
 *
 * @param disable			Boolean to set
 *
 * @noreturn
 */
native void SetWitchDisabled(bool disable);

/**
 * @brief Update the boss percentages.
 * @remarks In Versus, both prediction statuses become Prediction_Pending until
 *          the new sample is available. Observations and static map encounters
 *          remain visible. Legacy getters keep the last sampled percentages.
 *
 * @noreturn
 */
native void UpdateBossPercents();

/**
 * @brief Get the stored tank percent.
 *
 * @return					Integer of the percentage, 0 if spawn disabled or spawn static, -1 if unsupported game.
 */
native int GetStoredTankPercent();

/**
 * @brief Get the stored witch percent.
 *
 * @return					Integer of the percentage, 0 if spawn disabled or spawn static, -1 if unsupported game.
 */
native int GetStoredWitchPercent();

/**
 * @brief Get the ready footer index of the boss percents.
 * @remarks Safe to use no matter readyup is available or not.
 *
 * @return					Index of the ready up footer, -1 if readyup is not available.
 */
native int GetReadyUpFooterIndex();

/**
 * @brief Refresh the boss percents on the ready up.
 * @remarks All hooks are removed on map change.
 *
 * @return					True on success, false if readyup is not available.
 */
native bool RefreshBossPercentReadyUp();

/**
 * @brief Check if the current map is Dark Carnival: Remix.
 * @remarks Dark Carnival: Remix uses built-in custom boss system, which is not the usual way that the game performs.
 *
 * @return					True if current map is Dark Carnival: Remix, false otherwise.
 */
native bool IsDarkCarniRemix();


public SharedPlugin __pl_l4d2_boss_percents =
{
	name = L4D2_BOSS_PERCENTS_LIBRARY,
	file = "l4d_boss_percent.smx",
#if defined REQUIRE_PLUGIN
	required = 1,
#else
	required = 0,
#endif
};

#if !defined REQUIRE_PLUGIN
public void __pl_l4d2_boss_percents_SetNTVOptional()
{
	MarkNativeAsOptional("L4D2_GetSurvivorProgress");
	MarkNativeAsOptional("L4D2_GetBossCount");
	MarkNativeAsOptional("L4D2_GetBossEncounter");
	MarkNativeAsOptional("L4D2_GetNextBoss");
	MarkNativeAsOptional("L4D2_GetBossPredictionStatus");
	MarkNativeAsOptional("SetTankDisabled");
	MarkNativeAsOptional("SetWitchDisabled");
	MarkNativeAsOptional("UpdateBossPercents");
	MarkNativeAsOptional("GetStoredTankPercent");
	MarkNativeAsOptional("GetStoredWitchPercent");
	MarkNativeAsOptional("GetReadyUpFooterIndex");
	MarkNativeAsOptional("RefreshBossPercentReadyUp");
	MarkNativeAsOptional("IsDarkCarniRemix");
}
#endif
#endif // !L4D2_BOSS_PERCENTS_PROVIDER
