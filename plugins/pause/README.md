# Pause plugin

Pauses the match and prevents special infected from spawning during the pause.

Build with `make deps-smx` and `make build-smx` from the repository root. The server ZIP installs `addons/sourcemod/plugins/optional/pause.smx` under `competitive/`.

Player commands include `sm_hide`, `sm_nr`, `sm_pause`, `sm_r`, `sm_ready`, `sm_s`, `sm_show`, `sm_spec`, `sm_spectate`, `sm_toggleready`, `sm_unpause`, `sm_unready`.

Admin commands include `sm_forcepause`, `sm_forcestart`, `sm_forceunpause`, `sm_fs`.

Public API files include [pause.inc](scripting/include/pause.inc).

Required providers declared by the SMX include `builtinvotes.ext`, `sdktools.ext`.

Optional providers declared by the SMX include `readyup.smx`.

The package includes [translations](translations/).

[Changelog](CHANGELOG.md)

## Plugin-owned pauses

Version 6.12.2 keeps `IsInPause`, `OnPause` and `OnUnpause`. The library reports only pauses that it controls.

1. Call `Pause_Acquire(reason)` with a short, nonempty panel label. Zero means the request was refused. A live human must be in game. ReadyUp, round end, an existing pause or a pending player pause can block acquisition.
2. Store the returned ID. `Pause_IsOwner(id)` checks both the ID and the calling plugin. `Pause_GetType()` distinguishes player, admin, plugin and inactive states.
3. Call `Pause_Release(id)` to start the configured countdown. A second release fails. The owner can acquire again during that countdown to keep the same pause and ID.
4. Discard the ID on `Pause_OnOwnershipLost(id, reason)`. A forced pause can transfer control to an admin without another `OnPause`. A forced resume invalidates the ID before play resumes. Only `OnUnpause` reports a live resume. Map and round resets invalidate the ID without a live resume.

Player ready commands cannot release an owned pause. If the owner unloads, Pause invalidates its ID and starts the countdown. An administrator can still take over.

## Panel

Manual pauses and AutoPause share the [ReadyUp panel name settings](../readyup/README.md#panel-server-name). Use `l4d_ready_server_cvar "sm_sn_main"` in the match configuration for AoC Server Namer. When the selector is absent, Pause can read `sm_sn_main` directly and falls back to `hostname`. ReadyUp remains optional.

The header uses the first positive limit from `mv_maxplayers`, `sv_maxplayers` and `GetMaxHumanPlayers()`. If all are unavailable it shows only the player count. An active ReadyUp configuration appears when available. The panel yields to vote participants and normal or external menus.

The owner may update up to 191 bytes of status through `Pause_SetPanelText(id, text)`. When the owner supplies a countdown, it passes true as the third argument to hide elapsed time. Untimed pauses retain elapsed time. The label survives the countdown and the details clear when release begins. For a server pause with team-ready controls, `Pause_ForceWithReason(label)` records the label without taking ownership. Both operations reject conflicting pauses.

## Verification

Run `make deps` and `python3 -m unittest discover -s tests -p test_pause.py` on Linux x86-64. The tests execute compiled SourcePawn with simulated game calls and compile both required and optional consumers. On a test server, check the panel, admin takeover during countdown, owner unload and the actual engine pause state.

Use the Core request target while pause listeners are active. Preserve the spectator transition timer and SourceMod admin targeting rules. Load [Core](../callvote_core/README.md) and [Manager](../callvote_manager/README.md) first.

## Credits and source code

CanadaRox, Sir, Forgetest, A1m\`. Imported from [SirPlease and contributors at revision 85139a24](https://github.com/SirPlease/L4D2-Competitive-Rework/blob/85139a242fafc913add3862c7066880b0ed9b991/addons/sourcemod/scripting/pause.sp).

## Licenses and notices

The plugin header specifies GPLv3 or later. See the [GPLv3 text](LICENSE). Preserve all individual file notices.
