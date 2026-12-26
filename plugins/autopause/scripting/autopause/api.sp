#if defined _autopause_api_included
    #endinput
#endif
#define _autopause_api_included

Handle manager;
Handle disconnectedPre, started, reconnected, restored, expired, finished;
char candidate[18];
int requestedSeconds;

public APLRes AskPluginLoad2(Handle myself, bool late, char[] error, int err_max)
{
    runtime.lateLoad = late;
    RegPluginLibrary(AUTOPAUSE_LIBRARY);
    CreateNative("AutoPause_SetManagedMode", Native_SetManagedMode);
    CreateNative("AutoPause_RequestPause", Native_RequestPause);
    CreateNative("AutoPause_RequestResume", Native_RequestResume);
    CreateNative("AutoPause_IsRecovering", Native_IsRecovering);
    CreateNative("AutoPause_GetPendingCount", Native_GetPendingCount);
    CreateNative("AutoPause_IsPlayerPending", Native_IsPlayerPending);
    CreateNative("AutoPause_GetDisconnectReason", Native_GetDisconnectReason);
    CreateNative("AutoPause_GetRemainingTime", Native_GetRemainingTime);

    disconnectedPre = CreateGlobalForward("AutoPause_OnPlayerDisconnected_Pre", ET_Hook, Param_String, Param_Cell, Param_Cell);
    started = CreateGlobalForward("AutoPause_OnRecoveryStarted", ET_Ignore, Param_String, Param_Cell, Param_Cell);
    reconnected = CreateGlobalForward("AutoPause_OnPlayerReconnected", ET_Ignore, Param_String, Param_Cell);
    restored = CreateGlobalForward("AutoPause_OnPlayerRestored", ET_Ignore, Param_String, Param_Cell);
    expired = CreateGlobalForward("AutoPause_OnRecoveryExpired", ET_Ignore, Param_String);
    finished = CreateGlobalForward("AutoPause_OnRecoveryFinished", ET_Ignore, Param_Cell);
    return APLRes_Success;
}

bool SetManager(Handle plugin, bool enabled)
{
    ReconcileProvider();
    if (enabled)
    {
        if (manager == plugin)
            return true;
        if (manager != null || recoveryId || !runtime.hasOwnership || candidate[0])
            return false;
        manager = plugin;
    }
    else
    {
        if (manager != plugin)
            return false;
        manager = null;
        requestedSeconds = 0;
        StopRecovery(AutoPauseFinish_Disabled);
    }
    return true;
}

public void OnNotifyPluginUnloaded(Handle plugin)
{
    if (manager == plugin)
        SetManager(plugin, false);
}

int Native_SetManagedMode(Handle plugin, int numParams)
{
    return SetManager(plugin, GetNativeCell(1) != 0);
}

bool RequestPause(Handle plugin, const char[] steamId, int seconds)
{
    if (plugin != manager || !candidate[0] || !StrEqual(candidate, steamId)
        || seconds < 1 || seconds > 86400 || requestedSeconds)
        return false;
    requestedSeconds = seconds;
    return true;
}

int Native_RequestPause(Handle plugin, int numParams)
{
    char steamId[32];
    GetNativeString(1, steamId, sizeof(steamId));
    return RequestPause(plugin, steamId, GetNativeCell(2));
}

int Native_RequestResume(Handle plugin, int numParams)
{
    return plugin == manager && ResumeRecovery(AutoPauseFinish_Manual);
}

int Native_IsRecovering(Handle plugin, int numParams)
{
    return recoveryId != 0;
}

int Native_GetPendingCount(Handle plugin, int numParams)
{
    return pendingCount;
}

int NativePendingIndex()
{
    char steamId[32];
    GetNativeString(1, steamId, sizeof(steamId));
    return PendingIndex(steamId);
}

int Native_IsPlayerPending(Handle plugin, int numParams)
{
    return NativePendingIndex() != -1;
}

int Native_GetDisconnectReason(Handle plugin, int numParams)
{
    int i = NativePendingIndex();
    return i == -1 ? AutoPauseDisconnect_None : pending[i].reason;
}

int Native_GetRemainingTime(Handle plugin, int numParams)
{
    return RemainingSeconds(NativePendingIndex(), GetTime());
}

void NotifyPlayer(Handle event, const char[] steamId, int client)
{
    Call_StartForward(event);
    Call_PushString(steamId);
    Call_PushCell(client);
    Call_Finish();
}
