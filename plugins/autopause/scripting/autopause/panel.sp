#if defined _autopause_panel_included
    #endinput
#endif
#define _autopause_panel_included

bool HasPanelAPI()
{
    return GetFeatureStatus(FeatureType_Native, "Pause_SetPanelText") == FeatureStatus_Available
        && GetFeatureStatus(FeatureType_Native, "Pause_ForceWithReason") == FeatureStatus_Available;
}

void CleanPanelName(char[] name)
{
    for (int i; name[i]; i++)
    {
        if ((name[i] & 0xff) < 32)
            name[i] = ' ';
    }
}

void FormatPauseHeader(char[] buffer, int size, const char[] name, int team)
{
    char side[48];
    FormatEx(side, sizeof(side), "%T", team == L4D_TEAM_INFECTED ? "PanelInfected" : "PanelSurvivors", LANG_SERVER);
    FormatEx(buffer, size, "%T", "PanelTrigger", LANG_SERVER, name, side);
}

// Show the next deadline without changing the original trigger of this pause.
int NextPending()
{
    int next = -1;
    for (int i; i < sizeof(pending); i++)
    {
        if (pending[i].steamId[0] && (next == -1 || pending[i].deadline < pending[next].deadline))
            next = i;
    }
    return next;
}

void UpdateRecoveryPanel()
{
    if (!runtime.hasPanel || runtime.providerLost || !recoveryId || !pendingCount || resuming)
        return;

    int i = NextPending();
    if (i == -1)
        return;

    int seconds = RemainingSeconds(i, GetTime());
    char value[MAX_NAME_LENGTH + 24], details[192];
    if (seconds < 0)
        strcopy(value, sizeof(value), pending[i].name);
    else if (pending[i].trigger && pendingCount == 1)
        FormatEx(value, sizeof(value), "%02d:%02d", seconds / 60, seconds % 60);
    else
        FormatEx(value, sizeof(value), "%s · %02d:%02d", pending[i].name, seconds / 60, seconds % 60);

    int length = FormatEx(details, sizeof(details), "%T", pending[i].connected ? "PanelWaitingTeam" : "PanelWaitingPlayer",
        LANG_SERVER, value);
    if (pendingCount > 1)
        FormatEx(details[length], sizeof(details) - length, "\n%T", "PanelPending", LANG_SERVER, pendingCount);
    Pause_SetPanelText(recoveryId, details, seconds >= 0);
}
