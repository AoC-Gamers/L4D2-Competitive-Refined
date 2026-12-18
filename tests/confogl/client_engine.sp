#pragma newdecls required
#pragma semicolon 1
#include <sourcemod>

// Keep the actual registration, scheduling and reply callbacks.
native void SetRuleCount(int count);
native int ReadRule();
native bool IsBatchTimer();

int humans = 8;
int inKickQueue;
bool Playing(int client) { return client <= humans || client == 18; }
bool Bot(int client) { return client == 18; }
bool Kicking(int client) { return client == inKickQueue; }
#define IsClientInGame Playing
#define IsFakeClient Bot
#define IsClientInKickQueue Kicking
#define QueryClientConVar CaptureQuery
int frames, kicks, commands;
bool IsPluginEnabled() { return true; }
bool IsDebugEnabled() { return false; }
void Ignore(const char[] message, any ...) {
    #pragma unused message
}
void Report(const char[] module, const char[] message, any ...) {
    #pragma unused module
    #pragma unused message
}
void Command(const char[] command, any ...) {
    if (StrEqual(command, "exec cvar_tracking.cfg")) commands++;
}
void NextFrame(RequestFrameCallback callback, any data) {
    #pragma unused callback
    #pragma unused data
    frames++;
}
void Kick(int client, const char[] message, any ...) {
    #pragma unused message
    if (client == 1) kicks++;
}
#define CPrintToChatAll Ignore
#define Debug_LogError Report
#define RequestFrame NextFrame
#define ServerCommand Command
#define KickClient Kick
