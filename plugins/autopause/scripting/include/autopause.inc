#if defined _autopause_included
    #endinput
#endif
#define _autopause_included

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

/** One manager per server. Requires Pause. Disable to restore standalone policy. */
native bool AutoPause_SetManagedMode(bool enabled);

/** Only the manager, during the matching Pre callback. A true return queues
 * the request. A veto or an existing external pause can still prevent it.
 * Wait for OnRecoveryStarted to confirm. Timeout is 1..86400 seconds. */
native bool AutoPause_RequestPause(const char[] steamId64, int seconds);

/** Manager only. End this recovery early, including outstanding waits. */
native bool AutoPause_RequestResume();

/** True through the resume countdown. Pending count excludes restored players. */
native bool AutoPause_IsRecovering();
native int AutoPause_GetPendingCount();
native bool AutoPause_IsPlayerPending(const char[] steamId64);
native AutoPauseDisconnect AutoPause_GetDisconnectReason(const char[] steamId64);
/** Seconds remaining, zero if absent or expired, -1 for standalone waits. */
native int AutoPause_GetRemainingTime(const char[] steamId64);

/** Plugin_Handled or higher vetoes the pause even if requested by a manager. */
forward Action AutoPause_OnPlayerDisconnected_Pre(const char[] steamId64, int team, AutoPauseDisconnect reason);
/** One event for each new pending player. */
forward void AutoPause_OnRecoveryStarted(const char[] steamId64, int team, int seconds);
forward void AutoPause_OnPlayerReconnected(const char[] steamId64, int client);
forward void AutoPause_OnPlayerRestored(const char[] steamId64, int client);
forward void AutoPause_OnRecoveryExpired(const char[] steamId64);
/** Once per shared pause. Does not imply that the game is live. */
forward void AutoPause_OnRecoveryFinished(AutoPauseFinish reason);

#if !defined AUTOPAUSE_PROVIDER
public SharedPlugin __pl_autopause =
{
    name = "autopause",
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
