native void SetPlayer(int client, int team, int flags, int victim = -1, float speed = 1.0);
native void Settings(bool enabled, float factor, bool ready);
native int Writes();

float Move(int client, int buttons = 0)
{
    float vector[3];
    int mouse[2];
    OnPlayerRunCmdPost(client, buttons, 0, vector, vector, 0, 0, 0, 0, 0, mouse);
    return GetEntPropFloat(client, Prop_Send, MOVEMENT);
}

public int RunTests()
{
    Settings(true, 0.9, false);
    OnPluginStart();
    OnConfigsExecuted();
    SetPlayer(1, 2, FL_INWATER);
    if (Move(1) != 1.0) return 1;
    LGO_OnMatchModeReady("pmelite");
    if (Move(1) != 0.9 || Move(1) != 0.9 || Writes() != 1) return 2;

    SetPlayer(2, 2, FL_INWATER);
    SetPlayer(3, 3, 0, 1);
    SetPlayer(4, 3, 0, 2);
    if (Move(3) != 0.9 || Move(4) != 0.9) return 3;
    SetPlayer(1, 2, 0, -1, 0.9);
    if (Move(1, IN_JUMP) != 0.9 || Move(3) != 1.0 || Move(4) != 0.9) return 4;
    SetPlayer(1, 2, FL_DUCKING, -1, 0.9);
    if (Move(1) != 1.0) return 5;
    SetPlayer(4, 3, 0, -1, 0.9);
    if (Move(4) != 1.0) return 6;

    SetPlayer(1, 2, FL_INWATER, -1, 0.5);
    if (Move(1) != 0.45) return 7;
    Settings(false, 0.9, true);
    OnSettingChanged(g_cvEnabled, "1", "0");
    if (Move(1) != 0.5) return 8;
    Settings(true, 0.8, true);
    OnSettingChanged(g_cvEnabled, "0", "1");
    if (Move(1) != 0.4) return 9;
    SetPlayer(1, 2, 0, -1, 0.7);
    if (Move(1) != 0.7) return 10;

    if (Move(2) != 0.8) return 11;
    OnClientDisconnect(2);
    SetPlayer(2, 1, 0);
    if (Move(2) != 1.0) return 12;
    SetPlayer(2, 2, FL_INWATER);
    if (Move(2) != 0.8) return 13;
    LGO_OnMatchModeUnloaded();
    if (Move(2) != 1.0) return 14;
    OnConfigsExecuted();
    if (Move(2) != 0.8) return 15;
    OnMapEnd();
    if (Move(2) != 1.0) return 16;
    LGO_OnMatchModeReady("deadman");
    if (Move(2) != 0.8) return 17;
    OnPluginEnd();
    if (Move(2) != 1.0) return 18;
    return 0;
}
