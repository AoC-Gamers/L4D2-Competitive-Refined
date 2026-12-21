#pragma semicolon 1
#pragma newdecls required
#include <callvote_stock>

public int RunTests()
{
    if (GetVoteFlag(ChangeDifficulty) != VOTE_CHANGEDIFFICULTY) return 1;
    if (GetVoteFlag(RestartGame) != VOTE_RESTARTGAME) return 2;
    if (GetVoteFlag(Kick) != VOTE_KICK) return 3;
    if (GetVoteFlag(ChangeMission) != VOTE_CHANGEMISSION) return 4;
    if (GetVoteFlag(ReturnToLobby) != VOTE_RETURNTOLOBBY) return 5;
    if (GetVoteFlag(ChangeChapter) != VOTE_CHANGECHAPTER) return 6;
    if (GetVoteFlag(ChangeAllTalk) != VOTE_CHANGEALLTALK) return 7;
    if (GetVoteFlag(view_as<TypeVotes>(-1)) != VOTE_NONE) return 8;
    if (GetVoteFlag(TypeVotes_Size) != VOTE_NONE) return 9;
    if (GetVoteFlag(view_as<TypeVotes>(32)) != VOTE_NONE) return 10;

    // These values are part of saved server configurations.
    CVLogDebugMask masks[] = {
        CVLogMask_None, CVLogMask_Core, CVLogMask_SQL, CVLogMask_Cache,
        CVLogMask_Commands, CVLogMask_Localization, CVLogMask_All
    };
    int expected[] = {0, 1, 2, 4, 8, 128, 255};
    for (int i = 0; i < sizeof(masks); i++)
        if (view_as<int>(masks[i]) != expected[i]) return 11 + i;
    return 0;
}
