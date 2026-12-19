# Confogl changelog

## 3.4.0 — 2026-12-19

- Add `confogl_match_automap` to select the initial map for automatic restarts. The default keeps the current map.
- Expose `LGO_GetAutoLoadConfig`, `LGO_SetAutoLoadConfig`, `LGO_GetAutoLoadMap` and `LGO_SetAutoLoadMap` for runtime selection without starting a match.

## 3.3.0 — 2026-12-19

- Add `confogl_match_autoload_kick`, enabled by default. Set it to `0` to allow new connections and keep players who are still joining during automatic match restarts.

## 3.2.0 — 2026-12-19

- Start the autoload grace period with the first fully connected human. Other connections no longer extend it.
- For automatic map restarts, reject new human connections and disconnect players still loading when the profile starts. Keep fully connected players and reopen admission on map change.
- Install `translations/confoglcompmod.phrases.txt` for the localized retry message.

## 3.1.1 — 2026-12-19

- Start the optional autoload countdown on a human `player_connect_full` event. Wait three seconds after the last such event and check for pending connections and map configuration before replacing plugins.
- Cancel the pending load when the last human leaves, the map ends or a manual load starts. Keep the existing match restart delay and default autoload setting.

## 3.1.0 — 2026-12-19

- Move client checks to [L4D2 CVar Tracking](../l4d2_cvar_tracking/README.md). Confogl continues to manage server ConVars.
- Remove `exec cvar_tracking.cfg`, `confogl_trackclientcvar`, `confogl_resetclientcvars` and `confogl_startclientchecking` from custom CFGs. Migrate changes to `addons/sourcemod/data/cvar_tracking.txt` before retiring the old CFG.
- Replace `confogl_clientsettings` with the administrator command `sm_cvar_tracking_list`. The old command is no longer registered.

## 3.0.0 — 2026-12-18

This release replaces 2.6.1. Update Confogl, its include, dependent plugins and profile CFGs together.

### Breaking changes and migration

- Move MapInfo to [L4D2Lib](../l4d2lib/scripting/include/l4d2lib.inc). Load L4D2Lib in each match profile and rebuild consumers of the six removed MapInfo natives. Use its admin commands for saferoom data, Tank settings and item overrides. Merge local `configs/confogl/mapinfo.txt` changes into `configs/l4d2lib/mapinfo.txt`. Keep profile overrides in `cfg/cfgogl/<profile>/mapinfo.txt`.
- Remove internal ScoreMod, its health and bonus commands, `LGO_IsScoremodEnabled`, `LGO_GetScoremodBonus` and `LGO_GetHealthScore`. Remove `confogl_SM_*` from custom profiles. The 25 competitive profiles use [Scoremod+](../l4d2_hybrid_scoremod/scripting/include/l4d2_hybrid_scoremod.inc) for scoring. The minimal `refined` profile uses game scoring.
- Remove PasswordSystem, including password commands, queries and logging. Configure server access separately before upgrading and remove `confogl_password` and `confogl_password_reloaded` from local CFGs.
- Move the water penalty to [L4D2 Water Slowdown](../l4d2_water_slowdown/README.md). Load the optional plugin after Confogl in profiles that use it and remove water settings from other profiles.
- Retire the disabled GhostWarp, UnprohibitBosses, EntityRemover and WeaponCustomization modules and stop shipping `configs/confogl/entityremove.txt`. Bundled profiles retain their external plugins.

### Match lifecycle and public API

- Add match state, load, unload and countdown natives. Validate profile and map requests before changing the selection. Preserve the profile name during plugin replacement and discard pending work on map change or unload.
- Dispatch `LGO_OnMatchModeLoaded` on the next frame so consumers can call natives. Use `LGO_OnMatchModeReady` for configured maps and `LGO_IsMatchReady()` for late loads. Rebuild optional consumers with the documented `LGO_CanInitializeMap(hasConfogl)` helper to distinguish plugin replacement from standalone operation.
- Distinguish empty-server, reset, profile change and native unloads. Keep one empty-server timer and cancel it when a human reconnects. The pre-unload forward allows bounded deferral. Set `confogl_match_max_deferral` to zero to disable it.

### Configuration and empty servers

- Start server and client ConVar tracking once per match. Remove explicit tracking starts and resets from profile CFGs. Index registered and pending server rules, retain original values across maps, ignore self-generated changes and preserve the command when paging through differences.
- Start client checks on the next frame after nested CFGs. Spread queries across each five-second cycle, suspend checks on empty servers and discard replies for retired rules or reused slots. Stop the timer before unload notifications.
- Keep `sb_all_bot_game` active across profile changes. Release it after the final plugin refresh or if a switch fails. Use the optional Hibernation Manager pre-entry veto to protect the unload sequence on Linux. Standalone and Windows installations can run without the extension.
