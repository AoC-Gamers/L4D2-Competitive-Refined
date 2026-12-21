#pragma newdecls required
#pragma semicolon 1
#include <sourcemod>
#define CONFOGL_PROVIDER
#include <confogl>
#include <plugin_manager>

#define MODULE_CVARSETTINGS 1
int registrations, commits, deferredChanges, cancelledChanges;
void CVS_PrepareChange() { deferredChanges++; }
void CVS_CancelChange() { cancelledChanges++; }
void CVS_BeginMatch() { registrations++; }
void CVS_Commit() { commits++; }

void Configs_ClearProfile() {}
bool g_bMapProvider = true;
float now;
bool human, managerAvailable = true, profileExists = true, defer, resetInside;
int queuedMarkers, frames;
int marker, beforeCalls, legacyCalls, reasonCalls, readyCalls, loadedCalls;
Handle current;
LGO_UnloadReason lastReason;
char requested[152] = "zm1v1", requestedMap[64];

float Time() { return now; }
bool Connected(int client) { return client == 2 && human; }
bool Fake(int client) { return client == 3; }
bool IsHumansOnServer() { return human; }
bool HasCommand(const char[] name) { return managerAvailable && StrEqual(name, "pm_unload_plugins"); }
bool IsDebugEnabled() { return false; }
bool IsPluginEnabled(bool set, bool value) { return set && value; }
bool SetCustomCfg(const char[] name) { return StrEqual(name, "zm1v1"); }
bool Configs_ProfilePath(const char[] name, char[] path, int size) { strcopy(path, size, name); return SetCustomCfg(name); }
void Configs_GetName(char[] config, int size) { strcopy(config, size, "zm1v1"); }
bool ExecuteCfg(const char[] file) {
    #pragma unused file
    return profileExists;
}
bool DisplayName(const char[] map, char[] output, int size)
{
    strcopy(output, size, map);
    return StrEqual(map, "c9m1_alleys");
}
void Chat(const char[] message, any ...) {
    #pragma unused message
}
void ChatOne(int client, const char[] message, any ...) {
    #pragma unused client
    #pragma unused message
}
void TextLength(int n, int &size) { size = n == 1 ? strlen(requested) : strlen(requestedMap); }
void Text(int n, char[] output, int size)
{
    if (n == 1) strcopy(output, size, requested);
    else strcopy(output, size, requestedMap);
}
int Argument(int n) { return n == 1 ? marker : 0; }
void Start(Handle fwd) { current = fwd; }
void Reason(LGO_UnloadReason reason) { lastReason = reason; }
void Config(const char[] name) { if (!StrEqual(name, "zm1v1")) readyCalls = -100; }
void Finish(any &result = 0)
{
    switch (view_as<int>(current))
    {
        case 1: loadedCalls++;
        case 2: legacyCalls++;
        case 3:
        {
            beforeCalls++;
            result = defer ? Plugin_Handled : Plugin_Continue;
            if (resetInside) RM_Cmd_ResetMatch(0, 0);
        }
        case 4: reasonCalls++;
        case 5: readyCalls++;
    }
}
void Command(const char[] command, any ...)
{
    if (StrEqual(command, "confogl_match_configured %d")) queuedMarkers++;
}
void NextFrame(RequestFrameCallback callback, any data = 0)
{
    #pragma unused callback
    #pragma unused data
    frames++;
}
#define ServerCommand Command
#define RequestFrame NextFrame
#define GetTickedTime Time
#define IsClientConnected Connected
#define IsFakeClient Fake
#define CommandExists HasCommand
#define CPrintToChatAll Chat
#define CPrintToChat ChatOne
#define GetNativeStringLength TextLength
#define GetNativeString Text
#define GetMapDisplayName DisplayName
#define GetCmdArgInt Argument
#define Call_StartForward Start
#define Call_PushCell Reason
#define Call_PushString Config
#define Call_Finish Finish
#define CreateConVarEx CreateConVar
#define FindConVarEx FindConVar
