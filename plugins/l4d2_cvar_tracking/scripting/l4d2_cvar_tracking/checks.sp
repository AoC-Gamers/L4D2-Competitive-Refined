#define CHECK_INTERVAL 5.0
#define CHECK_BATCHES 50

enum struct ClientRule
{
    char name[64];
    bool hasMin;
    float minimum;
    bool hasMax;
    float maximum;
    bool logOnly;
}

ArrayList g_Rules;
ConVar g_cvEnabled, g_cvShowReason;
int g_PrivateKickUserId[MAXPLAYERS + 1];
Handle g_Timer;
int g_Batch;
int g_Clients[MAXPLAYERS], g_Count;
// Each connection owns a distinct range of callback IDs, even when its slot is reused.
int g_FirstRuleId[MAXPLAYERS + 1], g_NextRuleId = 1;

public void OnClientPutInServer(int client)
{
    if (!g_cvEnabled.BoolValue || !g_Rules.Length || g_FirstRuleId[client] || IsFakeClient(client))
        return;

    g_Clients[g_Count++] = client;
    g_FirstRuleId[client] = g_NextRuleId;
    g_NextRuleId += g_Rules.Length;
    if (!g_Timer)
    {
        g_Batch = 0;
        g_Timer = CreateTimer(CHECK_INTERVAL / CHECK_BATCHES, Timer_CheckClients, _, TIMER_REPEAT);
    }
}

public void OnClientDisconnect(int client)
{
    if (!g_FirstRuleId[client])
        return;

    g_FirstRuleId[client] = 0;
    for (int i = 0; i < g_Count; i++)
    {
        if (g_Clients[i] == client)
        {
            g_Clients[i] = g_Clients[--g_Count];
            break;
        }
    }
    if (!g_Count)
        delete g_Timer;
}

void RestartChecks()
{
    StopChecks();
    if (!g_cvEnabled.BoolValue || !g_Rules.Length)
        return;
    for (int client = 1; client <= MaxClients; client++)
    {
        if (IsClientInGame(client))
            OnClientPutInServer(client);
    }
}

public void OnMapEnd()
{
    StopChecks();
}

void StopChecks()
{
    delete g_Timer;
    while (g_Count > 0)
        g_FirstRuleId[g_Clients[--g_Count]] = 0;
}

Action Timer_CheckClients(Handle timer)
{
    if (timer != g_Timer)
        return Plugin_Stop;

    ClientRule rule;
    int count = g_Rules.Length;
    for (int i = 0; i < g_Count; i++)
    {
        int client = g_Clients[i];
        if (!IsClientInGame(client) || IsClientInKickQueue(client))
            continue;

        // Slot-based staggering keeps each player's schedule stable across roster changes.
        int offset = ((client - 1) * count) % CHECK_BATCHES;
        int start = g_Batch * count + offset;
        int end = (start + count) / CHECK_BATCHES;
        for (int index = start / CHECK_BATCHES; index < end; index++)
        {
            g_Rules.GetArray(index, rule, sizeof(rule));
            QueryClientConVar(client, rule.name, OnQueryReply, g_FirstRuleId[client] + index);
        }
    }
    g_Batch = (g_Batch + 1) % CHECK_BATCHES;
    return Plugin_Continue;
}

void OnQueryReply(QueryCookie cookie, int client, ConVarQueryResult result,
                  const char[] name, const char[] value, any id)
{
    if (client < 1 || client > MaxClients || !g_Timer || !g_FirstRuleId[client])
        return;
    int index = id - g_FirstRuleId[client];
    if (index < 0 || index >= g_Rules.Length || !IsClientInGame(client) || IsClientInKickQueue(client))
        return;

    if (result == ConVarQuery_Cancelled)
        return;
    if (result != ConVarQuery_Okay)
    {
        LogMessage("Kicking %L for unavailable client ConVar %s (result %d)", client, name, result);
        switch (result)
        {
            case ConVarQuery_Protected: KickClient(client, "%T", "KickProtected", client, name);
            case ConVarQuery_NotValid: KickClient(client, "%T", "KickNotConVar", client, name);
            default: KickClient(client, "%T", "KickMissing", client, name);
        }
        AnnounceKick(client, name);
        return;
    }

    ClientRule rule;
    g_Rules.GetArray(index, rule, sizeof(rule));
    float number = StringToFloat(value);
    if ((!rule.hasMin || number >= rule.minimum) && (!rule.hasMax || number <= rule.maximum))
        return;

    char bounds[96];
    FormatBounds(rule, bounds, sizeof(bounds));
    LogMessage("%L has %s=%f%s Action: %s", client, rule.name, number, bounds, rule.logOnly ? "Log" : "Kick");
    if (rule.logOnly)
        return;

    char actual[48], first[48], last[48], expectation[24];
    FormatPlayerValue(number, actual, sizeof(actual));
    FormatPlayerValue(rule.hasMin ? rule.minimum : rule.maximum, first, sizeof(first));
    if (!rule.hasMax)
        strcopy(expectation, sizeof(expectation), "MinimumValue");
    else if (!rule.hasMin)
        strcopy(expectation, sizeof(expectation), "MaximumValue");
    else if (rule.minimum == rule.maximum)
        strcopy(expectation, sizeof(expectation), "ExpectedValue");
    else
    {
        strcopy(expectation, sizeof(expectation), "AllowedRange");
        FormatPlayerValue(rule.maximum, last, sizeof(last));
    }

    KickClient(client, "%T (%T)", "KickForbiddenValue", client, rule.name, actual, expectation, client, first, last);
    AnnounceKick(client, rule.name, actual, expectation, first, last);
}

void AnnounceKick(int client, const char[] name, const char[] actual = "", const char[] expectation = "",
                  const char[] first = "", const char[] last = "")
{
    if (!g_cvShowReason.BoolValue)
    {
        // KickClient queues the kick. Hide the matching engine notice as well.
        g_PrivateKickUserId[client] = GetClientUserId(client);
        return;
    }

    if (actual[0])
        CPrintToChatAll("%t %t", "Tag", "ForbiddenValue", client, name, actual, expectation, first, last);
    else
        CPrintToChatAll("%t %t", "Tag", "UnavailableConVar", client, name);
}

public void OnClientConnected(int client)
{
    g_PrivateKickUserId[client] = 0;
}

public void OnPlayerDisconnect(Event event, const char[] name, bool dontBroadcast)
{
    int userId = event.GetInt("userid");
    if (userId <= 0)
        return;

    // The slot may already be disconnected when the event arrives.
    for (int client = 1; client <= MaxClients; client++)
    {
        if (g_PrivateKickUserId[client] != userId)
            continue;
        g_PrivateKickUserId[client] = 0;
        event.BroadcastDisabled = true;
        return;
    }
}

void FormatPlayerValue(float number, char[] buffer, int length)
{
    int end = FloatToString(number, buffer, length);
    while (end > 0 && buffer[end - 1] == '0')
        end--;
    if (end > 0 && buffer[end - 1] == '.')
        end--;
    if (end == 2 && buffer[0] == '-' && buffer[1] == '0')
    {
        buffer[0] = '0';
        end = 1;
    }
    buffer[end] = 0;
}

void FormatBounds(const ClientRule rule, char[] buffer, int length)
{
    int used;
    buffer[0] = 0;
    if (rule.hasMin)
        used = FormatEx(buffer, length, " Min: %f", rule.minimum);
    if (rule.hasMax)
        FormatEx(buffer[used], length - used, " Max: %f", rule.maximum);
}
