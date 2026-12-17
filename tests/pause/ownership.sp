#pragma semicolon 1
#pragma newdecls required
#include <sourcemod>
#include <colors>

Handle current;
int engineResumes, liveNotifications;
int losses, lastId;
PauseEndReason lastReason;

char lastChatPhrase[48];
void CaptureChat(const char[] message, const char[] tag, const char[] phrase, any ...) {
    if (!StrEqual(message, "%t %t") || !StrEqual(tag, "Tag")) return;
    strcopy(lastChatPhrase, sizeof(lastChatPhrase), phrase);
}
void Begin(Handle fwd) { current = fwd; }
void Cell(any value)
{
    if (lastId == 0)
        lastId = value;
    else
        lastReason = value;
}
void Finish()
{
    if (current == view_as<Handle>(31))
        losses++;
    if (current == view_as<Handle>(32))
        liveNotifications++;
}

int nativeId;
int IdParam(int index) { return index == 1 ? nativeId : (index == 3 ? 1 : 0); }
void TextParam(int index, char[] buffer, int length)
{
    strcopy(buffer, length, index == 2 ? "Waiting" : "Trigger");
}
#define GetNativeCell IdParam
#define GetNativeString TextParam
void ClientCommandProbe(int client, const char[] command, any ...)
{
    if (client > 0 && StrEqual(command, "unpause"))
        engineResumes++;
}
#define FakeClientCommand ClientCommandProbe
#define CPrintToChatAll CaptureChat
#define Call_StartForward Begin
#define Call_PushCell Cell
#define Call_Finish Finish
#include "pause.sp"

public int RunTests()
{
    if (ResolvePanelLimit(2, 8, 16) != 2 || ResolvePanelLimit(-1, 8, 16) != 8) return 25;
    if (ResolvePanelLimit(-1, -1, 8) != 8 || ResolvePanelLimit(0, 0, 8) != 8) return 26;
    if (CanDisplayPanel(MenuSource_Normal, 0, 2) || CanDisplayPanel(MenuSource_External, 0, 3)) return 27;
    if (CanDisplayPanel(MenuSource_None, -1, 3) || CanDisplayPanel(MenuSource_None, 2, 2)) return 28;
    if (!CanDisplayPanel(MenuSource_RawPanel, 2, 3) || !CanDisplayPanel(MenuSource_None, 0, 1)) return 29;
    Handle owner = view_as<Handle>(11);
    Handle other = view_as<Handle>(12);
    ownershipLostForward = view_as<Handle>(31);
    unpauseForward = view_as<Handle>(32);
    if (AcquirePause(owner, "") || view_as<PauseType>(Native_GetType(owner, 0)) != PauseType_None) return 1;
    int id = AcquirePause(owner, "Reconnecting");
    if (!id || !OwnsPause(owner, id) || view_as<PauseType>(Native_GetType(owner, 0)) != PauseType_Plugin) return 2;
    if (AcquirePause(other, "Test") || ReleasePause(other, id) || ReleasePause(owner, id + 1)) return 3;
    if (Unpause_Cmd(1, 0) != Plugin_Handled || readyCountdownTimer != null) return 4;
    nativeId = id;
    if (Native_SetPanelText(other, 2) || !Native_SetPanelText(owner, 2) || !StrEqual(pauseDetails, "Waiting")) return 30;
    if (panelHasCountdown || !Native_SetPanelText(owner, 3) || !panelHasCountdown) return 40;
    if (!Native_SetPanelText(owner, 2) || panelHasCountdown) return 41;
    if (!Native_SetPanelText(owner, 3)) return 42;
    if (Native_ForceWithReason(other, 1)) return 31;
    if (!ReleasePause(owner, id) || ReleasePause(owner, id)) return 5;
    if (pauseDetails[0] || panelHasCountdown || Native_SetPanelText(owner, 2)) return 32;
    Handle stale = readyCountdownTimer;
    if (AcquirePause(owner, "Second crash") != id || readyCountdownTimer != null) return 6;
    if (!ReleasePause(owner, id)) return 7;
    ForcePause_Cmd(0, 0);
    if (pauseReason[0] || pauseDetails[0]) return 33;
    if (losses != 1 || lastId != id || lastReason != PauseEnd_AdminOverride) return 8;
    OnNotifyPluginUnloaded(owner);
    ReadyCountdownDelay_Timer(stale);
    if (!isPaused || readyCountdownTimer != null || ReleasePause(owner, id)) return 9;
    if (view_as<PauseType>(Native_GetType(owner, 0)) != PauseType_Admin || AcquirePause(owner, "Test")) return 10;
    Unpause();
    lastId = 0;
    int next = AcquirePause(owner, "Test");
    if (!next || next == id || ReleasePause(owner, id)) return 11;
    OnNotifyPluginUnloaded(other);
    if (!OwnsPause(owner, next)) return 12;
    OnNotifyPluginUnloaded(owner);
    if (losses != 2 || lastReason != PauseEnd_OwnerUnloaded || readyCountdownTimer == null) return 13;
    Unready_Cmd(1, 0);
    if (readyCountdownTimer == null) return 21;
    ReadyCountdownDelay_Timer(readyCountdownTimer);
    if (isPaused) return 14;
    lastId = 0;
    id = AcquirePause(owner, "Test");
    if (!ReleasePause(owner, id)) return 15;
    ReadyCountdownDelay_Timer(readyCountdownTimer);
    if (isPaused || losses != 3 || lastReason != PauseEnd_Released) return 16;
    lastId = 0;
    if (!AcquirePause(owner, "Test")) return 17;
    int before = engineResumes;
    int notices = liveNotifications;
    RoundEnd_Event(null, "", false);
    if (engineResumes != before + 1 || liveNotifications != notices || lastReason != PauseEnd_RoundReset) return 36;
    RoundEnd_Event(null, "", false);
    if (engineResumes != before + 1) return 37;
    RoundStart_Event(null, "", false);
    lastId = 0;
    if (!AcquirePause(owner, "Test")) return 38;
    OnMapEnd();
    if (engineResumes != before + 1) return 39;
    if (lastReason != PauseEnd_RoundReset || AcquirePause(owner, "Test")) return 18;
    RoundStart_Event(null, "", false);
    delayedPauseTimer = view_as<Handle>(123);
    if (AcquirePause(owner, "Test")) return 19;
    delayedPauseTimer = null;
    isPaused = true;
    if (view_as<PauseType>(Native_GetType(owner, 0)) != PauseType_Player || AcquirePause(owner, "Test")) return 20;
    Unpause();
    lastId = 0;
    id = AcquirePause(owner, "Test");
    ForceUnpause_Cmd(0, 0);
    if (!StrEqual(lastChatPhrase, "ServerResume")) return 43;
    if (ReleasePause(owner, id) || lastReason != PauseEnd_AdminOverride) return 22;
    ReadyCountdownDelay_Timer(readyCountdownTimer);
    lastId = 0;
    if (!Native_ForceWithReason(other, 1) || ownedPauseId || !StrEqual(pauseReason, "Trigger")) return 34;
    Unpause();
    if (pauseReason[0]) return 35;
    ForcePause_Cmd(0, 0);
    ForceUnpause_Cmd(1, 0);
    if (!StrEqual(lastChatPhrase, "ForceUnpause")) return 44;
    ReadyCountdownDelay_Timer(readyCountdownTimer);
    if (!AcquirePause(owner, "Test")) return 23;
    OnPluginEnd();
    if (isPaused || lastReason != PauseEnd_ProviderUnloaded) return 24;
    return 0;
}
