# Confogl changelog

## 3.1.10 — 2026-12-26

- Polish configuration prompts in European Portuguese and Traditional Chinese. Install the updated phrase files with the plugin.

## 3.1.9 — 2026-12-26

- Add 27 languages for all 16 phrases. Install the updated `translations/` directory to cover all 33 SourceMod language codes.

## 3.1.8 — 2026-12-26

- Clarify messages about match loading, map changes and reconnect instructions. Install the updated Simplified Chinese, Brazilian Portuguese, Japanese and Korean phrase files with the plugin.

## 3.1.7 — 2026-12-26

- Revise the Spanish wording for match loading, map changes and reconnect instructions. Install the updated Spanish phrase file with the plugin.

## 3.1.6 — 2026-12-26

- Complete the Simplified Chinese, Japanese, Korean and Brazilian Portuguese translations. Install the full translations directory with the plugin.

## 3.1.5 — 2026-12-26

- Localize match transitions, lobby and CVar command replies. Install the base and Spanish phrase files with the plugin.

## 3.1.4 — 2026-12-26

- Move Spanish, Chinese and Portuguese messages to `translations/es/`, `translations/chi/` and `translations/pt/`. Install the language folders with the English base file.

## 3.1.3 — 2026-12-26

- Define `CONFOGL_LIBRARY_ONLY` before including `confogl.inc` to import only `CONFOGL_LIBRARY`. SourcePawn 1.12 reads the header once, so consumers that need the full API must omit this flag on the first include.
- Use `L4D2LIB_LIBRARY` to detect MapInfo and `PLUGIN_MANAGER_LIBRARY` when deferring or resuming ConVar restoration during a profile change.

## 3.1.2 — 2026-12-19

- Save the server's original `sb_all_bot_game` before loading plugins. Keep it across profile changes and restore it after the final refresh or a failed switch.
- Track the bundled profiles' match CFG names, lobby reservation setting and restart setting through `confogl_addcvar`.

## 3.1.1 — 2026-12-19

- Switch directly between match profiles without reloading the idle plugin set in between. Keep the existing off CFGs. Final unloads still refresh SourceMod so the server returns to its normal plugin set.

## 3.1.0 — 2026-12-19

### ConVar tracking

- Carry original server values across profile changes with [Plugin Manager 1.1.0](../plugin_manager/CHANGELOG.md). Restore dropped settings when the new profile registers its rules and restore shared settings on final unload. Process `mp_gamemode` before other rules. Update both plugins and remove any direct ReadyUp title reset from custom off CFGs.
- Move client checks to [L4D2 CVar Tracking](../l4d2_cvar_tracking/README.md). Migrate custom rules from `cfg/cvar_tracking.cfg` to `addons/sourcemod/data/cvar_tracking.txt` and use `sm_cvar_tracking_list` in place of `confogl_clientsettings`.
- Remove `exec cvar_tracking.cfg`, `confogl_trackclientcvar`, `confogl_resetclientcvars` and `confogl_startclientchecking` from custom profiles.
- Apply or restore tracked server ConVars only when their values differ from the target. This prevents an unchanged `mp_gamemode` from resetting gameplay settings on map changes.

### Automatic match loading

- Start the three-second countdown when the first human finishes connecting. Later arrivals do not reset it. Wait for map configuration and cancel the request if the last fully connected human leaves, the map ends or a manual load starts.
- During automatic map restarts, reject new connections from the countdown until the map changes and disconnect players still joining when the profile starts. Fully connected players stay. Set `confogl_match_autoload_kick 0` to disable this behavior. Install `translations/confoglcompmod.phrases.txt` for the localized retry message.
- Set `confogl_match_automap` to select the initial map. Leave it empty to restart the current map.
- Read or change the autoload profile and map without starting a match using `LGO_GetAutoLoadConfig`, `LGO_SetAutoLoadConfig`, `LGO_GetAutoLoadMap` and `LGO_SetAutoLoadMap`.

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
