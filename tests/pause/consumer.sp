#pragma newdecls required
#pragma semicolon 1
#include <sourcemod>
#if defined OPTIONAL_PROVIDER
    #undef REQUIRE_PLUGIN
#endif
#include <pause>
#include <autopause>

public void OnPause() {}
public void OnUnpause() {}
public void Pause_OnOwnershipLost(int id, PauseEndReason reason) {}
public void AutoPause_OnRecoveryStarted(const char[] steamId, int team, int seconds) {}
public void AutoPause_OnPlayerReconnected(const char[] steamId, int client) {}
public void AutoPause_OnPlayerRestored(const char[] steamId, int client) {}
public void AutoPause_OnRecoveryExpired(const char[] steamId) {}
public void AutoPause_OnRecoveryFinished(AutoPauseFinish reason) {}

public Action AutoPause_OnPlayerDisconnected_Pre(const char[] steamId, int team, AutoPauseDisconnect reason)
{
    if (reason == AutoPauseDisconnect_Timeout)
        AutoPause_RequestPause(steamId, 60);
    return Plugin_Continue;
}

// Compile the complete public surface without installing a consumer on a server.
public bool Probe(const char[] steamId)
{
    if (AutoPause_SetManagedMode(true) && AutoPause_IsRecovering() && AutoPause_GetPendingCount()
        && AutoPause_IsPlayerPending(steamId) && AutoPause_GetDisconnectReason(steamId) == AutoPauseDisconnect_Timeout
        && AutoPause_GetRemainingTime(steamId) > 0)
        return AutoPause_RequestResume();
    if (IsInPause() || Pause_GetType() != PauseType_None)
        return false;
    int id = Pause_Acquire("Test");
    if (!id) return Pause_ForceWithReason("Test");
    return Pause_IsOwner(id) && Pause_SetPanelText(id, "Waiting") && Pause_Release(id);
}
