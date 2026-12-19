#pragma newdecls required
#pragma semicolon 1
#include <sourcemod>

// Keep the actual scheduling and reply callbacks.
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
int kicks, announcements;
void Announce(const char[] message, any ...) {
    #pragma unused message
    announcements++;
}
void Kick(int client, const char[] message, any ...) {
    #pragma unused message
    if (client == 1) kicks++;
}
#define CPrintToChatAll Announce
#define KickClient Kick
