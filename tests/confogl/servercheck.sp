#pragma semicolon 1
#pragma newdecls required
#include <sourcemod>

// Disposable server only. Protect servercheck.smx across plugin refreshes.
// See the Confogl guide for the two match-only settings and test sequence.
static ConVar early, late;

public void OnPluginStart()
{
    early = CreateConVar("refined_probe_early", "10");
    RegServerCmd("servercheck", Check);
}

static Action Check(int args)
{
    char stage[16];
    GetCmdArg(1, stage, sizeof(stage));
    bool ok;
    if (StrEqual(stage, "start") && late == null)
    {
        ok = early.IntValue == 20;
        // Introduce a provider after the first map and simulate an external change.
        late = CreateConVar("refined_probe_late", "30");
        early.IntValue = 11;
    }
    else if (StrEqual(stage, "map") && late != null)
    {
        ok = early.IntValue == 20 && late.IntValue == 40;
    }
    else if (StrEqual(stage, "reset") && late != null)
    {
        ok = early.IntValue == 10 && late.IntValue == 30;
    }
    PrintToServer("[ServerCheck] %s %s", ok ? "PASS" : "FAIL", stage);
    return Plugin_Handled;
}
