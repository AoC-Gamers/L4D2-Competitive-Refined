/*
    SourcePawn is Copyright (C) 2006-2015 AlliedModders LLC.  All rights reserved.
    SourceMod is Copyright (C) 2006-2015 AlliedModders LLC.  All rights reserved.
    Pawn and SMALL are Copyright (C) 1997-2015 ITB CompuPhase.
    Source is Copyright (C) Valve Corporation.
    All trademarks are property of their respective owners.

    This program is free software: you can redistribute it and/or modify it
    under the terms of the GNU General Public License as published by the
    Free Software Foundation, either version 3 of the License, or (at your
    option) any later version.

    This program is distributed in the hope that it will be useful, but
    WITHOUT ANY WARRANTY; without even the implied warranty of
    MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU
    General Public License for more details.

    You should have received a copy of the GNU General Public License along
    with this program.  If not, see <http://www.gnu.org/licenses/>.
*/

#pragma newdecls required

#include <sourcemod>
#include <left4dhooks>
#include <colors>

#undef REQUIRE_PLUGIN
#include <readyup>
#include <pause>
#define AUTOPAUSE_PROVIDER
#include "include/autopause.inc"

#define DEBUG_SM   1
#define DEBUG_CHAT 2

char sDebugMessage[256];

public Plugin myinfo =
{
    name = "L4D2 Auto-pause",
    author = "Darkid, Griffin, StarterX4, Forgetest, J.",
    description = "When a player disconnects due to crash, automatically pause the game. When they rejoin, give them a correct spawn timer.",
    version = "2.6.5",
    url = "https://github.com/AoC-Gamers/L4D2-Competitive-Refined"
}

ConVar
    convarEnabled,
    convarForce,
    convarForceUnpause,
    convarDebug;

StringMap
    crashedPlayers,
    teamPlayers;

enum struct AutoPauseRuntime
{
    bool lateLoad;
    bool hasReadyUp;
    bool hasPause;
    bool hasOwnership;
    bool hasPanel;
    bool providerLost;
}

AutoPauseRuntime runtime;
bool bRoundEnd;

#include "autopause/recovery.sp"

public void OnPluginStart()
{
    convarEnabled = CreateConVar("autopause_enable", "1", "Whether or not to automatically pause when a player crashes.");
    convarForce = CreateConVar("autopause_force", "0", "Whether or not to force pause when a player crashes.");
    convarForceUnpause = CreateConVar("autopause_forceunpause", "0", "Resume owned forced pauses when all crashed players return to their teams.");
    convarDebug = CreateConVar("autopause_apdebug", "0", "0: No Debugging - 1: Sourcemod Logs - 2: PrintToChat - 3: Both", _, true, 0.0, true, 3.0);

    crashedPlayers = new StringMap();
    convarEnabled.AddChangeHook(EnabledChanged);
    teamPlayers = new StringMap();

    HookEvent("round_start", Event_RoundStart);
    HookEvent("round_end", Event_RoundEnd);
    HookEvent("player_team", Event_PlayerTeam);
    HookEvent("player_disconnect", Event_PlayerDisconnect, EventHookMode_Pre);

    LoadTranslations("autopause.phrases");
    if (runtime.lateLoad)
        RequestFrame(SeedTeams);
}

void SeedTeams(any data)
{
    for (int client = 1; client <= MaxClients; client++)
        UpdatePlayer(client);
}

public void OnAllPluginsLoaded()
{
    runtime.hasReadyUp = LibraryExists(READYUP_LIBRARY);
    runtime.hasPause = LibraryExists(PAUSE_LIBRARY);
    runtime.hasOwnership = runtime.hasPause && HasOwnershipAPI();
    runtime.hasPanel = runtime.hasPause && HasPanelAPI();
}

public void OnLibraryRemoved(const char[] name)
{
    if (strcmp(name, READYUP_LIBRARY) == 0)
        runtime.hasReadyUp = false;

    if (strcmp(name, PAUSE_LIBRARY) == 0)
    {
        runtime.hasPause = false;
        runtime.hasOwnership = false;
        runtime.hasPanel = false;
        runtime.providerLost = true;
    }
}

public void OnLibraryAdded(const char[] name)
{
    if (strcmp(name, READYUP_LIBRARY) == 0)
        runtime.hasReadyUp = true;

    if (strcmp(name, PAUSE_LIBRARY) == 0)
    {
        runtime.hasPause = true;
        runtime.hasOwnership = HasOwnershipAPI();
        runtime.hasPanel = HasPanelAPI();
    }
}

bool HasOwnershipAPI()
{
    return GetFeatureStatus(FeatureType_Native, "Pause_Acquire") == FeatureStatus_Available
        && GetFeatureStatus(FeatureType_Native, "Pause_Release") == FeatureStatus_Available
        && GetFeatureStatus(FeatureType_Native, "Pause_IsOwner") == FeatureStatus_Available;
}

void EnabledChanged(ConVar cvar, const char[] oldValue, const char[] newValue)
{
    if (!cvar.BoolValue)
        StopRecovery(AutoPauseFinish_Disabled);
}

public void OnMapEnd()
{
    bRoundEnd = true;
    FinishRecovery(AutoPauseFinish_Reset);
    crashedPlayers.Clear();
    teamPlayers.Clear();
}

public void OnPluginEnd()
{
    StopRecovery(AutoPauseFinish_Disabled);
    delete crashedPlayers;
    delete teamPlayers;
}

void Event_RoundStart(Event event, char[] name, bool dontBroadcast)
{
    FinishRecovery(AutoPauseFinish_Reset);
    crashedPlayers.Clear();
    // @Forgetest: "player_team" happens before "round_start"
    bRoundEnd = false;
}

void Event_RoundEnd(Event event, char[] name, bool dontBroadcast)
{
    bRoundEnd = true;
    FinishRecovery(AutoPauseFinish_Reset);
}

public void OnClientPutInServer(int client)
{
    UpdatePlayer(client);
}

public void OnClientPostAdminCheck(int client)
{
    UpdatePlayer(client);
}

void Event_PlayerTeam(Event event, char[] name, bool dontBroadcast)
{
    // player_team fires inside ChangeClientTeam, before the entity changes.
    // Defer all team-dependent work and resolve the connection again.
    if (!event.GetBool("disconnect"))
        RequestFrame(ConfirmPlayerTeam, event.GetInt("userid"));
}

void ConfirmPlayerTeam(int userid)
{
    UpdatePlayer(GetClientOfUserId(userid));
}

void UpdatePlayer(int client)
{
    char steamId[18];
    if (!client || !IsClientInGame(client) || IsFakeClient(client)
        || !GetClientAuthId(client, AuthId_SteamID64, steamId, sizeof(steamId)))
        return;

    int team = GetClientTeam(client);

    if (team == L4D_TEAM_SURVIVOR || team == L4D_TEAM_INFECTED)
        teamPlayers.SetValue(steamId, team);
    else
        teamPlayers.Remove(steamId);

    float spawnTime;
    if (team == L4D_TEAM_INFECTED && crashedPlayers.GetValue(steamId, spawnTime))
    {
        L4D_SetPlayerSpawnTime(client, spawnTime, true);
        crashedPlayers.Remove(steamId);
    }
    if (pendingCount)
        TrackReturn(steamId, client);
}

void Event_PlayerDisconnect(Event event, char[] name, bool dontBroadcast)
{
    int client = GetClientOfUserId(event.GetInt("userid"));
    char steamId[18];
    if (!client || !IsClientConnected(client) || IsFakeClient(client)
        || !GetClientAuthId(client, AuthId_SteamID64, steamId, sizeof(steamId)))
        return;

    int i = PendingIndex(steamId);
    if (i != -1)
        pending[i].connected = false;

    int team;
    if (!teamPlayers.GetValue(steamId, team))
        return;
    teamPlayers.Remove(steamId);
    if (team == L4D_TEAM_SURVIVOR && (!IsClientInGame(client) || !IsPlayerAlive(client)))
        return;

    // The cached team can outlive the player entity during disconnect.
    if (team == L4D_TEAM_INFECTED && IsClientInGame(client) && IsValidEntity(client))
    {
        float timeLeft = L4D_GetPlayerSpawnTime(client);
        if (timeLeft > 0.0)
            crashedPlayers.SetValue(steamId, timeLeft);
    }

    if (!convarEnabled.BoolValue || bRoundEnd || (runtime.hasReadyUp && IsInReady()))
        return;

    char reason[128], timeout[64];
    event.GetString("reason", reason, sizeof(reason));
    Format(timeout, sizeof(timeout), "%N timed out", client);
    AutoPauseDisconnect cause = AutoPauseDisconnect_Other;
    if (StrEqual(reason, timeout))
        cause = AutoPauseDisconnect_Timeout;
    else if (StrEqual(reason, "No Steam logon"))
        cause = AutoPauseDisconnect_SteamLogon;

    char playerName[MAX_NAME_LENGTH];
    event.GetString("name", playerName, sizeof(playerName));
    if (!playerName[0])
        GetClientName(client, playerName, sizeof(playerName));
    CleanPanelName(playerName);
    bool accepted = HandleDisconnect(steamId, team, cause, client, playerName);
    if (accepted)
        CPrintToChatAll("%t", "PlayerDisconnected", client);

    if (convarDebug.BoolValue)
    {
        Format(sDebugMessage, sizeof(sDebugMessage), "[AutoPause] %s disconnected (cause %d, accepted %d, pending %d)", steamId, cause, accepted, pendingCount);
        int flags = convarDebug.IntValue;
        if (flags & DEBUG_SM)
            LogMessage("%s", sDebugMessage);
        if (flags & DEBUG_CHAT)
            PrintToChatAll("[AutoPause] %s disconnected (accepted %d, pending %d)", steamId, accepted, pendingCount);
    }
}
