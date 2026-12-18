#pragma semicolon 1
#pragma newdecls required

#include <sourcemod>
#include <sdktools>
#include <confogl>

#define TEAM_SURVIVOR 2
#define TEAM_INFECTED 3
#define MOVEMENT "m_flLaggedMovementValue"

public Plugin myinfo =
{
    name = "L4D2 Water Slowdown",
    author = "Confogl Team, A1m`, AoC-Gamers",
    description = "Extra water slowdown for survivors and mounted Jockeys",
    version = "1.0.0",
    url = "https://github.com/AoC-Gamers/L4D2-Competitive-Refined"
};

enum struct Movement
{
    bool active;
    float original;
    float applied;
}

Movement g_Movement[MAXPLAYERS + 1];
ConVar g_cvEnabled, g_cvFactor;
float g_Factor;
bool g_MapReady;

public void OnPluginStart()
{
    g_cvEnabled = CreateConVar("confogl_waterslowdown", "1", "Enable extra water slowdown",
        FCVAR_NONE, true, 0.0, true, 1.0);
    g_cvFactor = CreateConVar("confogl_slowdown_factor", "0.90", "Water movement multiplier (1.0 leaves speed unchanged)");
    g_cvEnabled.AddChangeHook(OnSettingChanged);
    g_cvFactor.AddChangeHook(OnSettingChanged);
    ReadSettings();
    HookEvent("round_start", OnRoundStart, EventHookMode_PostNoCopy);
}

public void OnConfigsExecuted()
{
    g_MapReady = LGO_IsMatchReady();
}

public void LGO_OnMatchModeReady(const char[] config)
{
    g_MapReady = true;
}

public void LGO_OnMatchModeUnloaded()
{
    StopSlowdown();
}

public void OnMapEnd()
{
    StopSlowdown();
}

public void OnPluginEnd()
{
    StopSlowdown();
}

public void OnClientDisconnect(int client)
{
    RestoreMovement(client);
}

void StopSlowdown()
{
    g_MapReady = false;
    RestoreAll();
}

void OnRoundStart(Event event, const char[] name, bool dontBroadcast)
{
    RestoreAll();
}

void ReadSettings()
{
    g_Factor = g_cvEnabled.BoolValue ? g_cvFactor.FloatValue : 1.0;
}

void OnSettingChanged(ConVar convar, const char[] oldValue, const char[] newValue)
{
    RestoreAll();
    ReadSettings();
}

void RestoreAll()
{
    for (int client = 1; client <= MaxClients; client++)
        RestoreMovement(client);
}

void RestoreMovement(int client)
{
    if (!g_Movement[client].active)
        return;

    g_Movement[client].active = false;
    // A different plugin or the engine may have taken over movement.
    if (IsClientInGame(client) && GetEntPropFloat(client, Prop_Send, MOVEMENT) == g_Movement[client].applied)
        SetEntPropFloat(client, Prop_Send, MOVEMENT, g_Movement[client].original);
}

bool NeedsSlowdown(int client, int buttons)
{
    if (!IsPlayerAlive(client))
        return false;

    switch (GetClientTeam(client))
    {
        case TEAM_SURVIVOR:
        {
            int flags = GetEntityFlags(client);
            // IN_JUMP is a command button. The same bit in entity flags means crouching.
            return (flags & FL_INWATER) != 0
                || (g_Movement[client].active && (buttons & IN_JUMP) && !(flags & FL_ONGROUND));
        }
        case TEAM_INFECTED:
        {
            int victim = GetEntPropEnt(client, Prop_Send, "m_jockeyVictim");
            return victim > 0 && victim <= MaxClients && IsClientInGame(victim)
                && IsPlayerAlive(victim) && GetClientTeam(victim) == TEAM_SURVIVOR
                && (GetEntityFlags(victim) & FL_INWATER) != 0;
        }
    }
    return false;
}

public void OnPlayerRunCmdPost(int client, int buttons, int impulse, const float vel[3], const float angles[3],
    int weapon, int subtype, int cmdnum, int tickcount, int seed, const int mouse[2])
{
    if (!g_MapReady || g_Factor == 1.0)
        return;

    if (!NeedsSlowdown(client, buttons))
    {
        RestoreMovement(client);
        return;
    }

    if (g_Movement[client].active)
        return;

    g_Movement[client].active = true;
    g_Movement[client].original = GetEntPropFloat(client, Prop_Send, MOVEMENT);
    g_Movement[client].applied = g_Movement[client].original * g_Factor;
    SetEntPropFloat(client, Prop_Send, MOVEMENT, g_Movement[client].applied);
}
