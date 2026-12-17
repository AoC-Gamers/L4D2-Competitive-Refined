#pragma semicolon 1
#pragma newdecls required
#include <sourcemod>
#include <colors>
#undef REQUIRE_PLUGIN
#include <pause>

#define Pause_Acquire TestAcquire
#define Pause_IsOwner TestOwner
#define Pause_Release TestRelease
#define Call_StartForward Begin
#define Call_PushString PushText
#define Call_PushCell PushValue
#define Call_Finish Finish
#define CPrintToChatAll IgnoreChat
#define GetTime Clock
#define GetClientTeam TestTeam
#define Pause_SetPanelText SetDetails
#define GetNativeString NativeString
#include "autopause.sp"

#define FIRST "76561198000000001"
#define SECOND "76561198000000002"

Handle consumer = view_as<Handle>(10);
Handle other = view_as<Handle>(11);
Handle current;
int calls[7];
int now = 100;
int waitSeconds = 5;
int releases, acquisitions, lastFinish;
bool external, veto, cancelOnReturn;
char argument[32];

void IgnoreChat(const char[] message, any ...)
{
    #pragma unused message
}

int Clock() { return now; }
int TestAcquire(const char[] reason)
{
    if (external || !reason[0])
        return 0;
    acquisitions++;
    return 88;
}
bool TestOwner(int id) { return !external && id == 88; }
bool TestRelease(int id)
{
    if (!TestOwner(id))
        return false;
    releases++;
    return true;
}
void NativeString(int param, char[] buffer, int length)
{
    if (param == 1)
        strcopy(buffer, length, argument);
}

void Begin(Handle fwd)
{
    current = fwd;
    calls[view_as<int>(current)]++;
}
void PushText(const char[] value) { strcopy(argument, sizeof(argument), value); }
void PushValue(any value)
{
    if (current == finished)
        lastFinish = value;
}
bool badRequest;
void Finish(Action &result = Plugin_Continue)
{
    if (current == disconnectedPre && manager != null)
    {
        if (RequestPause(other, argument, 5) || RequestPause(consumer, "wrong", 5)
            || RequestPause(consumer, argument, 86401) || RequestPause(consumer, argument, 0))
            badRequest = true;
        if (waitSeconds && (!RequestPause(consumer, argument, waitSeconds)
            || RequestPause(consumer, argument, waitSeconds)))
            badRequest = true;
        result = veto ? Plugin_Handled : Plugin_Continue;
    }
    if (current == reconnected && cancelOnReturn)
        Native_RequestResume(consumer, 0);
}

int effectiveTeam;
char detail[192];
bool detailTimed;

int TestTeam(int client)
{
    return client > 0 ? effectiveTeam : 0;
}

bool SetDetails(int id, const char[] text, bool timed)
{
    detailTimed = timed;
    strcopy(detail, sizeof(detail), text);
    return id == recoveryId;
}

void ReturnOnTeam(const char[] id, int client, int team)
{
    effectiveTeam = team;
    TrackReturn(id, client);
}

bool Drop(const char[] id, int team = 2)
{
    return HandleDisconnect(id, team, AutoPauseDisconnect_Timeout, 1, team == 2 ? "First" : "Second");
}

public int RunTests()
{
    disconnectedPre = view_as<Handle>(1);
    started = view_as<Handle>(2);
    reconnected = view_as<Handle>(3);
    restored = view_as<Handle>(4);
    expired = view_as<Handle>(5);
    finished = view_as<Handle>(6);

    if (SetManager(consumer, true)) return 1;
    runtime.hasOwnership = true;
    runtime.hasPanel = true;
    if (!SetManager(consumer, true) || SetManager(other, true) || SetManager(other, false)) return 2;
    if (RequestPause(consumer, FIRST, 10)) return 3;
    waitSeconds = 0;
    if (Drop(FIRST)) return 4;
    waitSeconds = 5;
    veto = true;
    if (Drop(FIRST) || acquisitions) return 5;
    veto = false;
    external = true;
    if (Drop(FIRST) || releases || pendingCount) return 6;
    external = false;
    if (!Drop(FIRST) || badRequest || !Native_IsRecovering(other, 0)) return 7;
    if (Drop(FIRST) || !Native_IsPlayerPending(other, 0) || Native_GetRemainingTime(other, 0) != 5) return 8;
    if (view_as<AutoPauseDisconnect>(Native_GetDisconnectReason(other, 0)) != AutoPauseDisconnect_Timeout) return 9;
    if (!detailTimed || !StrEqual(detail, "PanelWaitingPlayer: 00:05")) return 51;
    waitSeconds = 10;
    if (!Drop(SECOND, 3) || acquisitions != 1 || Native_GetPendingCount(other, 0) != 2) return 10;
    if (Native_RequestResume(other, 0)) return 11;
    if (NextPending() != PendingIndex(FIRST) || !StrEqual(pending[NextPending()].name, "First")) return 46;
    if (!StrEqual(detail, "PanelWaitingPlayer: First · 00:05")) return 47;
    ReturnOnTeam(SECOND, 4, 1);
    ReturnOnTeam(SECOND, 4, 2);
    if (calls[3] != 1 || calls[4] || pendingCount != 2) return 12;
    ReturnOnTeam(SECOND, 4, 3);
    ReturnOnTeam(SECOND, 4, 3);
    if (calls[3] != 1 || calls[4] != 1 || releases || pendingCount != 1) return 13;
    if (!StrEqual(detail, "PanelWaitingPlayer: 00:05")) return 53;
    now = 105;
    Handle stale = expiryTimer;
    if (ExpiryTick(stale) != Plugin_Continue || calls[5] != 1 || releases != 1) return 14;
    if (pendingCount || !resuming || Native_RequestResume(consumer, 0)) return 15;
    Pause_OnOwnershipLost(77, PauseEnd_AdminOverride);
    if (!recoveryId) return 16;
    Pause_OnOwnershipLost(88, PauseEnd_Released);
    if (calls[6] != 1 || lastFinish != view_as<int>(AutoPauseFinish_Expired)) return 17;

    if (!Drop(FIRST)) return 18;
    // The event announces team 2 first, but the engine still reports 0.
    ReturnOnTeam(FIRST, 5, 0);
    if (calls[4] != 1 || releases != 1 || pendingCount != 1 || !StrEqual(detail, "PanelWaitingTeam: 00:10")) return 48;
    ReturnOnTeam(FIRST, 5, 2);
    if (calls[4] != 2 || pendingCount) return 49;
    if (releases != 2 || !Drop(SECOND) || resuming || acquisitions != 3) return 19;
    if (ExpiryTick(stale) != Plugin_Stop || pendingCount != 1) return 20;
    external = true;
    Pause_OnOwnershipLost(88, PauseEnd_AdminOverride);
    ReturnOnTeam(SECOND, 1, 2);
    if (releases != 2 || pendingCount || calls[6] != 2) return 21;
    external = false;
    if (!Drop(FIRST)) return 22;
    OnNotifyPluginUnloaded(other);
    if (!recoveryId) return 23;
    OnNotifyPluginUnloaded(consumer);
    if (manager != null || recoveryId || releases != 3 || calls[6] != 3) return 24;

    if (!SetManager(consumer, true) || !Drop(FIRST)) return 25;
    cancelOnReturn = true;
    ReturnOnTeam(FIRST, 3, 2);
    if (pendingCount || releases != 4 || calls[4] != 2) return 26;
    Pause_OnOwnershipLost(88, PauseEnd_Released);
    if (lastFinish != view_as<int>(AutoPauseFinish_Manual)) return 27;
    cancelOnReturn = false;
    if (!Drop(FIRST)) return 28;
    now += 10;
    ReturnOnTeam(FIRST, 3, 2);
    if (calls[5] != 2 || calls[4] != 2) return 29;
    OnLibraryRemoved("pause");
    if (!runtime.providerLost || runtime.hasOwnership || runtime.hasPanel) return 30;
    runtime.hasOwnership = true;
    if (ExpiryTick(expiryTimer) != Plugin_Stop || recoveryId || runtime.providerLost) return 36;
    runtime.hasOwnership = false;
    if (Drop(FIRST)) return 37;
    runtime.hasOwnership = true;
    runtime.hasPanel = true;
    if (!Drop(FIRST)) return 31;
    Event_RoundEnd(null, "", false);
    if (recoveryId || pendingCount || expiryTimer != null) return 32;
    bRoundEnd = false;
    if (!Drop(FIRST)) return 33;
    ReturnOnTeam(FIRST, 4, 2);
    Pause_OnOwnershipLost(88, PauseEnd_Released);
    if (lastFinish != view_as<int>(AutoPauseFinish_Restored) || calls[4] != 3) return 34;
    if (!SetManager(consumer, false) || badRequest) return 35;
    if (HandleDisconnect(FIRST, 2, AutoPauseDisconnect_Other, 1, "First")) return 38;
    if (!Drop(FIRST) || Native_GetRemainingTime(other, 0) != -1) return 39;
    if (detailTimed || !StrEqual(detail, "PanelWaitingPlayer: First")) return 52;
    if (SetManager(consumer, true)) return 40;
    ReturnOnTeam(FIRST, 2, 1);
    if (!pendingCount || resuming) return 41;
    ReturnOnTeam(FIRST, 2, 2);
    if (!resuming || pendingCount) return 42;
    Pause_OnOwnershipLost(88, PauseEnd_Released);
    if (recoveryId || !SetManager(consumer, true)) return 43;
    if (!Drop(FIRST) || !Drop(SECOND)) return 44;
    now += 10;
    ExpiryTick(expiryTimer);
    if (calls[5] != 4 || pendingCount || !resuming) return 45;
    char unsafeName[32] = "Player\n\t100%";
    CleanPanelName(unsafeName);
    if (!StrEqual(unsafeName, "Player  100%")) return 50;
    return 0;
}
