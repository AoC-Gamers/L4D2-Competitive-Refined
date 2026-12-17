# L4D2 Auto-pause

Pause after a player crashes and restore the infected spawn timer when the player returns.

Build with `make deps-smx` and `make build-smx` from the repository root. The server ZIP installs `addons/sourcemod/plugins/optional/autopause.smx` under `competitive/`.

Required providers declared by the SMX include `left4dhooks.smx`, `sdkhooks.ext`, `sdktools.ext`.

Optional providers declared by the SMX include `pause.smx`, `readyup.smx`.

The package includes [translations](translations/).

[Changelog](CHANGELOG.md)

## Standalone policy

With `autopause_enable 1`, timeouts and missing Steam logons can pause the game outside ReadyUp and round end. Bots, spectators and dead survivors cannot start a recovery.

| Settings | Behaviour |
| --- | --- |
| `autopause_force 0` | Request a player pause with the usual limits and team-ready controls. |
| `autopause_force 1`, `autopause_forceunpause 0` | Request the existing server pause with manual resume. |
| Both settings enabled | Acquire a Pause 6.12.0 owned pause and wait for all affected players to return to their original teams. There is no standalone deadline. |

Only owned pauses support automatic resume. An admin can take over or resume at any time. Disabling AutoPause ends its own recovery.

## Managed recovery

Version 2.6.1 provides [autopause.inc](scripting/include/autopause.inc). Load [Pause 6.12.0](../pause/README.md) and AutoPause in the desired profile. The manager can subscribe to the library without a hard dependency by including it with `REQUIRE_PLUGIN` undefined and tracking library availability.

1. One plugin calls `AutoPause_SetManagedMode(true)` after both libraries are available. While registered, it decides which eligible disconnects to handle. The enable switch and ReadyUp checks still apply.
2. In `AutoPause_OnPlayerDisconnected_Pre`, check the SteamID64, original team and reason. Call `AutoPause_RequestPause(steamId64, seconds)` synchronously for a selected player and return `Plugin_Continue`. The allowed range is 1 to 86400 seconds. Skipping the request ignores this disconnect. Any listener returning `Plugin_Handled` or higher vetoes it. A successful request only queues the decision.
3. Wait for `AutoPause_OnRecoveryStarted` for each accepted player. The players share one pause and keep separate wall-clock deadlines. A repeated disconnect cannot extend an existing deadline. Use the pending count, player, reason and remaining-time queries in the include to render status.
4. `AutoPause_OnPlayerReconnected` reports an authenticated client in game. `AutoPause_OnPlayerRestored` requires the original team. A spectator or wrong-team return keeps the player pending. A late return triggers `AutoPause_OnRecoveryExpired` even if the timer has yet to run.
5. The last restoration or expiration starts the Pause countdown. `AutoPause_RequestResume()` lets the manager end all waits early. A fresh disconnect during countdown can extend the shared pause. `AutoPause_OnRecoveryFinished` reports the final reason once. An admin takeover or provider loss ends tracking without releasing an external pause.
6. Call `AutoPause_SetManagedMode(false)` when the session ends. Manager unload also restores standalone policy. If Pause disappears, the manager stays registered and recovery stays unavailable until Pause returns. Reloading AutoPause requires registering again.

AutoPause leaves roster checks, abandonment and match results to the manager. An expiration by itself has no match result.

## Recovery panel

Pause 6.12.0 displays the name and team captured at disconnect and a single reconnection countdown for timed waits. Disconnect classifications are unverified signals available to the manager through the pre-forward and AutoPause_GetDisconnectReason. Only the server debug log includes the cause. The original trigger stays visible while other players are pending. The status line tracks the next deadline, switching from reconnecting to waiting for the team after authentication. Standalone waits have no deadline. The engine may emit the team event before changing the entity, so AutoPause resolves the user ID again on the next frame and verifies the actual team before reporting restoration. The manager remains responsible for assigning the correct team.

## Verification

Run `make deps` and `python3 -m unittest discover -s tests -p test_pause.py` on Linux x86-64. The virtual machine simulates Pause, time and forward delivery. A live test still needs two authenticated clients, an infected spawn timer, a spectator-to-team return, a timeout and an admin override. The fixtures under `tests/pause/` are excluded from the server package.

## Credits and source code

Darkid, Griffin, StarterX4, Forgetest, J. Imported from [SirPlease and contributors at revision 85139a24](https://github.com/SirPlease/L4D2-Competitive-Rework/blob/85139a242fafc913add3862c7066880b0ed9b991/addons/sourcemod/scripting/autopause.sp).

Lechuga and AoC-Gamers contributed the [AoC adaptation at revision 0c38a0de](https://github.com/AoC-Gamers/L4D2-Competitive-Rework-Override/blob/0c38a0de748389822988fa20d13ff1f65e3e7fdc/addons/sourcemod/scripting/autopause.sp).

## Licenses and notices

The plugin header specifies GPLv3 or later. See the [GPLv3 text](LICENSE). Preserve all individual file notices.
