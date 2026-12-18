#pragma semicolon 1
#pragma newdecls required
#include <sourcemod>
#undef REQUIRE_PLUGIN
#include <confogl>
#include <l4d2lib>
#define REQUIRE_PLUGIN

// Load only on a disposable test server. Protect this probe across plugin refreshes.
public void OnPluginStart()
{
    RegServerCmd("mapinfo_check", Check);
}

static bool MatchesMap(KeyValues expected)
{
    if (!L4D2_IsMapDataAvailable()) return false;
    float start[3], end[3], point[3], warp[3];
    L4D2_GetMapStartOrigin(start);
    L4D2_GetMapEndOrigin(end);
    expected.GetVector("start_point", point);
    if (GetVectorDistance(start, point) > 0.01) return false;
    expected.GetVector("end_point", point);
    if (GetVectorDistance(end, point) > 0.01) return false;
    L4D2_GetMapValueVector("tank_warpto", warp);
    expected.GetVector("tank_warpto", point);
    if (GetVectorDistance(warp, point) > 0.01) return false;
    if (L4D2_GetMapStartDistance() != expected.GetFloat("start_dist")
        || L4D2_GetMapStartExtraDistance() != expected.GetFloat("start_extra_dist")
        || L4D2_GetMapEndDistance() != expected.GetFloat("end_dist")
        || L4D2_GetMapValueFloat("max_tank_z", -1.0) != expected.GetFloat("max_tank_z", -1.0)
        || L4D2_GetMapValueInt("tank_z_fix") != expected.GetNum("tank_z_fix")) return false;

    KeyValues limits = new KeyValues("ItemLimits");
    L4D2_CopyMapSubsection(limits, "ItemLimits");
    int pills = -2;
    if (expected.JumpToKey("ItemLimits"))
    {
        pills = expected.GetNum("pain_pills", -2);
        expected.GoBack();
    }
    bool copied = limits.GetNum("pain_pills", -2) == pills;
    delete limits;
    char value[16];
    L4D2_GetMapValueString("unconfigured_test_key", value, sizeof(value), "fallback");
    return copied && StrEqual(value, "fallback")
        && L4D2_GetMapValueInt("max_distance", -1) == expected.GetNum("max_distance", -1);
}

static Action Check(int args)
{
    if (!LibraryExists("confogl") || LGO_GetMatchState() != LGO_Match_Ready)
    {
        PrintToServer("[MapCheck] waiting");
        return Plugin_Handled;
    }
    char profile[128], map[PLATFORM_MAX_PATH], path[PLATFORM_MAX_PATH];
    LGO_GetConfigName(profile, sizeof(profile));
    GetCurrentMap(map, sizeof(map));
    FormatEx(path, sizeof(path), "cfg/cfgogl/%s/mapinfo.txt", profile);
    bool minimal = StrEqual(profile, "refined");
    if (minimal) BuildPath(Path_SM, path, sizeof(path), "configs/l4d2lib/mapinfo.txt");
    KeyValues expected = new KeyValues("MapInfo");
    bool ok = LibraryExists("l4d2lib") && (minimal || LibraryExists("l4d2_saferoom_detect"))
        && expected.ImportFromFile(path) && expected.JumpToKey(map) && MatchesMap(expected);
    delete expected;
    PrintToServer("[MapCheck] %s %s %s", ok ? "PASS" : "FAIL", profile, map);
    return Plugin_Handled;
}
