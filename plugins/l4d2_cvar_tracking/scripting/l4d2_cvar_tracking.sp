#pragma semicolon 1
#pragma newdecls required

#include <sourcemod>
#include <colors>

#include "l4d2_cvar_tracking/checks.sp"
#include "l4d2_cvar_tracking/rules.sp"

public Plugin myinfo =
{
    name = "L4D2 CVar Tracking",
    author = "Confogl Team, A1m`, AoC-Gamers",
    description = "Check client ConVars against server-wide KeyValues rules",
    version = "1.1.1",
    url = "https://github.com/AoC-Gamers/L4D2-Competitive-Refined"
};

enum struct PluginRuntimeState
{
    bool lateLoad;
}

PluginRuntimeState g_Runtime;

public APLRes AskPluginLoad2(Handle myself, bool late, char[] error, int errMax)
{
    g_Runtime.lateLoad = late;
    return APLRes_Success;
}

public void OnPluginStart()
{
    LoadTranslations("l4d2_cvar_tracking.phrases");
    char path[PLATFORM_MAX_PATH];
    BuildPath(Path_SM, path, sizeof(path), "data/cvar_tracking.txt");
    g_Rules = new ArrayList(sizeof(ClientRule));
    KeyValues config = new KeyValues("CvarTracking");
    bool loaded = config.ImportFromFile(path) && ReadRules(config);
    delete config;
    if (!loaded)
    {
        SetFailState("Cannot read client rules from %s", path);
        return;
    }

    g_cvEnabled = CreateConVar("sm_cvar_tracking_enable", "1", "Check human players' client ConVars", FCVAR_NONE, true, 0.0, true, 1.0);
    g_cvShowReason = CreateConVar("sm_cvar_tracking_show_reason", "1", "Announce kicks and their reasons in public chat (0 = silent, 1 = announce)", FCVAR_NONE, true, 0.0, true, 1.0);
    g_cvEnabled.AddChangeHook(OnEnabledChanged);
    HookEvent("player_disconnect", OnPlayerDisconnect, EventHookMode_Pre);
    RegAdminCmd("sm_cvar_tracking_add", Command_Add, ADMFLAG_CONFIG, "Add a client rule: <cvar> <min|-> <max|-> [kick|log]");
    RegAdminCmd("sm_cvar_tracking_remove", Command_Remove, ADMFLAG_CONFIG, "Remove a client rule: <cvar>");
    RegAdminCmd("sm_cvar_tracking_list", Command_List, ADMFLAG_CONFIG, "List client rules in the console");

    if (g_Runtime.lateLoad)
        RestartChecks();
}

void OnEnabledChanged(ConVar convar, const char[] previous, const char[] current)
{
    RestartChecks();
}

Action Command_List(int client, int args)
{
    CReplyToCommand(client, "%t %t", "Tag", "RuleSummary", g_Rules.Length, g_cvEnabled.BoolValue ? "Enabled" : "Disabled");
    char tag[64];
    FormatEx(tag, sizeof(tag), "%T", "Tag", client);
    CRemoveTags(tag, sizeof(tag));
    ClientRule rule;
    for (int i = 0; i < g_Rules.Length; i++)
    {
        g_Rules.GetArray(i, rule, sizeof(rule));
        char bounds[96];
        FormatBounds(rule, bounds, sizeof(bounds));
        PrintToConsole(client, "%s %T", tag, "RuleDetails", client, rule.name, bounds, rule.logOnly ? "log" : "kick");
    }
    return Plugin_Handled;
}

Action Command_Add(int client, int args)
{
    char name[65], low[64], high[64], action[16] = "kick";
    if (args < 3 || args > 4 || !GetCmdArg(1, name, sizeof(name)) || !ValidName(name)
        || !GetCmdArg(2, low, sizeof(low)) || !GetCmdArg(3, high, sizeof(high))
        || (StrEqual(low, "-") && StrEqual(high, "-")))
    {
        CReplyToCommand(client, "%t %t", "Tag", "AddUsage");
        return Plugin_Handled;
    }
    if (args == 4)
        GetCmdArg(4, action, sizeof(action));

    if (FindRule(name) != -1)
    {
        CReplyToCommand(client, "%t %t", "Tag", "RuleExists", name);
        return Plugin_Handled;
    }

    ClientRule rule;
    if (!ParseRule(rule, low, high, action))
    {
        CReplyToCommand(client, "%t %t", "Tag", "InvalidRule", name);
        return Plugin_Handled;
    }
    strcopy(rule.name, sizeof(rule.name), name);
    g_Rules.PushArray(rule, sizeof(rule));
    RestartChecks();
    CReplyToCommand(client, "%t %t", "Tag", "RuleAdded", name);
    return Plugin_Handled;
}

Action Command_Remove(int client, int args)
{
    char name[65];
    if (args != 1 || !GetCmdArg(1, name, sizeof(name)) || !ValidName(name))
    {
        CReplyToCommand(client, "%t %t", "Tag", "RemoveUsage");
        return Plugin_Handled;
    }

    int index = FindRule(name);
    if (index == -1)
    {
        CReplyToCommand(client, "%t %t", "Tag", "RuleMissing", name);
        return Plugin_Handled;
    }
    g_Rules.Erase(index);
    RestartChecks();
    CReplyToCommand(client, "%t %t", "Tag", "RuleRemoved", name);
    return Plugin_Handled;
}
