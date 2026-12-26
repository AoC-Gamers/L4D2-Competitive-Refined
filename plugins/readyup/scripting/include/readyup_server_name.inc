#if defined _readyup_server_name_included
    #endinput
#endif
#define _readyup_server_name_included

// The selector contains a ConVar name, never the text to display.
static bool ReadPanelNameSource(const char[] source, char[] name, int size)
{
    if (!source[0])
        return false;

    ConVar cvar = FindConVar(source);
    if (cvar == null || (cvar.Flags & (FCVAR_PROTECTED | FCVAR_NEVER_AS_STRING)))
        return false;

    cvar.GetString(name, size);
    TrimString(name);
    // AoC Server Namer publishes this placeholder until its first update.
    return name[0] != 0 && !(StrEqual(source, "sm_sn_main", false) && StrEqual(name, "Hostname"));
}

/**
 * Resolve once per panel refresh, outside the recipient loop. A profile or
 * name provider can load after the panel opens. Pause also runs without ReadyUp.
 *
 * @param selector        ConVar naming the preferred source, or null for the default lookup.
 * @param name            Receives the server name, or an empty string if unavailable.
 * @param size            Output buffer size, including the null terminator.
 */
stock void ReadyUp_GetPanelServerName(ConVar selector, char[] name, int size)
{
    char source[128];
    if (selector != null)
    {
        selector.GetString(source, sizeof(source));
        TrimString(source);
        if (ReadPanelNameSource(source, name, size))
            return;
    }

    if ((selector == null || StrEqual(source, "sn_main_name", false))
        && ReadPanelNameSource("sm_sn_main", name, size))
        return;

    if (!ReadPanelNameSource("hostname", name, size))
        name[0] = '\0';
}
