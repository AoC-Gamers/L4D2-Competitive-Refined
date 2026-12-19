# Confogl's Competitive Mod

Manages match transitions, map settings and server ConVars. Requires [Left 4 DHooks](../left4dhooks/README.md), [Colors](../../libraries/colors/README.md) at compile time and [Plugin Manager](../plugin_manager/README.md) for transitions. SourceMod provides SDKTools and SDKHooks.

The source tree includes the public `confogl.inc` and the private modules. Confogl 3.0.0 removes password handling. Review [access settings before upgrading](CHANGELOG.md). See the [manual configurations](../../cfg/README.md) for the competitive profiles and match cycle.

Build from the repository root with `make deps-smx` and `make build-smx`. See [metadata](metadata.json) for the current version.

## Water slowdown

Since 3.0.0, [L4D2 Water Slowdown](../l4d2_water_slowdown/README.md) owns the water penalty and its two ConVars. Only Deadman and ProMod Elite load it in the bundled profiles.

## Map data

Confogl uses [L4D2Lib](../l4d2lib/README.md) for weapon placement, item limits, saferoom membership and Tank corrections. The idle plugin can start before L4D2Lib. Every match profile must load `optional/l4d2lib.smx` after Left 4 DHooks and before Confogl and other map consumers. Keep `confogl_customcfg` under Confogl control. It carries the selected directory through plugin replacement and clears when the match unloads.

Replace `LGO_IsMapDataAvailable`, `LGO_GetMapValueInt/Float/Vector/String` and `LGO_CopyMapSubsection` with the corresponding `L4D2_` natives in [l4d2lib.inc](../l4d2lib/scripting/include/l4d2lib.inc). Rebuild external plugins using the removed natives.

## Match lifecycle

The [public include](scripting/include/confogl.inc) belongs to the `confogl` library. Compile consumers with the include from the same revision as the server SMX. The runtime ZIP excludes compiler includes. Plugin Manager replaces Confogl when changing plugin sets. Optional consumers should track library addition and removal and check the match state from a safe lifecycle callback once the provider is available.

| State | Meaning |
| --- | --- |
| `LGO_Match_Unloaded` | A new request can be taken. |
| `LGO_Match_Loading` | Plugin Manager is switching plugins. |
| `LGO_Match_Restarting` | The initial map change is pending. |
| `LGO_Match_Configuring` | The current map is waiting for configuration. |
| `LGO_Match_Ready` | The profile execution marker and SourceMod configuration callback have both arrived. |
| `LGO_Match_Unloading` | Confogl is exiting the mode and requesting the default plugin set. |

`LGO_LoadMatchMode(config, map)` accepts an installed profile while unloaded. The optional map follows `confogl_match_restart`. Use a single directory name under `cfg/cfgogl/` of up to 127 characters with letters, digits, underscores, hyphens or non-leading dots. An accepted request starts an asynchronous transition. The load and change commands use the same validation. A change runs the previous profile's off config.

### Automatic match loading

`confogl_match_autoload` defaults to `0`. To enable it, set `confogl_match_autoconfig` to an installed profile such as `zonemod` and set `confogl_match_autoload` to `1` in the server configuration.

Set `confogl_match_automap` to an installed map name to start automatic matches there. An empty value (default) restarts the current map. With `confogl_match_restart 0`, Confogl ignores the map setting. Manual loads and `LGO_LoadMatchMode` keep their own map selection.

Confogl 3.1.0 exposes both settings in [confogl.inc](scripting/include/confogl.inc).

```sourcepawn
char config[128], map[PLATFORM_MAX_PATH];
if (LGO_GetAutoLoadConfig(config, sizeof(config)) && LGO_GetAutoLoadMap(map, sizeof(map)))
    PrintToServer("Autoload profile '%s', map '%s'", config, map);

if (!LGO_SetAutoLoadConfig("zonemod"))
    LogError("Could not select the autoload profile.");
if (!LGO_SetAutoLoadMap("c9m1_alleys"))
    LogError("Could not select the autoload map.");
```

Each setter updates one live ConVar. Invalid inputs return false and preserve its value. Pass `""` to clear either setting. An empty profile prevents automatic loading. These calls leave the active match and `confogl_match_autoload` unchanged. Use `LGO_GetConfigName` to read the active profile. Keep persistent defaults in the server CFG, which can overwrite runtime selections when executed.

The first human `player_connect_full` starts a three-second grace period. Later arrivals do not reset it. Confogl checks the profile and restart map before restricting joins and reads both again when the grace period ends. Confogl waits for map configuration and needs at least one fully connected human to start the profile. Losing the last ready human, ending the map or starting a manual load cancels the pending request.

With `confogl_match_restart 1`, set `confogl_match_autoload_kick` in the server configuration to control connections during autoload.

| Value | Behavior |
| --- | --- |
| `1` (default) | Reject new human connections during the countdown and restart. Disconnect players still joining when the profile starts. Fully connected players stay. |
| `0` | Allow new connections and keep players who are still loading. The map can restart while they connect. |

This setting does not change either timer. The usual three-second restart timer begins after plugin replacement. Admission resumes at map end, on reset or after a safety timeout if the transition fails. Manual, vote and native loads bypass this restriction, as does autoload with restarts disabled.

Install [confoglcompmod.phrases.txt](translations/confoglcompmod.phrases.txt) in `addons/sourcemod/translations/` with the plugin. The rejection and kick share the same localized message.

### Initialize once per configured map

`LGO_IsMatchModeLoaded()` is true while restarting, configuring or ready. `LGO_OnMatchModeLoaded()` fires on the next frame after activation, once SourceMod has bound the natives. The initial map can still be scheduled for replacement. Keep registrations, dependencies and configuration commands available during this phase.

Defer expensive map-specific work to `LGO_OnMatchModeReady(config)`. Confogl sends it once per configured map after both the profile execution marker and `OnConfigsExecuted`. When the initial restart is disabled, the original map can become ready. A missing profile CFG with no fallback leaves the mode configuring. This signal covers configuration timing, independently of command success, ReadyUp and process restarts.

For plugins that load after the forward, check `LGO_IsMatchReady()` in `OnConfigsExecuted`. It returns true only in `LGO_Match_Ready`. Share an initialization guard between both paths and clear it on map start and mode unload. Optional consumers track the library separately. See the [test consumer](../../tests/confogl/readiness.sp) for both paths. Install the 3.0.0 provider before consumers that use this native.

On a disposable server, compile the test consumer to two distinct SMX files under `plugins/optional/`. Load one alongside L4D2Lib in the profile's general fixes and the other after Confogl in its plugin list. Run `sm_forcematch zm1v1 c9m1_alleys` from another map. Expect one loaded and one initialized message per copy, with initialization only on `c9m1_alleys`. Repeat from an unloaded state with `sm_cvar confogl_match_restart 0` and `sm_forcematch zm1v1` to check initialization on the current map.

Standalone-capable consumers can call `LGO_CanInitializeMap(hasConfogl)` in `OnConfigsExecuted`. Pass library availability tracked with `OnAllPluginsLoaded`, `OnLibraryAdded` and `OnLibraryRemoved`. During a profile change the new provider may still be loading. The helper checks Confogl's handoff flag while the library is absent, so a transient gap does not trigger standalone initialization. With a provider it accepts only unloaded and ready states. Use the same guarded initialization from `LGO_OnMatchModeReady`. See [ReadyUp](../readyup/scripting/readyup.sp) and [Melee in the Saferoom](../MeleeInTheSafeRoom/scripting/MeleeInTheSafeRoom.sp).

## Client checks

Since 3.1.0, [L4D2 CVar Tracking](../l4d2_cvar_tracking/README.md) checks client ConVars independently of match mode. Install the anticheat plugin and its KeyValues file together. See the [migration notes](CHANGELOG.md) before updating external modes.

## Server ConVars

The first profile execution opens registration for `confogl_addcvar <name> <value>`. The first valid declaration schedules activation on the next frame, after nested CFGs and [site settings](../../docs/server-configuration.md#match-only-settings) have run. Confogl also commits outstanding registration before announcing the ready map. Leave `confogl_setcvars` out of profile CFGs. The manual command remains available, and a second explicit start still reports a warning.

Each name is registered once per match, including unresolved ConVars. Confogl saves the original value when the ConVar becomes available. On subsequent maps it retries unresolved names and checks the saved targets after configuration. When applying or restoring settings, Confogl writes only values that differ from the target string. This avoids triggering the engine's mode rules when `mp_gamemode` already matches. External changes still produce notifications. Use `confogl_cvarsettings [offset]` to inspect values and `confogl_cvardiff [offset]` to list differences. Use the profile CFG to change a target. A live `sm_cvar` edit does not update the registered target.

### Changing profiles

Confogl 3.1.1 handles the outgoing profile's final `pm_unload_plugins refresh` when a destination is pending. It queues the usual reverse unload and the destination's plugin CFGs directly. Plugin Manager preserves protected plugins. The destination still loads a fresh instance of Confogl. Keep `confogl_resetcvars` before that final command in the off CFG.

On `sm_resetmatch`, an empty-server unload or a native unload, the same command runs normally and restores the idle plugins. If the destination directory disappears before the switch, Confogl cancels the handoff and allows the refresh.

Install Confogl with [Plugin Manager 1.2.0](../plugin_manager/README.md). During `sm_forcechangematch` or a successful change vote, the outgoing profile runs `confogl_resetcvars` to remove its hooks. Plugin Manager holds the original values in memory while replacing Confogl. The next instance compares its actual registrations, including nested CFGs and late providers, with the saved names.

- For a shared setting, keep the first original value and apply the new target only if needed.
- For a setting absent from the next profile, restore the original and release it. A future profile that registers it again captures the value at that time.
- For a new setting, save the server value when the ConVar becomes available.

Confogl handles `mp_gamemode` first because the engine can reset other settings when switching game modes. For example, starting on `coop`, loading ZoneMod and changing to Apex writes `versus` only once if the live value stays unchanged. A subsequent switch to ScavOgl goes directly to `scavenge`. A final `sm_resetmatch`, empty-server unload or native unload restores `coop` and the remaining original values.

Keep direct assignments out of the off CFG. Update both SMX files together. Without the Plugin Manager handoff API, Confogl restores all settings during unload. If a transition fails before the replacement claims the saved values, Confogl or Plugin Manager restores them.

### Test a late provider

On a disposable server, compile and load [servercheck.sp](../../tests/confogl/servercheck.sp) and add `pm_protect servercheck.smx` to the test copy of `cfg/protectedplugins.cfg`. Add these lines to the test copy of `cfg/confogl_personalize.cfg`.

```text
confogl_addcvar refined_probe_early 20
confogl_addcvar refined_probe_late 40
```

Run `sm_forcematch zm1v1` and wait until ready. Run `servercheck start` to change the first value and create the second ConVar. Run `changelevel c9m1_alleys`, wait until ready and run `servercheck map`. After `sm_resetmatch` and the plugin refresh, run `servercheck reset`. Expect three passes, including restoration of the original values 10 and 30.

## Empty server policy

The last human disconnect starts one 60-second SourceMod timer. It survives map changes. A human connection cancels it. `LGO_GetAutoUnloadRemaining()` returns seconds rounded up to the next check or -1 when idle. This is server timer time, which can stop during hibernation.

By default the check unloads the mode. Returning `Plugin_Handled` or `Plugin_Stop` from `LGO_OnMatchModeAutoUnload_Pre()` requests another check in at most five seconds. The limit is sampled when the server empties. `confogl_match_max_deferral` allows 0 to 3600 extra seconds and defaults to 600. At the limit the unload proceeds without another veto. A value of zero skips the hook entirely.

An explicit `sm_resetmatch`, `sm_forcechangematch` or `LGO_UnloadMatchMode()` bypasses deferral and cancels pending work. The original `LGO_OnMatchModeUnloaded()` runs first. `LGO_OnMatchModeUnloadedEx(reason)` follows with `LGO_Unload_Empty`, `LGO_Unload_Reset`, `LGO_Unload_Change` or `LGO_Unload_Native` before the off CFG runs.

Confogl keeps `sb_all_bot_game` at 1 across profile changes and through the final off CFG. During a reset, an empty-server unload or an explicit unload, `confogl_match_finishing` carries the unloading state across Plugin Manager's refresh. The replacement instance clears the flag and restores the value of `sb_all_bot_game` from before the first profile on the next frame. An internal ConVar, `confogl_match_original_bot_game`, keeps that value across plugin replacements. The server can then enter hibernation under its normal policy. Keep `confogl_resetcvars` before `pm_unload_plugins refresh` in the off CFG. Do not protect Confogl from replacement.

With [L4D2 Hibernation Manager](../../extensions/l4d2_hibernation/README.md) loaded (bundled on Linux x86), Confogl also vetoes premature sleep through `L4D2_OnHibernationEnter_Pre` until it returns to `LGO_Match_Unloaded`. This optional forward needs no native calls or global block. Other plugins can still defer sleep. Without the extension the same ordered release applies.

Check restoration immediately before sleep. L4D2 can reset ConVars again during vanilla hibernation. Confogl leaves those settings alone. See the [profile change measurements](../../docs/profile-startup.md#profile-changes-in-confogl-531).

## Scoring and tests

Confogl 3.0.0 removes internal ScoreMod. See the [changelog](CHANGELOG.md) for migration. The [SirPlease profiles](../../cfg/README.md#competitive-profiles) use [Scoremod+](../l4d2_hybrid_scoremod/README.md) for bonus commands. The AoC profiles use game scoring.

After `make deps` on Linux x86_64, run `make test-confogl` and `make validate-cfg`. The tests compile required and optional consumers and exercise the match module in the SourcePawn VM with simulated engine calls and a controlled clock. Check actual plugin replacement, map transitions and hibernation separately on an isolated server.

## Credits and source code

Confogl Team and A1m&#96;. [Original framework](https://github.com/L4D-Community/L4D2-Competitive-Framework). This copy and its resources come from [SirPlease and contributors at revision 85139a24](https://github.com/SirPlease/L4D2-Competitive-Rework/blob/85139a242fafc913add3862c7066880b0ed9b991/addons/sourcemod/scripting/confoglcompmod.sp).

## Licenses and notices

Confogl headers specify GPLv3. Preserve all module and include notices. See the [GPLv3 text](LICENSE).
