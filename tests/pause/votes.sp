#pragma semicolon 1
#pragma newdecls required
#include <sourcemod>
#include <colors>

#if !defined TEST_ANNOYANCE
int messages;
void RecordMessage(int client, const char[] format, any ...)
{
    if (client == 1 && format[0])
        messages++;
}
#define CPrintToChat RecordMessage
#endif

#if defined TEST_PAUSE
#include "pause.sp"

public int RunTests()
{
    if (CallVoteCore_OnRequest_Pre(Kick) != Plugin_Continue) return 1;
    listened = true;
    if (CallVoteCore_OnRequest_Pre(ChangeMission) != Plugin_Continue) return 2;
    if (CallVoteCore_OnRequest_Pre(Kick) != Plugin_Handled || messages != 1) return 3;
    SpecTimer[1] = view_as<Handle>(1);
    if (CallVoteCore_OnRequest_Pre(ReturnToLobby) != Plugin_Handled || messages != 2) return 4;
    listened = false;
    if (CallVoteCore_OnRequest_Pre(Kick) != Plugin_Continue) return 5;
    return 0;
}
#elseif defined TEST_BLOCK
#include "blocktrolls.sp"

public int RunTests()
{
    OnMapStart();
    if (CallVoteCore_OnRequest_Pre(Kick) != Plugin_Handled || messages != 1) return 1;
    if (Vote_Listener(1, "vote", 1) != Plugin_Handled || messages != 2) return 2;
    EnableCallvoteTimer(null);
    if (CallVoteCore_OnRequest_Pre(Kick) != Plugin_Continue) return 3;
    if (Vote_Listener(1, "vote", 1) != Plugin_Continue) return 4;
    return 0;
}
#else
#include "annoyance_exploit_fixes.sp"

public int RunTests()
{
    if (CallVoteCore_OnRequest_Pre(ReturnToLobby) != Plugin_Continue) return 1;
    OnCedapugStarted();
    if (CallVoteCore_OnRequest_Pre(ReturnToLobby) != Plugin_Handled) return 2;
    if (CallVoteCore_OnRequest_Pre(ChangeMission) != Plugin_Handled) return 3;
    if (CallVoteCore_OnRequest_Pre(Kick) != Plugin_Continue) return 4;
    OnCedapugEnded();
    if (CallVoteCore_OnRequest_Pre(ChangeMission) != Plugin_Continue) return 5;
    return 0;
}
#endif
