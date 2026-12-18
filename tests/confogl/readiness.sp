#pragma semicolon 1
#pragma newdecls required

#include <sourcemod>
#undef REQUIRE_PLUGIN
#include <confogl>
#define REQUIRE_PLUGIN

// Install test copies before and after Confogl in the disposable profile.
enum struct PluginRuntimeState
{
    bool hasConfogl;
    bool initialized;
    char filename[PLATFORM_MAX_PATH];
}
PluginRuntimeState g_Runtime;

public void OnPluginStart()
{
    GetPluginFilename(null, g_Runtime.filename, sizeof(g_Runtime.filename));
}

public void OnAllPluginsLoaded()
{
    g_Runtime.hasConfogl = LibraryExists("confogl");
}

public void OnLibraryAdded(const char[] name)
{
    if (StrEqual(name, "confogl")) g_Runtime.hasConfogl = true;
}

public void OnLibraryRemoved(const char[] name)
{
    if (StrEqual(name, "confogl")) g_Runtime.hasConfogl = false;
}

public void OnMapStart()
{
    g_Runtime.initialized = false;
    PrintToServer("[InitCheck] %s map-start", g_Runtime.filename);
}

public void LGO_OnMatchModeLoaded()
{
    LGO_MatchState state = LGO_GetMatchState();
    if (LGO_IsMatchReady() || (state != LGO_Match_Restarting && state != LGO_Match_Configuring))
        SetFailState("Unexpected state at activation: %d", state);
    PrintToServer("[InitCheck] %s loaded %d", g_Runtime.filename, state);
}

public void LGO_OnMatchModeUnloaded()
{
    if (LGO_IsMatchReady()) SetFailState("Ready during unload");
    g_Runtime.initialized = false;
}

public void OnConfigsExecuted()
{
    if (g_Runtime.hasConfogl && LGO_IsMatchReady()) InitializeMap();
}

public void LGO_OnMatchModeReady(const char[] config)
{
    if (!LGO_IsMatchReady() || LGO_GetMatchState() != LGO_Match_Ready || g_Runtime.initialized)
        SetFailState("Invalid or duplicate ready event for %s", config);
    InitializeMap();
}

void InitializeMap()
{
    if (g_Runtime.initialized) return;
    g_Runtime.initialized = true;
    char map[PLATFORM_MAX_PATH], profile[128];
    GetCurrentMap(map, sizeof(map));
    LGO_GetConfigName(profile, sizeof(profile));
    PrintToServer("[InitCheck] %s initialized %s %s", g_Runtime.filename, profile, map);
}
