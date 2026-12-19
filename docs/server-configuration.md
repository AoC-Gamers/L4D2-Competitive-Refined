# Recommended server configuration

[Documentation](../README.md#documentation) · [Installation](installation.md) · [Competitive profiles](../cfg/README.md#competitive-profiles)

The repository and ZIP include [optional examples](../templates/cfg/) under `templates/cfg/`. Leave them out of routine updates. For a new installation, [copy or merge the examples](installation.md#server-configuration) into `left4dead2/cfg/`. Keep your server identity and credentials local.

| When | File | What belongs here |
| --- | --- | --- |
| Once at startup, before the first map | [`autoexec.cfg`](../templates/cfg/autoexec.cfg) | Engine settings that should take effect before a map loads. |
| On the first map and each map change | [`server.cfg`](../templates/cfg/server.cfg) | The server baseline, including network rates. Check `servercfgfile` if your launcher selects another filename. |
| When a profile executes its bandwidth block | [`confogl_rates.cfg`](../cfg/confogl_rates.cfg) | Keep this file present with no active commands. |
| When a competitive profile loads | [`confogl_personalize.cfg`](../cfg/confogl_personalize.cfg) | Optional settings the operator wants Confogl to manage for the match. |

## Startup

Configure voice chat (`sv_alltalk`, `sv_voiceenable`), logging (`sv_log_onefile`, `sv_logbans`) and lobby access (`sv_allow_lobby_connect_only`) in [autoexec.cfg](../templates/cfg/autoexec.cfg). Use [server.cfg](../templates/cfg/server.cfg) instead for settings you want to reapply on each map. Competitive profiles leave these values unchanged. When upgrading, review local settings before removing the old profile assignments.

Choose the tickrate on the launch command line. The following examples assume `-tickrate 100` and the bundled [Tickrate Enabler](../vsp/tickrate_enabler/README.md). Setting client rates alone cannot change the server tickrate.

The example enables content consistency checks and disables the wait command. Review the optional hosting settings before enabling them.

Use engine commands here. SourceMod and individual plugins may still be loading. Avoid calling `exec autoexec.cfg` from the per-map file, which would repeat startup settings. See the [L4D2 dedicated server guide](https://forums.alliedmods.net/showthread.php?t=224404) for the normal execution order.

### Dedicated Versus test server

For a stopped, disposable SRCDS installation with SourceMod BaseCommands, run `python3 scripts/prepare_versus_lab.py /path/to/server` from the repository root. Pass the directory containing `srcds_linux` or `srcds.exe`. The [helper](../scripts/prepare_versus_lab.py) is optional and lives outside the server ZIP.

- Start with `+map c1m1_hotel`. Remove `+mp_gamemode versus` from the launcher. The dedicated console reports the development-only ConVar as unknown during startup. The helper creates a minimal `left4dead2/cfg/server.cfg` with `sm_cvar mp_gamemode versus` for SourceMod to run when the map loads. On a configured Versus-only server, merge that line into the active per-map CFG. Leave mixed-mode servers under their mode manager's control.
- Valve's `left4dead2/cfg/modsettings.cfg` can contain `mat_bloom_scalefactor_scalar .5`, a client rendering setting. The helper backs up the file as `modsettings.cfg.bak` and comments out only that stock line. Keep the client installation untouched. Check again after Steam validation or an update.
- Verify `sm_cvar mp_gamemode` returns `versus` before loading a profile. Check the startup log for unknown commands. Passing `versus` as an extra map argument left the dedicated test server in Coop.

## Per-map settings

The [server template](../templates/cfg/server.cfg) selects one preset based on the AoC configuration. Match its single `exec` to the launch option. For example, a 60-tick server uses `-tickrate 60` and `exec "server_rate/T60.cfg"`. When merging an older configuration, remove duplicate rates and the old `nb_update_frequency`, `nb_update_maxslide` and `nb_update_framelimit` lines from the active server CFG. Assignments after the `exec` override the selected preset.

| Launch option | Preset | Bandwidth (bytes/s) | Command and update rates | `tick_door_speed` |
| --- | --- | ---: | ---: | ---: |
| `-tickrate 30` | [T30.cfg](../templates/cfg/server_rate/T30.cfg) | 30000 | 30 | 1.0 |
| `-tickrate 60` | [T60.cfg](../templates/cfg/server_rate/T60.cfg) | 60000 | 60 | 1.0 |
| `-tickrate 100` | [T100.cfg](../templates/cfg/server_rate/T100.cfg) (example default) | 100000 | 100 | 1.67 |
| `-tickrate 120` | [T120.cfg](../templates/cfg/server_rate/T120.cfg) | 120000 | 120 | 2.0 |

All four presets target the travel time specified by the map. The `tick_door_speed` multiplier changed from `1.3` to `1.67` for T100 and from `1.6` to `2.0` for T120. To adopt the change, edit the active preset and check `sm_cvar tick_door_speed` after the competitive profile loads. See [rotating door speed](door-speed.md) for the measurements and the limits of the simulation.

All four [AoC presets](../cfg/README.md#credits-and-source-code) set both interpolation ratios to 0 and `net_maxcleartime` to 0.0001. The startup template sets `fps_max 0`. Each preset requests one NextBot update per tick and supplies its own CPU budget. See [tickrate and NextBot scheduling](tickrate.md) for the calculations, historical Boomer workaround and gameplay checks. Check that `basecommands.smx` provides `sm_cvar` and [Tickrate Fixes](../plugins/TickrateFixes/README.md) provides `tick_door_speed`. Review these choices before using a preset on a shared host.

[Tickrate Enabler](../vsp/tickrate_enabler/src/tickrate_enabler.cpp#L141-L143) removes the stock upper bounds on `sv_minrate`, `sv_maxrate` and `net_splitpacket_maxrate`. If a value stays at 30000, check `plugin_print`, the loader logs and the order of execution before changing the command syntax. [SirPlease confirmed the role of this plugin](https://github.com/SirPlease/L4D2-Competitive-Rework/issues/1000#issuecomment-5399745588).

### Gravity after a plugin update

[Tickrate Fixes](../plugins/TickrateFixes/README.md) leaves `sv_gravity` unchanged. None of the presets assigns it. After upgrading from a build that forced `750`, verify the value on a fresh server process and after loading a competitive profile. The stock value is `800`. Preserve intentional local overrides. See [gravity and fall damage](gravity.md) for the calculations and in-game checks.

### When to use sm_cvar

Use `name value` when the dedicated console accepts the assignment. For example, `sv_maxrate 100000` and `sv_maxcmdrate 100` do not require SourceMod for the assignment. Use `sm_cvar name value` for registered ConVars that the console restricts, such as `sv_maxunlag` or `nb_update_frequency`. The example retains the SourceMod form for update rates and interpolation ratios. If the dedicated console accepts those settings directly and the values persist, direct assignments suffice.

[SourceMod BaseCommands](https://github.com/alliedmodders/sourcemod/blob/1.12.0.7255/plugins/basecommands.sp#L257-L335) looks up the ConVar, checks access, logs the change and calls `SetString`. This requires `basecommands.smx` and a registered variable. It neither removes numeric bounds nor monitors later changes. On L4D2 the engine already handles replication for replicated ConVars. See the [SourceMod setter](https://github.com/alliedmodders/sourcemod/blob/1.12.0.7255/core/smn_console.cpp#L458-L488).

### Other settings to evaluate

These are [SirPlease’s tuning values](https://github.com/SirPlease/L4D2-Competitive-Rework/blob/85139a242fafc913add3862c7066880b0ed9b991/cfg/server.cfg#L64-L93). Use them for comparison. The server template uses `sv_maxunlag 1`. The T100 preset retains the NextBot values below.

| Area | SirPlease reference | What to check |
| --- | --- | --- |
| Lag compensation | `sv_maxunlag 0.35`, `sv_unlag_fixstuck 1`, `sv_clockcorrection_msecs 20` | Compare behavior at the player latencies you support. See [SirPlease's rationale](https://github.com/SirPlease/L4D2-Competitive-Rework/issues/979#issuecomment-4637067789). |
| Network pacing | `net_maxcleartime 0.0001` | Check choke and bandwidth during busy rounds. |
| Engine | `sv_forcepreload 1`, `fps_max 0` | Check load time, CPU usage and frame stability. |
| NextBot | `nb_update_frequency 0.01`, `nb_update_maxslide 1`, `nb_update_framelimit 5` | Measure frame times during hordes and Tank fights before adopting these values. |
| Server queries | `sv_max_queries_sec_global 20`, `sv_max_queries_sec 3`, `sv_max_queries_window 10` | Keep the engine defaults. The global value of 20 reproduced memory corruption in Competitive DEV. See the analysis below. |

### Query rate limits

The current [L4D2node ConVar catalog](https://convars.l4d2node.org/) lists defaults of `60` for `sv_max_queries_sec_global`, `3.0` for `sv_max_queries_sec` and `15` for `sv_max_queries_window`. The [archived engine source](https://github.com/3kh0/left-4-dead-2/blob/main/engine/sv_ipratelimit.cpp#L143-L170) returns when a query exceeds the global limit. The newer [decompiled `CIPRateLimit::CheckIP`](https://binaries.l4d2node.org/b/engine_srv.so/f/0x001f5570) also writes to an IP-tree entry on that path. Its index can still be `-1` for a newly inserted IP. The exact offsets on L4D2node differ from the engine binary observed on Competitive DEV, so confirm any signature against the installed binary before using it.

On Competitive DEV, setting only the global limit to `20` reproduced heap corruption with SourceMod BaseCommands as the sole plugin. Keeping the engine defaults allowed the full plugin tree to load and survive the observed map and profile changes. The template therefore leaves all three variables unset. Under sufficiently high query traffic, even the defaults may reach the affected engine branch; this is a mitigation, not an engine fix. Use `sm_cvar <name>` to inspect the effective values when BaseCommands is loaded.

The Linux package includes [Query Rate Fix](../metamod/query_rate_fix/README.md). It finds a unique match of the verified instruction sequence without depending on the engine Build ID or a fixed offset. Check `meta list` and the Metamod log after every engine update. A changed or ambiguous instruction sequence leaves the guard unloaded; retain the default query limits and validate the new engine before relying on the native fix.

## Match-only settings

All menu profiles execute `confogl_personalize.cfg` before [automatic activation](../plugins/confoglcompmod/README.md#server-convars). Remove explicit `confogl_setcvars` commands from local profile CFGs when updating to Confogl 3.0.0. For a match-only setting, use `confogl_addcvar <name> <value>` with a ConVar the profile does not already track. Check `confogl_cvarsettings` first. A second registration of the same name is rejected.

[Confogl](../plugins/confoglcompmod/scripting/confoglcompmod/CvarSettings.sp) saves the value before a profile first applies a setting. Profile changes retain that original value for shared settings and restore settings the next profile drops. A final reset restores the remaining originals. Direct assignments and `sm_cvar` alone do not register a value for restoration. Keep site-specific choices out of the distributed file and restore local changes after updating.

### Why keep confogl_rates.cfg

In July 2012, CircleSquared [replaced repeated bandwidth settings across 11 ProMod profiles](https://github.com/Stabbath/ProMod/commit/57039d9bc061121cdbae564a16670acb348048bd) and [added the shared file](https://github.com/Stabbath/ProMod/commit/4c8b7a3acff289453b6765a9e3dd56bf8f7d47a7) with nine `confogl_addcvar` entries. The [ProMod 2.6 changelog](https://github.com/Stabbath/ProMod/blob/ca6245456fc08dae334a7fd256cb6a66659ce45d/CHANGELOG.txt#L173-L179) describes adjusting rates for different tickrates.

The [first Rework revision](https://github.com/SirPlease/L4D2-Competitive-Rework/blob/50f748e32cd394a7e53625426b848161b2f7f5f6/cfg/cfgogl/zonemod/shared_cvars.cfg#L25-L26) already called the file. Today 21 profiles still execute it. The four NextMod variants skip it. Keeping the file prevents a missing-file error and avoids setting the same rates twice.

## Verify on a development server

1. Start a fresh process. Check `servercfgfile`, `plugin_print` and `sm plugins list`. Check the console for missing CFGs, unknown commands and unregistered ConVars.
2. Record the rates after the first map loads and after a map change. Query a visible variable by name, or use `sm_cvar <name>` without a value when BaseCommands is available.
3. Compare ZoneMod and NextMod. In the 15 profiles loading [SpecRates](../plugins/specrates/scripting/specrates.sp#L106-L125), the plugin saves the configured rates and lowers `sv_minupdaterate` and `sv_mincmdrate` to 30. It [sends different values to players and spectators](../plugins/specrates/scripting/specrates.sp#L150-L199). Check both roles before diagnosing a reset.
4. Inspect `confogl_cvarsettings` and `confogl_cvardiff` during the match. Run `sm_resetmatch` and verify that the original values return. Repeat after a map change.
