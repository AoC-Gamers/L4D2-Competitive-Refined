int sent[19], batchSize;
bool invalidQuery;

QueryCookie CaptureQuery(int client, const char[] name, ConVarQueryFinished callback, any id)
{
    #pragma unused name
    #pragma unused callback
    int rule = ReadRule();
    if (client > humans || client == inKickQueue || rule != sent[client] || id != g_FirstRuleId[client] + rule)
        invalidQuery = true;
    sent[client]++;
    batchSize++;
    return view_as<QueryCookie>(batchSize);
}

bool CheckCycle(int rules)
{
    for (int client = 1; client <= humans; client++) sent[client] = 0;
    for (int step = 0; step < 50; step++) {
        batchSize = 0;
        if (Timer_CheckClients(g_Timer) != Plugin_Continue) return false;
        if (invalidQuery || batchSize < rules * humans / 50 || batchSize > (rules * humans + 49) / 50)
            return false;
    }
    for (int client = 1; client <= humans; client++) {
        if (sent[client] != rules) return false;
    }
    return g_Batch == 0;
}

public int RunTests()
{
    g_Rules = view_as<ArrayList>(1);
    g_cvShowReason = view_as<ConVar>(10);
    g_cvEnabled = view_as<ConVar>(10);
    RestartChecks();
    Handle timer = g_Timer;
    if (!timer || !IsBatchTimer()) return 1;
    if (g_Count != humans || !CheckCycle(59) || !CheckCycle(59)) return 2;
    int oldId = g_FirstRuleId[1];
    g_cvEnabled = view_as<ConVar>(11);
    RestartChecks();
    OnClientPutInServer(1);
    if (g_Timer || g_Count) return 3;
    g_cvEnabled = view_as<ConVar>(10);
    RestartChecks();
    if (Timer_CheckClients(timer) != Plugin_Stop) return 6;
    OnQueryReply(view_as<QueryCookie>(1), 1, ConVarQuery_NotFound, "test", "", oldId);
    if (kicks != 0) return 7;
    OnQueryReply(view_as<QueryCookie>(2), 1, ConVarQuery_NotFound, "test", "", g_FirstRuleId[1]);
    if (kicks != 1 || announcements != 1) return 8;

    // Replacing one player must not move another player's next rule.
    for (int client = 1; client <= humans; client++) sent[client] = 0;
    Timer_CheckClients(g_Timer);
    oldId = g_FirstRuleId[1];
    OnClientDisconnect(1);
    OnClientPutInServer(1);
    OnClientPutInServer(1);
    if (g_Count != humans || g_FirstRuleId[1] == oldId) return 10;
    OnQueryReply(view_as<QueryCookie>(3), 1, ConVarQuery_NotFound, "test", "", oldId);
    if (kicks != 1) return 11;
    inKickQueue = 3;
    Timer_CheckClients(g_Timer);
    if (invalidQuery || sent[3] != 1 || sent[18] != 0) return 12;
    inKickQueue = 0;

    // The last human stops polling without unlocking the active rules.
    for (int client = 1; client <= humans; client++) OnClientDisconnect(client);
    humans = 0;
    if (g_Timer || g_Count) return 13;
    humans = 1;
    OnClientPutInServer(1);
    if (g_Timer == null || !CheckCycle(59)) return 14;

    // A map change invalidates pending replies, even for the same slot.
    oldId = g_FirstRuleId[1];
    OnMapEnd();
    humans = 0;
    OnClientPutInServer(18);
    if (g_Count || g_Timer) return 21;
    humans = 2;
    OnClientPutInServer(1);
    OnClientPutInServer(2);
    OnQueryReply(view_as<QueryCookie>(4), 1, ConVarQuery_NotFound, "test", "", oldId);
    OnQueryReply(view_as<QueryCookie>(5), 1, ConVarQuery_Cancelled, "test", "", g_FirstRuleId[1]);
    if (kicks != 1 || !CheckCycle(59)) return 22;

    // Changing a rule set invalidates replies from the old table.
    oldId = g_FirstRuleId[1];
    int counts[] = {1, 49, 50, 59, 100, 121};
    for (int i = 0; i < sizeof(counts); i++) {
        humans = 16;
        SetRuleCount(counts[i]);
        RestartChecks();
        if (!CheckCycle(counts[i])) return 15 + i;
    }
    OnQueryReply(view_as<QueryCookie>(6), 1, ConVarQuery_NotFound, "test", "", oldId);
    if (kicks != 1 || announcements != 1) return 23;
    SetRuleCount(0);
    RestartChecks();
    if (g_Timer || g_Count) return 24;
    return 0;
}
