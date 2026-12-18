#pragma semicolon 1
#pragma newdecls required
#if defined TEST_MELEE
#include <MeleeInTheSafeRoom.sp>
#else
#include <readyup.sp>
#endif

native void SetTransition(int handoff, LGO_MatchState state);
native int PrecacheCalls();

public int RunTests()
{
    // The consumer loads before the new provider during a profile change.
#if defined TEST_MELEE
    g_Runtime.lateLoad = true;
#endif
    SetTransition(1, LGO_Match_Unloaded);
    OnMapStart();
    OnConfigsExecuted();
    if (PrecacheCalls() != 0) return 1;
    OnLibraryAdded("confogl");
    SetTransition(0, LGO_Match_Restarting);
    OnConfigsExecuted();
    if (PrecacheCalls() != 0) return 2;

    // Normal map start keeps the Scout available for early conversion.
    SetTransition(0, LGO_Match_Configuring);
    OnMapStart();
    OnConfigsExecuted();
#if defined TEST_MELEE
    if (!PrecacheCalls()) return 3;
#else
    if (PrecacheCalls()) return 3;
#endif
    SetTransition(0, LGO_Match_Ready);
    LGO_OnMatchModeReady("nextmod");
    int once = PrecacheCalls();
    if (!once) return 4;
    OnConfigsExecuted();
    LGO_OnMatchModeReady("nextmod");
    if (PrecacheCalls() != once) return 5;

    // Late load after the ready event, then a standalone map.
#if defined TEST_MELEE
    g_Runtime.lateLoad = true;
#endif
    OnMapStart();
    OnConfigsExecuted();
    if (PrecacheCalls() != 2 * once) return 6;
    OnLibraryRemoved("confogl");
    SetTransition(-1, LGO_Match_Unloaded);
#if defined TEST_MELEE
    g_Runtime.lateLoad = true;
#endif
    OnMapStart();
    OnConfigsExecuted();
    if (PrecacheCalls() != 3 * once) return 7;

    // A mode without an initial restart becomes ready on the same map.
#if defined TEST_MELEE
    g_Runtime.lateLoad = true;
#endif
    OnLibraryAdded("confogl");
    SetTransition(0, LGO_Match_Configuring);
    OnMapStart();
    OnConfigsExecuted();
    if (PrecacheCalls() != 3 * once) return 8;
    SetTransition(0, LGO_Match_Ready);
    LGO_OnMatchModeReady("nextmod");
    if (PrecacheCalls() != 4 * once) return 9;
    return 0;
}
