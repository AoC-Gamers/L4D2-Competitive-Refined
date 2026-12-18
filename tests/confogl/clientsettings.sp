public void OnPluginStart() { CLS_OnModuleStart(); }

int sent[19], batchSize;
bool invalidQuery;

QueryCookie CaptureQuery(int client, const char[] name, ConVarQueryFinished callback, any id)
{
    #pragma unused name
    #pragma unused callback
    int rule = ReadRule();
    if (client > humans || client == inKickQueue || rule != sent[client] || id != FirstRuleId[client] + rule)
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
        if (_CheckClientSettings_Timer(ClientSettingsCheckTimer) != Plugin_Continue) return false;
        if (invalidQuery || batchSize < rules * humans / 50 || batchSize > (rules * humans + 49) / 50)
            return false;
    }
    for (int client = 1; client <= humans; client++) {
        if (sent[client] != rules) return false;
    }
    return CheckBatch == 0;
}

public int RunTests()
{
    ClientSettingsArray = view_as<ArrayList>(1);
    ClientSettingNames = view_as<StringMap>(2);
    CLS_BeginMatch();
    _StartClientChecking_Cmd(0);
    _StartClientChecking_Cmd(0);
    if (commands != 1 || frames != 1 || ClientSettingsCheckTimer != null) return 1;

    // A reset followed by a new match invalidates the pending frame.
    int previous = SettingsRevision;
    CLS_EndMatch();
    CLS_BeginMatch();
    _StartClientChecking_Cmd(0);
    StartClientChecks(previous);
    if (!StartPending || ClientSettingsCheckTimer != null) return 2;
    StartClientChecks(SettingsRevision);
    Handle timer = ClientSettingsCheckTimer;
    if (timer == null || !IsBatchTimer() || StartPending || frames != 2) return 3;
    _StartClientChecking_Cmd(0);
    _ResetTracking_Cmd(0);
    if (ClientSettingsCheckTimer != timer || frames != 2) return 4;

    if (CheckedCount != humans || !CheckCycle(59) || !CheckCycle(59)) return 9;
    int oldId = FirstRuleId[1];
    CLS_EndMatch();
    if (ClientSettingsCheckTimer != null) return 5;
    CLS_BeginMatch();
    _StartClientChecking_Cmd(0);
    StartClientChecks(SettingsRevision);
    if (_CheckClientSettings_Timer(timer) != Plugin_Stop) return 6;
    _EnforceCliSettings_QueryReply(view_as<QueryCookie>(1), 1, ConVarQuery_NotFound, "test", "", oldId);
    if (kicks != 0) return 7;
    _EnforceCliSettings_QueryReply(view_as<QueryCookie>(2), 1, ConVarQuery_NotFound, "test", "", FirstRuleId[1]);
    if (kicks != 1) return 8;

    // Replacing one player must not move another player's next rule.
    for (int client = 1; client <= humans; client++) sent[client] = 0;
    _CheckClientSettings_Timer(ClientSettingsCheckTimer);
    oldId = FirstRuleId[1];
    CLS_OnClientDisconnect(1);
    CLS_OnClientPutInServer(1);
    CLS_OnClientPutInServer(1);
    if (CheckedCount != humans || FirstRuleId[1] == oldId) return 10;
    _EnforceCliSettings_QueryReply(view_as<QueryCookie>(3), 1, ConVarQuery_NotFound, "test", "", oldId);
    if (kicks != 1) return 11;
    inKickQueue = 3;
    _CheckClientSettings_Timer(ClientSettingsCheckTimer);
    if (invalidQuery || sent[3] != 1 || sent[18] != 0) return 12;
    inKickQueue = 0;

    // The last human stops polling without unlocking the active rules.
    for (int client = 1; client <= humans; client++) CLS_OnClientDisconnect(client);
    humans = 0;
    _ResetTracking_Cmd(0);
    _StartClientChecking_Cmd(0);
    if (ClientSettingsCheckTimer != null || ActiveRules != 59 || StartPending) return 13;
    humans = 1;
    CLS_OnClientPutInServer(1);
    if (ClientSettingsCheckTimer == null || !CheckCycle(59)) return 14;

    // Starting empty also retains the rules. A bot cannot start the timer.
    humans = 0;
    CLS_BeginMatch();
    _StartClientChecking_Cmd(0);
    StartClientChecks(SettingsRevision);
    CLS_OnClientPutInServer(18);
    if (CheckedCount || ClientSettingsCheckTimer != null || ActiveRules != 59) return 21;
    humans = 2;
    CLS_OnClientPutInServer(1);
    CLS_OnClientPutInServer(2);
    if (!CheckCycle(59)) return 22;

    // Custom profiles with short, exact and multi-rule batches.
    int counts[] = {1, 49, 50, 59, 100, 121};
    for (int i = 0; i < sizeof(counts); i++) {
        CLS_BeginMatch();
        humans = 16;
        SetRuleCount(counts[i]);
        _StartClientChecking_Cmd(0);
        StartClientChecks(SettingsRevision);
        if (!CheckCycle(counts[i])) return 15 + i;
    }
    CLS_EndMatch();
    return 0;
}
