#if defined _pause_panel_included
    #endinput
#endif
#define _pause_panel_included

int ResolvePanelLimit(int matchLimit, int serverLimit, int humanLimit)
{
    if (matchLimit > 0)
        return matchLimit;
    return serverLimit > 0 ? serverLimit : humanLimit;
}

bool CanDisplayPanel(MenuSource menu, int voteTeam, int clientTeam)
{
    return menu != MenuSource_External && menu != MenuSource_Normal
        && voteTeam != -1 && (voteTeam == 0 || voteTeam != clientTeam);
}

void DrawPauseHeader(Panel panel, int client)
{
    ConVar matchLimit = FindConVar("mv_maxplayers");
    ConVar serverLimit = FindConVar("sv_maxplayers");
    int limit = ResolvePanelLimit(matchLimit != null ? matchLimit.IntValue : -1,
        serverLimit != null ? serverLimit.IntValue : -1, GetMaxHumanPlayers());

    char info[384], hostname[192];
    ReadyUp_GetPanelServerName(FindConVar("l4d_ready_server_cvar"), hostname, sizeof(hostname));
    if (limit > 0)
        FormatEx(info, sizeof(info), "%T", "PanelSlots", client, hostname, GetSeriousClientCount(), limit);
    else
        FormatEx(info, sizeof(info), "%T", "PanelPlayers", client, hostname, GetSeriousClientCount());
    panel.DrawText(info);

    ConVar config = readyUpIsAvailable ? FindConVar("l4d_ready_cfg_name") : null;
    if (config != null)
    {
        char name[64];
        config.GetString(name, sizeof(name));
        if (name[0])
        {
            FormatEx(info, sizeof(info), "%T", "PanelConfig", client, name);
            panel.DrawText(info);
        }
    }
}

void DrawPauseInitiator(Panel panel, int client)
{
    if (pauseReason[0])
    {
        panel.DrawText(pauseReason);
        return;
    }

    char name[MAX_NAME_LENGTH], info[192];
    int initiator = GetClientOfUserId(initiatorId);
    if (initiator > 0)
        GetClientName(initiator, name, sizeof(name));
    if (!name[0])
        strcopy(name, sizeof(name), initiatorName);

    if (!adminPause)
    {
        char side[64];
        GetPauseTeamLabel(client, pauseTeam, side, sizeof(side));
        FormatEx(info, sizeof(info), "%T", "InitiatorPause", client, name, side);
    }
    else if (initiatorId)
        FormatEx(info, sizeof(info), "%T", "ForcePauseAdmin", client, name);
    else
        FormatEx(info, sizeof(info), "%T", "PanelServerPause", client);
    panel.DrawText(info);
}
