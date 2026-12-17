#if defined _autopause_recovery_included
    #endinput
#endif
#define _autopause_recovery_included

enum struct PendingPlayer
{
    char steamId[18];
    char name[MAX_NAME_LENGTH];
    int team;
    AutoPauseDisconnect reason;
    int deadline;
    bool connected;
    bool trigger;
}

PendingPlayer pending[MAXPLAYERS];
int pendingCount;
int recoveryId;
bool resuming;
bool hadExpiry;
AutoPauseFinish finishReason;
Handle expiryTimer;

#include "api.sp"
#include "panel.sp"

int PendingIndex(const char[] steamId)
{
    if (!pendingCount)
        return -1;
    for (int i; i < sizeof(pending); i++)
    {
        if (pending[i].steamId[0] && StrEqual(pending[i].steamId, steamId))
            return i;
    }
    return -1;
}

int RemainingSeconds(int i, int now)
{
    if (i == -1)
        return 0;
    if (!pending[i].deadline)
        return -1;
    int remaining = pending[i].deadline - now;
    return remaining > 0 ? remaining : 0;
}

void ClearPending()
{
    for (int i; i < sizeof(pending); i++)
        pending[i].steamId[0] = '\0';
    pendingCount = 0;
}

void FinishRecovery(AutoPauseFinish reason)
{
    if (!recoveryId)
        return;

    recoveryId = 0;
    resuming = false;
    hadExpiry = false;
    delete expiryTimer;
    ClearPending();
    Call_StartForward(finished);
    Call_PushCell(reason);
    Call_Finish();
}

public void Pause_OnOwnershipLost(int pauseId, PauseEndReason reason)
{
    ReconcileProvider();
    if (pauseId != recoveryId)
        return;

    switch (reason)
    {
        case PauseEnd_Released: FinishRecovery(finishReason);
        case PauseEnd_RoundReset: FinishRecovery(AutoPauseFinish_Reset);
        case PauseEnd_ProviderUnloaded: FinishRecovery(AutoPauseFinish_ProviderLost);
        default: FinishRecovery(AutoPauseFinish_Override);
    }
}

// A remove/add pair may occur before the next tick. Never send an old ID
// to the replacement provider, even if it happens to reuse the same ID.
void ReconcileProvider()
{
    if (runtime.providerLost)
    {
        runtime.providerLost = false;
        FinishRecovery(AutoPauseFinish_ProviderLost);
    }
}

void StopRecovery(AutoPauseFinish reason)
{
    ReconcileProvider();
    if (!recoveryId)
        return;
    if (runtime.hasOwnership && !resuming && Pause_IsOwner(recoveryId))
        Pause_Release(recoveryId);
    FinishRecovery(reason);
}

bool ResumeRecovery(AutoPauseFinish reason)
{
    ReconcileProvider();
    if (!recoveryId || resuming || !runtime.hasOwnership)
        return false;
    if (!Pause_Release(recoveryId))
    {
        FinishRecovery(AutoPauseFinish_Override);
        return false;
    }
    resuming = true;
    finishReason = reason;
    ClearPending();
    return true;
}

void CheckRemaining()
{
    if (pendingCount == 0)
        ResumeRecovery(hadExpiry ? AutoPauseFinish_Expired : AutoPauseFinish_Restored);
    else
        UpdateRecoveryPanel();
}

void ExpirePlayer(int i)
{
    char steamId[18];
    strcopy(steamId, sizeof(steamId), pending[i].steamId);
    pending[i].steamId[0] = '\0';
    pendingCount--;
    hadExpiry = true;
    Call_StartForward(expired);
    Call_PushString(steamId);
    Call_Finish();
    CheckRemaining();
}

Action ExpiryTick(Handle timer)
{
    ReconcileProvider();
    if (timer == null || timer != expiryTimer)
        return Plugin_Stop;
    if (resuming)
        return Plugin_Continue;

    int now = GetTime();
    for (int i; i < sizeof(pending); i++)
    {
        if (pending[i].steamId[0] && RemainingSeconds(i, now) == 0)
        {
            ExpirePlayer(i);
            if (timer != expiryTimer)
                return Plugin_Stop;
        }
    }
    UpdateRecoveryPanel();
    return Plugin_Continue;
}

void TrackReturn(const char[] steamId, int client)
{
    ReconcileProvider();
    int i = PendingIndex(steamId);
    if (i == -1)
        return;
    if (RemainingSeconds(i, GetTime()) == 0)
    {
        ExpirePlayer(i);
        return;
    }

    if (!pending[i].connected)
    {
        pending[i].connected = true;
        UpdateRecoveryPanel();
        NotifyPlayer(reconnected, steamId, client);
    }
    // A listener can end recovery or trigger a nested team change.
    if (i != PendingIndex(steamId) || !pending[i].connected || !IsClientInGame(client)
        || pending[i].team != GetClientTeam(client))
        return;

    pending[i].steamId[0] = '\0';
    pendingCount--;
    NotifyPlayer(restored, steamId, client);
    if (manager == null && recoveryId && !resuming)
    {
        if (pendingCount)
            CPrintToChatAll("%t", "Waiting", pendingCount, pendingCount > 1 ? "players" : "player");
        else
            CPrintToChatAll("%t", "Unpausing");
    }
    CheckRemaining();
}

bool BeginRecovery(const char[] steamId, int team, AutoPauseDisconnect reason, int seconds, const char[] playerName)
{
    if (!runtime.hasOwnership || pendingCount == sizeof(pending))
        return false;

    bool startsPause = !recoveryId || resuming;
    if (startsPause)
    {
        Handle policy = manager;
        char header[192];
        FormatPauseHeader(header, sizeof(header), playerName, team);
        int id = Pause_Acquire(header);
        if (!id)
            return false;
        if (policy != manager)
        {
            Pause_Release(id);
            return false;
        }
        recoveryId = id;
        resuming = false;
    }
    else if (!Pause_IsOwner(recoveryId))
        return false;

    int i;
    while (pending[i].steamId[0])
        i++;
    strcopy(pending[i].steamId, sizeof(pending[].steamId), steamId);
    strcopy(pending[i].name, sizeof(pending[].name), playerName);
    pending[i].team = team;
    pending[i].trigger = startsPause;
    pending[i].reason = reason;
    pending[i].connected = false;
    pending[i].deadline = seconds > 0 ? GetTime() + seconds : 0;
    pendingCount++;
    if (expiryTimer == null)
        expiryTimer = CreateTimer(1.0, ExpiryTick, _, TIMER_REPEAT | TIMER_FLAG_NO_MAPCHANGE);

    UpdateRecoveryPanel();
    Call_StartForward(started);
    Call_PushString(steamId);
    Call_PushCell(team);
    Call_PushCell(seconds);
    Call_Finish();
    return true;
}

bool HandleDisconnect(const char[] steamId, int team, AutoPauseDisconnect reason, int client, const char[] playerName)
{
    ReconcileProvider();
    if (candidate[0])
        return false;
    int i = PendingIndex(steamId);
    if (i != -1)
    {
        pending[i].connected = false;
        return false;
    }

    Handle policy = manager;
    strcopy(candidate, sizeof(candidate), steamId);
    requestedSeconds = 0;
    Action decision;
    Call_StartForward(disconnectedPre);
    Call_PushString(steamId);
    Call_PushCell(team);
    Call_PushCell(reason);
    Call_Finish(decision);
    candidate[0] = '\0';
    if (decision >= Plugin_Handled || policy != manager)
        return false;

    if (policy != null)
        return requestedSeconds > 0 && BeginRecovery(steamId, team, reason, requestedSeconds, playerName);

    if (reason == AutoPauseDisconnect_Other)
        return false;

    // Player pauses keep their original limits and team-ready rules.
    if (convarForce.BoolValue && convarForceUnpause.BoolValue)
        return BeginRecovery(steamId, team, reason, 0, playerName);
    if (!runtime.hasPause || IsInPause())
        return false;
    if (convarForce.BoolValue)
    {
        if (runtime.hasPanel)
        {
            char header[192];
            FormatPauseHeader(header, sizeof(header), playerName, team);
            return Pause_ForceWithReason(header);
        }
        ServerCommand("sm_forcepause");
    }
    else if (IsClientInGame(client))
        FakeClientCommand(client, "sm_pause");
    else
        return false;
    return true;
}
