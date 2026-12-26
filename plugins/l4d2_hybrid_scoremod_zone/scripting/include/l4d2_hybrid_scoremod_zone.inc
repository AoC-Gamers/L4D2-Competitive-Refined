#if defined _l4d2_hybrid_scoremod_zone_included
	#endinput
#endif
#define _l4d2_hybrid_scoremod_zone_included

/**
 * @return              Current permanent health bonus, rounded down.
 */
native int SMPlus_GetHealthBonus();

/**
 * @return              Maximum health bonus for the map, rounded down.
 */
native int SMPlus_GetMaxHealthBonus();

/**
 * @return              Current damage bonus, rounded down.
 */
native int SMPlus_GetDamageBonus();

/**
 * @return              Maximum damage bonus for the map, rounded down.
 */
native int SMPlus_GetMaxDamageBonus();

/**
 * @return              Current bonus for pills held by eligible survivors.
 */
native int SMPlus_GetPillsBonus();

/**
 * @return              Pill value multiplied by the configured team size.
 */
native int SMPlus_GetMaxPillsBonus();
