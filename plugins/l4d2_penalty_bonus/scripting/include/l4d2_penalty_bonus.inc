/*
Includes for Penalty bonus system (l4d2_penalty_bonus)
------------------------------------------------------
*/

#if defined  _l4d2_penalty_bonus_included_
#endinput
#endif
#define _l4d2_penalty_bonus_included_

#define L4D2_PENALTY_BONUS_LIBRARY "penaltybonus"

/**
 *  Called when a round is about to end. 
 *  The update value is passed by reference and increased by any plugin using this forward
 *  before the next. Do an update += <update value> and return the new update.
 *  PBonus will apply the last value of that update to the round's penalty bonus (without reporting).
 *
 *  @param update            (by reference) the value of the cumulative update PBonus needs to know
 *  @return int     the update value to add to the round's bonus
 */
forward int PBONUS_RequestFinalUpdate( int &update );


/**
 * Returns the current round bonus.
 */
native int PBONUS_GetRoundBonus();

/**
 * Resets the round bonus to zero without reporting the change.
 */
native void PBONUS_ResetRoundBonus();

/**
 * Sets the current round bonus.
 *
 * @param bonus           New bonus in points.
 */
native void PBONUS_SetRoundBonus(int bonus);

/**
 * Adjusts the current round bonus.
 *
 * @param bonus           Points to add.
 * @param bNoReport       True to suppress the change report.
 */
native void PBONUS_AddRoundBonus(int bonus, bool bNoReport=false);

/**
 * Returns the number of defibrillators used this round.
 */
native int PBONUS_GetDefibsUsed();

/**
 * Sets the current defibrillator penalty.
 *
 * @param penalty         Penalty in points.
 */
native void PBONUS_SetDefibPenalty(penalty);

public SharedPlugin __pl_l4d2_penalty_bonus =
{
    name = L4D2_PENALTY_BONUS_LIBRARY,
    file = "l4d2_penalty_bonus.smx",
#if defined REQUIRE_PLUGIN
    required = 1,
#else
    required = 0,
#endif
};

#if !defined REQUIRE_PLUGIN
public void __pl_l4d2_penalty_bonus_SetNTVOptional()
{
    MarkNativeAsOptional("PBONUS_GetRoundBonus");
    MarkNativeAsOptional("PBONUS_ResetRoundBonus");
    MarkNativeAsOptional("PBONUS_SetRoundBonus");
    MarkNativeAsOptional("PBONUS_AddRoundBonus");
    MarkNativeAsOptional("PBONUS_GetDefibsUsed");
    MarkNativeAsOptional("PBONUS_SetDefibPenalty");
}
#endif
