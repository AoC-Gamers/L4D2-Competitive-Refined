#if defined _pause_ownership_included
    #endinput
#endif
#define _pause_ownership_included

Handle pauseOwner;
int ownedPauseId;
int lastPauseId;
char pauseReason[192];
char pauseDetails[192];
bool panelHasCountdown;
Handle ownershipLostForward;

void RegisterOwnership()
{
    CreateNative("Pause_Acquire", Native_Acquire);
    CreateNative("Pause_SetPanelText", Native_SetPanelText);
    CreateNative("Pause_ForceWithReason", Native_ForceWithReason);
    CreateNative("Pause_Release", Native_Release);
    CreateNative("Pause_IsOwner", Native_IsOwner);
    CreateNative("Pause_GetType", Native_GetType);
    ownershipLostForward = CreateGlobalForward("Pause_OnOwnershipLost", ET_Ignore, Param_Cell, Param_Cell);
}

bool OwnsPause(Handle plugin, int id)
{
    return id != 0 && id == ownedPauseId && plugin == pauseOwner;
}

int Native_IsOwner(Handle plugin, int numParams)
{
    return OwnsPause(plugin, GetNativeCell(1));
}

int Native_GetType(Handle plugin, int numParams)
{
    if (!isPaused)
        return PauseType_None;
    if (ownedPauseId)
        return PauseType_Plugin;
    return adminPause ? PauseType_Admin : PauseType_Player;
}

int Native_Acquire(Handle plugin, int numParams)
{
    char reason[sizeof(pauseReason)];
    GetNativeString(1, reason, sizeof(reason));
    return AcquirePause(plugin, reason);
}

int Native_SetPanelText(Handle plugin, int numParams)
{
    if (!OwnsPause(plugin, GetNativeCell(1)) || readyCountdownTimer != null)
        return false;
    GetNativeString(2, pauseDetails, sizeof(pauseDetails));
    panelHasCountdown = pauseDetails[0] != 0 && numParams >= 3 && GetNativeCell(3) != 0;
    return true;
}

int Native_ForceWithReason(Handle plugin, int numParams)
{
    char reason[sizeof(pauseReason)];
    GetNativeString(1, reason, sizeof(reason));
    if (isPaused || !CanStartPause(reason))
        return false;

    strcopy(pauseReason, sizeof(pauseReason), reason);
    adminPause = true;
    initiatorId = 0;
    Pause();
    return true;
}

bool CanStartPause(const char[] reason)
{
    if (!reason[0] || RoundEnd || delayedPauseTimer != null || deferredPauseTimer != null
        || (readyUpIsAvailable && IsInReady()))
        return false;

    for (int client = 1; client <= MaxClients; client++)
    {
        if (IsClientInGame(client) && !IsFakeClient(client))
            return true;
    }
    return false;
}

int AcquirePause(Handle plugin, const char[] reason)
{
    if (!CanStartPause(reason))
        return 0;

    // Another disconnect during the countdown can extend the same pause.
    if (isPaused)
    {
        if (!OwnsPause(plugin, ownedPauseId) || readyCountdownTimer == null)
            return 0;
        delete readyCountdownTimer;
        strcopy(pauseReason, sizeof(pauseReason), reason);
        return ownedPauseId;
    }

    int id = ++lastPauseId;
    if (id == 0)
        id = ++lastPauseId;
    ownedPauseId = id;
    pauseOwner = plugin;
    strcopy(pauseReason, sizeof(pauseReason), reason);
    adminPause = true;
    initiatorId = 0;
    Pause();
    // An OnPause listener may already have taken over.
    return OwnsPause(plugin, id) ? id : 0;
}

int Native_Release(Handle plugin, int numParams)
{
    return ReleasePause(plugin, GetNativeCell(1));
}

bool ReleasePause(Handle plugin, int id)
{
    if (!OwnsPause(plugin, id) || readyCountdownTimer != null)
        return false;
    InitiateLiveCountdown();
    return true;
}

void ClearPanelDetails()
{
    pauseDetails[0] = 0;
    panelHasCountdown = false;
}

void RevokeOwnership(PauseEndReason reason)
{
    int id = ownedPauseId;
    if (!id)
        return;

    ownedPauseId = 0;
    pauseOwner = null;
    pauseReason[0] = '\0';
    ClearPanelDetails();
    Call_StartForward(ownershipLostForward);
    Call_PushCell(id);
    Call_PushCell(reason);
    Call_Finish();
}

public void OnNotifyPluginUnloaded(Handle plugin)
{
    if (plugin == pauseOwner)
    {
        forcedResume = true;
        InitiateLiveCountdown();
        RevokeOwnership(PauseEnd_OwnerUnloaded);
    }
}
