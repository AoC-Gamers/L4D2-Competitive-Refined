#if defined _autopause_included
    #endinput
#endif
#define _autopause_included

#define AUTOPAUSE_LIBRARY "autopause"

enum AutoPauseDisconnect
{
    AutoPauseDisconnect_None,
    AutoPauseDisconnect_Timeout,
    AutoPauseDisconnect_SteamLogon,
    AutoPauseDisconnect_Other
};

enum AutoPauseFinish
{
    AutoPauseFinish_Restored,
    AutoPauseFinish_Expired,
    AutoPauseFinish_Manual,
    AutoPauseFinish_Override,
    AutoPauseFinish_Reset,
    AutoPauseFinish_Disabled,
    AutoPauseFinish_ProviderLost
};

/**
 * One manager per server. Requires Pause. Disable to restore standalone policy.
 *
 * @param enabled         True to register the caller as manager, false to restore standalone policy.
 */
native bool AutoPause_SetManagedMode(bool enabled);

/**
 * Only the manager, during the matching Pre callback. A true return queues
 * the request. A veto or an existing external pause can still prevent it.
 * Wait for OnRecoveryStarted to confirm. Timeout is 1..86400 seconds.
 *
 * @param steamId64       SteamID64 from the current disconnect callback.
 * @param seconds         Recovery timeout in seconds, from 1 to 86400.
 */
native bool AutoPause_RequestPause(const char[] steamId64, int seconds);

/** Manager only. End this recovery early, including outstanding waits. */
native bool AutoPause_RequestResume();

/**
 * Returns true through the resume countdown.
 */
native bool AutoPause_IsRecovering();

/**
 * Returns the number of players still waiting to rejoin their teams.
 */
native int AutoPause_GetPendingCount();

/**
 * Checks whether a player is still awaiting restoration.
 *
 * @param steamId64       SteamID64 of the affected player.
 */
native bool AutoPause_IsPlayerPending(const char[] steamId64);

/**
 * Returns the disconnect reason for a pending player.
 *
 * @param steamId64       SteamID64 of the affected player.
 */
native AutoPauseDisconnect AutoPause_GetDisconnectReason(const char[] steamId64);

/**
 * Seconds remaining, zero if absent or expired, -1 for standalone waits.
 *
 * @param steamId64       SteamID64 of the affected player.
 */
native int AutoPause_GetRemainingTime(const char[] steamId64);

/**
 * Plugin_Handled or higher vetoes the pause even if requested by a manager.
 *
 * @param steamId64       SteamID64 of the affected player.
 * @param team            Team index at disconnect.
 * @param reason          Detected cause of the disconnect.
 */
forward Action AutoPause_OnPlayerDisconnected_Pre(const char[] steamId64, int team, AutoPauseDisconnect reason);

/**
 * One event for each new pending player.
 *
 * @param steamId64       SteamID64 of the affected player.
 * @param team            Team index at disconnect.
 * @param seconds         Timeout in seconds, or zero for an unlimited standalone wait.
 */
forward void AutoPause_OnRecoveryStarted(const char[] steamId64, int team, int seconds);

/**
 * Called when the returning player is authenticated and in game.
 *
 * @param steamId64       SteamID64 of the affected player.
 * @param client          New client index of the returning player.
 */
forward void AutoPause_OnPlayerReconnected(const char[] steamId64, int client);

/**
 * Called when the player rejoins the original team.
 *
 * @param steamId64       SteamID64 of the affected player.
 * @param client          Client index of the restored player.
 */
forward void AutoPause_OnPlayerRestored(const char[] steamId64, int client);

/**
 * Called when the recovery deadline expires for a player.
 *
 * @param steamId64       SteamID64 of the affected player.
 */
forward void AutoPause_OnRecoveryExpired(const char[] steamId64);

/**
 * Once per shared pause. Does not imply that the game is live.
 *
 * @param reason          Reason the shared recovery ended.
 */
forward void AutoPause_OnRecoveryFinished(AutoPauseFinish reason);

#if !defined AUTOPAUSE_PROVIDER
public SharedPlugin __pl_autopause =
{
    name = AUTOPAUSE_LIBRARY,
    file = "autopause.smx",
#if defined REQUIRE_PLUGIN
    required = 1,
#else
    required = 0,
#endif
};

#if !defined REQUIRE_PLUGIN
public void __pl_autopause_SetNTVOptional()
{
    MarkNativeAsOptional("AutoPause_SetManagedMode");
    MarkNativeAsOptional("AutoPause_RequestPause");
    MarkNativeAsOptional("AutoPause_RequestResume");
    MarkNativeAsOptional("AutoPause_IsRecovering");
    MarkNativeAsOptional("AutoPause_GetPendingCount");
    MarkNativeAsOptional("AutoPause_IsPlayerPending");
    MarkNativeAsOptional("AutoPause_GetDisconnectReason");
    MarkNativeAsOptional("AutoPause_GetRemainingTime");
}
#endif
#endif
