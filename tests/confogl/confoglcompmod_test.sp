#pragma newdecls required
#pragma semicolon 1
#include <sourcemod>
#if defined OPTIONAL_PROVIDER
    #undef REQUIRE_PLUGIN
#endif
#include <confogl>

public Action LGO_OnMatchModeAutoUnload_Pre()
{
    return Plugin_Handled;
}

public void LGO_OnMatchModeLoaded() {}
public void LGO_OnMatchModeUnloaded() {}
public void LGO_OnMatchModeUnloadedEx(LGO_UnloadReason reason) {}
public void LGO_OnMatchModeReady(const char[] config) {}

public bool ProbeAutoLoad()
{
    char config[128], map[PLATFORM_MAX_PATH];
    return LGO_GetAutoLoadConfig(config, sizeof(config)) && LGO_GetAutoLoadMap(map, sizeof(map))
        && LGO_SetAutoLoadConfig(config) && LGO_SetAutoLoadMap(map);
}

public bool Probe()
{
    if (LGO_GetMatchState() == LGO_Match_Unloaded)
        return LGO_LoadMatchMode("zm1v1", "c9m1_alleys");
    return LGO_IsMatchReady() && LGO_IsMatchModeLoaded() && LGO_GetAutoUnloadRemaining() >= 0 && LGO_UnloadMatchMode();
}
