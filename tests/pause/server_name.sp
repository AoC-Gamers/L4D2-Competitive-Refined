#pragma semicolon 1
#pragma newdecls required
#include <sourcemod>

#define LONG_NAME "[AoC] Desarrollo Competitivo Valparaiso #13"
char selectorValue[128] = "sm_sn_main";
char mainName[192] = "Hostname";
bool available, legacy;

methodmap TestConVar < Handle
{
    property int Flags
    {
        public get()
        {
            return view_as<int>(this) == 5 ? FCVAR_PROTECTED : 0;
        }
    }

    public void GetString(char[] output, int size)
    {
        switch (view_as<int>(this))
        {
            case 1: strcopy(output, size, selectorValue);
            case 2: strcopy(output, size, mainName);
            case 3: strcopy(output, size, "Server | Versus");
            case 4: strcopy(output, size, "Configured server");
            case 5: strcopy(output, size, "Hidden");
        }
    }
}

TestConVar Lookup(const char[] source)
{
    if (available && StrEqual(source, "sm_sn_main"))
        return view_as<TestConVar>(2);
    if (StrEqual(source, "hostname"))
        return view_as<TestConVar>(3);
    if (StrEqual(source, "custom_name") || (legacy && StrEqual(source, "sn_main_name")))
        return view_as<TestConVar>(4);
    if (StrEqual(source, "private_value"))
        return view_as<TestConVar>(5);
    return null;
}

#define ConVar TestConVar
#define FindConVar Lookup
#include <readyup_server_name>

bool Displays(const char[] expected, bool withSelector = true)
{
    char output[192];
    ReadyUp_GetPanelServerName(withSelector ? view_as<TestConVar>(1) : null, output, sizeof(output));
    return StrEqual(expected, output);
}

public int RunTests()
{
    if (!Displays("Server | Versus")) return 1;
    available = true;
    if (!Displays("Server | Versus")) return 2;
    strcopy(mainName, sizeof(mainName), LONG_NAME);
    if (!Displays(LONG_NAME) || !Displays(LONG_NAME, false)) return 3;
    strcopy(mainName, sizeof(mainName), "  Renamed #13  ");
    if (!Displays("Renamed #13")) return 4;
    strcopy(selectorValue, sizeof(selectorValue), " custom_name ");
    if (!Displays("Configured server")) return 5;
    strcopy(selectorValue, sizeof(selectorValue), "hostname");
    if (!Displays("Server | Versus")) return 6;
    strcopy(selectorValue, sizeof(selectorValue), "sn_main_name");
    if (!Displays("Renamed #13")) return 7;
    legacy = true;
    if (!Displays("Configured server")) return 8;
    strcopy(selectorValue, sizeof(selectorValue), "private_value");
    if (!Displays("Server | Versus")) return 9;
    strcopy(selectorValue, sizeof(selectorValue), "sm_sn_main");
    strcopy(mainName, sizeof(mainName), " ");
    if (!Displays("Server | Versus")) return 10;
    available = false;
    if (!Displays("Server | Versus", false)) return 11;
    return 0;
}
