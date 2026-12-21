native int BotReleases();

// Entry points used by the full plugin, outside the simulated match callbacks.
public void OnPluginStart()
{
    RM_APL();
    RM_OnModuleStart();
}

public bool OnClientConnect(int client, char[] reject, int length)
{
    return RM_OnClientConnect(client, reject, length);
}

public void OnClientConnected(int client)
{
    RM_OnClientConnected(client);
}

// This fixture shares the module's file scope so private callbacks stay private in production.
public int RunTests()
{
    RM_hFinishing = view_as<ConVar>(14);
    RM_hSbAllBotGame = view_as<ConVar>(13);
    RM_hOriginalBotGame = view_as<ConVar>(15);
    RM_hChangeMap = view_as<ConVar>(10);
    RM_hFwdMatchLoad = view_as<Handle>(1);
    RM_hFwdMatchUnload = view_as<Handle>(2);
    RM_beforeAutoUnload = view_as<Handle>(3);
    RM_unloadedEx = view_as<Handle>(4);
    RM_ready = view_as<Handle>(5);

    if (RM_NativeState(null, 0) != view_as<int>(LGO_Match_Unloaded) || RM_NativeUnload(null, 0)) return 1;
    strcopy(requestedMap, sizeof(requestedMap), "missing");
    if (RM_NativeLoad(null, 2)) return 2;
    strcopy(requestedMap, sizeof(requestedMap), "c9m1_alleys");
    managerAvailable = false;
    if (RM_NativeLoad(null, 2)) return 3;
    managerAvailable = true;
    strcopy(requested, sizeof(requested), "missing");
    if (RM_NativeLoad(null, 2)) return 4;
    strcopy(requested, sizeof(requested), "zm1v1");
    if (!RM_NativeLoad(null, 2) || RM_NativeLoad(null, 2) || RM_state != LGO_Match_Loading) return 5;

    if (L4D2_OnHibernationEnter_Pre() != Plugin_Handled) return 64;
    if (RM_NativeIsReady(null, 0)) return 43;

    // Simulate the instance loaded by Plugin Manager, then its initial map restart.
    RM_bIsPluginsLoaded = true;
    RM_Match_Load();
    if (loadedCalls || frames != 1 || RM_NativeIsReady(null, 0)) return 44;
    RM_NotifyLoaded(RM_revision);
    if (!native_IsMatchModeLoaded(null, 0) || loadedCalls != 1 || RM_state != LGO_Match_Restarting) return 6;
    // Late loading also triggers OnMapStart before the requested restart.
    RM_OnMapStart();
    if (registrations != 1 || queuedMarkers != 1) return 40;
    marker = RM_revision;
    RM_OnConfigsExecuted();
    RM_ProfileExecuted(1);
    RM_NotifyReady(marker);
    if (readyCalls || RM_NativeIsReady(null, 0)) return 7;
    Handle oldRestart = RM_restartTimer;
    RM_OnMapEnd();
    RM_Match_MapRestart_Timer(oldRestart, null);
    if (RM_restartTimer != null) return 8;
    RM_OnMapStart();
    RM_OnConfigsExecuted();
    RM_ProfileExecuted(1);
    RM_NotifyReady(marker);
    if (readyCalls) return 9;
    marker = RM_revision;
    RM_ProfileExecuted(1);
    RM_NotifyReady(marker);
    RM_NotifyReady(marker);
    if (!RM_NativeIsReady(null, 0)) return 45;
    if (L4D2_OnHibernationEnter_Pre() != Plugin_Handled) return 65;
    if (readyCalls != 1 || RM_state != LGO_Match_Ready || loadedCalls != 1) return 10;
    RM_OnMapEnd();
    if (RM_NativeIsReady(null, 0)) return 46;
    RM_OnMapStart();
    marker = RM_revision;
    RM_ProfileExecuted(1);
    RM_NotifyReady(marker);
    if (readyCalls != 1) return 11;
    RM_OnConfigsExecuted();
    RM_NotifyReady(marker);
    if (readyCalls != 2 || frames != 3 || queuedMarkers != 3) return 12;
    if (registrations != 1 || commits != 2) return 41;

    RM_OnClientDisconnect(3); // Bot.
    human = true;
    RM_OnClientDisconnect(1); // Another human remains.
    if (RM_NativeRemaining(null, 0) != -1) return 13;
    human = false;
    RM_OnClientDisconnect(1);
    Handle stale = RM_emptyTimer;
    now = 59.5;
    RM_OnClientDisconnect(1); // A duplicate callback cannot extend the deadline.
    if (RM_NativeRemaining(null, 0) != 1) return 14;
    RM_CancelAutoUnload(); // Reconnect.
    if (RM_NativeRemaining(null, 0) != -1) return 15;
    RM_OnClientDisconnect(1);
    RM_MatchResetTimer(stale);
    if (beforeCalls || RM_NativeRemaining(null, 0) != 60) return 16;
    human = true;
    RM_MatchResetTimer(RM_emptyTimer);
    if (beforeCalls || RM_NativeRemaining(null, 0) != -1) return 17;
    human = false;
    RM_OnClientDisconnect(1);
    defer = true;
    now += 60.0;
    RM_MatchResetTimer(RM_emptyTimer);
    if (beforeCalls != 1 || legacyCalls || RM_NativeRemaining(null, 0) != 5) return 18;
    now += 5.0;
    RM_MatchResetTimer(RM_emptyTimer);
    if (beforeCalls != 2 || RM_NativeRemaining(null, 0) != 2) return 19;
    now += 2.0;
    RM_MatchResetTimer(RM_emptyTimer);
    if (RM_NativeIsReady(null, 0)) return 47;
    if (lastReason != LGO_Unload_Empty || legacyCalls != 1 || reasonCalls != 1 || beforeCalls != 2) return 20;
    if (BotReleases() || !RM_hFinishing.BoolValue || L4D2_OnHibernationEnter_Pre() != Plugin_Handled) return 58;
    // Simulate the first frame after the plugin refresh, even across a map boundary.
    RM_OnMapEnd();
    RM_FinishUnload();
    RM_FinishUnload();
    if (RM_hFinishing.BoolValue || L4D2_OnHibernationEnter_Pre() != Plugin_Continue) return 59;
    if (BotReleases() != 1) return 51;
    if (RM_NativeRemaining(null, 0) != -1 || native_IsMatchModeLoaded(null, 0)) return 21;

    RM_HoldBotGame();
    RM_state = LGO_Match_Ready;
    RM_OnClientDisconnect(1);
    stale = RM_emptyTimer;
    RM_Cmd_ResetMatch(0, 0);
    RM_MatchResetTimer(stale);
    if (lastReason != LGO_Unload_Reset || beforeCalls != 2 || reasonCalls != 2) return 22;
    if (BotReleases() != 1 || !RM_hFinishing.BoolValue) return 60;
    RM_FinishUnload();
    RM_HoldBotGame();
    RM_state = LGO_Match_Ready;
    if (!RM_NativeUnload(null, 0) || RM_NativeUnload(null, 0) || lastReason != LGO_Unload_Native) return 23;
    if (BotReleases() != 2 || !RM_hFinishing.BoolValue) return 61;
    RM_FinishUnload();
    if (BotReleases() != 3) return 52;
    RM_HoldBotGame();
    RM_state = LGO_Match_Ready;
    if (RM_Request("zm1v1", "", true, 0) != MatchRequest_Accepted || lastReason != LGO_Unload_Change) return 24;
    if (deferredChanges != 1) return 67;
    if (legacyCalls != 4 || reasonCalls != 4 || beforeCalls != 2) return 25;
    if (RM_hFinishing.BoolValue || L4D2_OnHibernationEnter_Pre() != Plugin_Handled) return 62;
    RM_FinishUnload();
    if (BotReleases() != 3) return 53;
    RM_HoldBotGame();
    RM_state = LGO_Match_Ready;
    resetInside = true;
    RM_OnClientDisconnect(1);
    now += 60.0;
    RM_MatchResetTimer(RM_emptyTimer);
    if (lastReason != LGO_Unload_Reset || reasonCalls != 5 || RM_emptyTimer != null) return 26;
    // A regular unattended match gets the original 60 seconds.
    RM_HoldBotGame();
    RM_state = LGO_Match_Ready;
    resetInside = false;
    defer = false;
    RM_OnClientDisconnect(1);
    now += 60.0;
    if (RM_NativeRemaining(null, 0) != 0) return 27;
    RM_MatchResetTimer(RM_emptyTimer);
    if (lastReason != LGO_Unload_Empty || reasonCalls != 6 || RM_emptyTimer != null) return 28;

    // Stop deferring early. A map boundary must not restart the grace period.
    RM_HoldBotGame();
    RM_state = LGO_Match_Ready;
    defer = true;
    RM_OnClientDisconnect(1);
    now += 60.0;
    RM_MatchResetTimer(RM_emptyTimer);
    RM_OnMapEnd();
    now += 2.0;
    if (RM_NativeRemaining(null, 0) != 3) return 29;
    defer = false;
    now += 3.0;
    RM_MatchResetTimer(RM_emptyTimer);
    if (reasonCalls != 7 || legacyCalls != 7 || RM_emptyTimer != null) return 30;

    // No completion marker is issued if the map config is missing.
    RM_state = LGO_Match_Configuring;
    RM_bIsPluginsLoaded = true;
    profileExists = false;
    RM_OnMapStart();
    RM_OnConfigsExecuted();
    RM_NotifyReady(RM_revision);
    if (queuedMarkers != 3 || frames != 3 || readyCalls != 2 || RM_state != LGO_Match_Configuring) return 31;
    // With restarts disabled, the first map itself may become ready.
    RM_OnMapEnd();
    RM_state = LGO_Match_Unloaded;
    profileExists = true;
    RM_hDoRestart = view_as<ConVar>(11);
    RM_Match_Load();
    marker = RM_revision;
    if (RM_NativeIsReady(null, 0) || loadedCalls != 1) return 48;
    RM_NotifyLoaded(marker);
    RM_ProfileExecuted(1);
    RM_OnConfigsExecuted();
    RM_NotifyReady(marker);
    if (!RM_NativeIsReady(null, 0) || loadedCalls != 2) return 49;
    if (readyCalls != 3 || RM_restartTimer != null || RM_state != LGO_Match_Ready) return 32;

    // The operator can disable deferral even if a listener would veto.
    RM_maxDefer = view_as<ConVar>(11);
    int calls = beforeCalls;
    defer = true;
    RM_OnClientDisconnect(1);
    now += 60.0;
    RM_MatchResetTimer(RM_emptyTimer);
    if (beforeCalls != calls || reasonCalls != 8 || lastReason != LGO_Unload_Empty) return 33;

    // An explicit reset during the restart window invalidates both pending timers.
    RM_state = LGO_Match_Unloaded;
    RM_bIsPluginsLoaded = true;
    RM_hDoRestart = view_as<ConVar>(12);
    RM_Match_Load();
    oldRestart = RM_restartTimer;
    RM_OnClientDisconnect(1);
    if (oldRestart == null || RM_emptyTimer == null) return 34;
    marker = RM_revision;
    RM_Cmd_ResetMatch(0, 0);
    RM_NotifyLoaded(marker);
    if (loadedCalls != 2 || RM_NativeIsReady(null, 0)) return 50;
    RM_Match_MapRestart_Timer(oldRestart, null);
    if (RM_restartTimer != null || RM_emptyTimer != null || lastReason != LGO_Unload_Reset) return 35;
    if (registrations != 3 || commits != 3) return 42;
    // A failed handoff must allow the empty server to hibernate again.
    RM_FinishUnload();
    int releases = BotReleases();
    RM_state = LGO_Match_Unloaded;
    RM_HoldBotGame();
    RM_ResumeChange("missing");
    if (BotReleases() != releases + 1) return 54;
    managerAvailable = false;
    RM_HoldBotGame();
    RM_ResumeChange("zm1v1");
    if (BotReleases() != releases + 2) return 55;
    RM_HoldBotGame();
    RM_state = LGO_Match_Ready;
    RM_Match_Unload(LGO_Unload_Change);
    if (BotReleases() != releases + 2 || !RM_hFinishing.BoolValue) return 63;
    RM_FinishUnload();
    if (BotReleases() != releases + 3 || RM_state != LGO_Match_Unloaded) return 56;
    managerAvailable = true;
    RM_ResumeChange("zm1v1");
    if (BotReleases() != releases + 3 || RM_state != LGO_Match_Loading) return 57;
    if (deferredChanges != 1 || cancelledChanges != 2) return 66;
    return 0;
}
