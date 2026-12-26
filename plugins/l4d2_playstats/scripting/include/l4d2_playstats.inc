#if defined _playstats_included_
	#endinput
#endif
#define _playstats_included_

/**
 * Broadcasts the current round statistics.
 */
native void PLAYSTATS_BroadcastRoundStats();

/**
 * Broadcasts the current game statistics.
 */
native void PLAYSTATS_BroadcastGameStats();
