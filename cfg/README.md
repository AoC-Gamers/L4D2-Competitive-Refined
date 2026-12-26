# Manual server configurations

[Documentation](../README.md#documentation) · [Installation](../docs/installation.md) · [Match Vote menu](../plugins/match_vote/configs/matchmodes.txt)

Edit the UTF-8 configuration files directly. Keep shared settings in `cfg/` and group profiles under [`cfgogl/<family>/<id>/`](../cfgogl/). Packaging installs shared settings in `competitive/cfg/` and each profile in `competitive/cfg/cfgogl/<id>/`. Use the installed paths in `exec` commands. Keep credentials, `server.cfg` and `autoexec.cfg` on the server. See the [optional server templates](../templates/cfg/) for a starting point. Back up local edits before merging an update.

SourceMod loads plugins from `fixes/` at startup. [Plugin Manager](protectedplugins.cfg) keeps the protected fixes, including Call Vote Core and Manager, active across profile changes and resets. Leave these plugins out of [generalfixes.cfg](generalfixes.cfg). Review [Manager defaults](../plugins/callvote_manager/README.md) when upgrading.

## Competitive profiles

Use `!match` to open the menu or run `sm_forcematch <id>` at the server console. The menu includes 25 SirPlease profiles and 14 AoC profiles. Links open each profile directory. The last column identifies the [Stripper filter set](../metamod/stripper/README.md) under `cfg/stripper/`.

| Configuration | Main profile | Smaller teams | Stripper |
| --- | --- | --- | --- |
| ZoneMod 2.9.2b | [zonemod](../cfgogl/zonemod/zonemod/) | [zm3v3](../cfgogl/zonemod/zm3v3/), [zm2v2](../cfgogl/zonemod/zm2v2/), [zm1v1](../cfgogl/zonemod/zm1v1/) | `zonemod` |
| ZoneMod Retro 2.9.2b | [zoneretro](../cfgogl/zonemod/zoneretro/) | — | `zonemod` |
| NeoMod Tourney 0.4a | [neomod](../cfgogl/neomod/neomod/) | — | `neomod` |
| NextMod 1.0.5 | [nextmod](../cfgogl/nextmod/nextmod/) | [nextmod3v3](../cfgogl/nextmod/nextmod3v3/), [nextmod2v2](../cfgogl/nextmod/nextmod2v2/), [nextmod1v1](../cfgogl/nextmod/nextmod1v1/) | `nextmod` |
| Promod Elite 1.1 | [pmelite](../cfgogl/promod/pmelite/) | — | `pmelite` |
| Deadman 5.0.3 | [deadman](../cfgogl/promod/deadman/) | — | `deadman` |
| Acemod RV 1.3 | [acemodrv](../cfgogl/acemodrv/acemodrv/) | [amrv3v3](../cfgogl/acemodrv/amrv3v3/), [amrv2v2](../cfgogl/acemodrv/amrv2v2/), [amrv1v1](../cfgogl/acemodrv/amrv1v1/) | `acemodrv` |
| Equilibrium 3.0c | [eq](../cfgogl/equilibrium/eq/) | [eq3v3](../cfgogl/equilibrium/eq3v3/), [eq2v2](../cfgogl/equilibrium/eq2v2/), [eq1v1](../cfgogl/equilibrium/eq1v1/) | `eq` |
| Apex 1.1.2 | [apex](../cfgogl/apex/apex/) | — | `apex` |
| ZoneHunters 2.9.2b | [zonehunters](../cfgogl/zonehunters/zonehunters/) | [zh3v3](../cfgogl/zonehunters/zh3v3/), [zh2v2](../cfgogl/zonehunters/zh2v2/), [zh1v1](../cfgogl/zonehunters/zh1v1/) | `zonemod` |
| PracticeOgl Rework 2.4.2 (1v1) | [practiceogl](../cfgogl/practiceogl/practiceogl/) | — | `zonemod` |
| ScavOgl Rework 2.4.2 | [scavogl](../cfgogl/scavogl/scavogl/) | [scav3v3](../cfgogl/scavogl/scav3v3/), [scav2v2](../cfgogl/scavogl/scav2v2/), [scav1v1](../cfgogl/scavogl/scav1v1/) | `scavogl` |
| SuperVanilla 1.1.2 | [svanilla](../cfgogl/supervanilla/svanilla/) | [sv3v3](../cfgogl/supervanilla/sv3v3/), [sv2v2](../cfgogl/supervanilla/sv2v2/), [sv1v1](../cfgogl/supervanilla/sv1v1/) | `supervanilla` |
| Tier1 ZoneMod 2.9.2b | [t1_zm](../cfgogl/t1-zm/t1_zm/) | — | `zonemod` |
| WitchParty Rework 1.0.2 | [witchparty](../cfgogl/witchparty/witchparty/) | [wp3v3](../cfgogl/witchparty/wp3v3/), [wp2v2](../cfgogl/witchparty/wp2v2/), [wp1v1](../cfgogl/witchparty/wp1v1/) | `witchparty` |

## 1v1 recovery

ZoneMod, NextMod, Acemod RV, Equilibrium and ZoneHunters load [AutoPause](../plugins/autopause/README.md) after Pause in 1v1. NextMod shares this load order across team sizes. A match manager such as Connect can request a timed pause for a disconnected player. Without a manager, AutoPause uses its standalone settings.

## Scoring

The 14 AoC profiles retain native scoring. WitchParty adds its own bonus through Penalty Bonus. ScavOgl uses Scavenge rules.

The 25 SirPlease profiles load `optional/l4d2_hybrid_scoremod.smx`. Each family sets `confogl_addcvar smplus_mode` once in its shared settings or its own CFG. Apex, Deadman and Promod Elite use `0`. Acemod RV and Equilibrium use `1`. The other five families use `2`. Smaller team variants inherit the parent settings. See the [ConVar migration table](../docs/aoc-migration.md#scoring).

## Static bosses in Versus

Each Versus profile, including each team size, reads its own `mapinfo.txt`. Set `"static_tank_map" "1"` or `"static_witch_map" "1"` in the chapter section to disable the corresponding flow spawn. Keep both flags when the map supplies both bosses. Leave unrelated flow limits and finale commands in place.

A chapter that only needs these flags can omit saferoom coordinates. [L4D2Lib](../plugins/l4d2lib/README.md#mapinfo) can still estimate the start from four first aid kits. Update the library and [saferoom detector](../plugins/l4d2_saferoom_detect/README.md) with these profiles.

[Witch and Tankifier](../plugins/witch_and_tankifier/README.md#static-bosses-in-versus) still accepts `static_tank_map <map>` and `static_witch_map <map>` for additional registrations. Keep `reset_static_maps` in the unload CFG to clear those registrations. It leaves the selected profile’s flags intact.

## Water slowdown

Deadman and ProMod Elite load [L4D2 Water Slowdown](../plugins/l4d2_water_slowdown/README.md) after Confogl. Keep `confogl_addcvar confogl_waterslowdown 1` in their match settings. Omit both the plugin and its ConVars in the other profiles. The separate [Slowdown Control](../plugins/l4d2_slowdown_control/README.md) still sets the water speed limits during Tank fights.

## Player Skills and Stats

All profiles use [Player Skills](../plugins/l4d2_player_skills/README.md) and [Player Stats](../plugins/l4d2_player_stats/README.md). SourceMod skips `plugins/optional/` at startup. Each mode loads Skills and then Stats in its own `shared_plugins.cfg` before Confogl. Team sizes inherit the pair through `confogl_plugins.cfg`. See [ZoneMod](../cfgogl/zonemod/zonemod/shared_plugins.cfg). Keep both out of the server-wide [sharedplugins.cfg](sharedplugins.cfg) and [protectedplugins.cfg](protectedplugins.cfg) so a profile change starts fresh and a reset unloads them.

The 14 profiles that previously loaded Nosey Parker now enable the [private pin damage report](../plugins/l4d2_player_stats/README.md#pin-damage-report) with `confogl_addcvar sm_stats_damage_report 1` in each individual CFG. The default is off. See [ZoneMod 2v2](../cfgogl/zonemod/zm2v2/zm2v2.cfg).

Each bundled 1v1 profile enables the [Player Stats report](../plugins/l4d2_player_stats/README.md#1v1-report) and `!skeets` with `confogl_addcvar sm_stats_1v1 1` in its individual CFG. See [ZoneMod 1v1](../cfgogl/zonemod/zm1v1/zm1v1.cfg). Omit this setting for the regular MVP/LVP summary. Console tables remain available in both cases. Keep `1v1.smx` for gameplay and remove standalone SkeetStats loads from preserved profiles.

- Use `!skills` and `!skills_stats` for individual plays and team comparisons. Announcement masks default to `sm_skills_announce_tank 15`, `sm_skills_announce_witch 7` and `sm_skills_announce_jockey 127`.
- Use `!mvp`, `!stats_rank`, `!stats_acc` and `!stats_help` for round results and accuracy. The default `sm_stats_tracking 3` enables tracking and announcements.
- Equilibrium and Acemod RV load [Jockey Skeet](../plugins/l4d2_jockey_skeet/README.md) in all team sizes. A survivor dealing 215 damage with a pump or chrome shotgun to an airborne, unattached Jockey triggers the original kill rule. Keep `jockey_skeet_report 0` so Player Skills handles announcements.

See the [migration table](../docs/aoc-migration.md#player-skills-and-stats) before merging existing server settings.

## Client ConVar tracking

[L4D2 CVar Tracking](../plugins/l4d2_cvar_tracking/README.md) checks human players whenever the plugin is loaded and enabled, including between matches. Confogl still manages server ConVars.

- Remove `exec cvar_tracking.cfg` and `confogl_resetclientcvars` from profile startup, shared settings and unload CFGs.
- Migrate rules from `cfg/cvar_tracking.cfg` to [`addons/sourcemod/data/cvar_tracking.txt`](../plugins/l4d2_cvar_tracking/data/cvar_tracking.txt) in KeyValues format. The plugin reads the rules on load, replacing `confogl_trackclientcvar` and `confogl_startclientchecking`.
- Use `sm_cvar_tracking_list` to inspect active rules. Keep `confogl_resetcvars` in `confogl_off.cfg` to restore server settings.

## Match cycle

1. [Plugin Manager](../plugins/plugin_manager/README.md) protects itself, explicit entries in [protectedplugins.cfg](protectedplugins.cfg) and direct loads in the global [sharedplugins.cfg](sharedplugins.cfg) when `pm_protect_shared 1` is set. Keep mode-specific plugins in their profile lists. [Confogl](../plugins/confoglcompmod/README.md) unloads unprotected plugins during transitions.
   The default list keeps `basecommands.smx` available for `sm_cvar` without refreshing the map list during each plugin replacement. It also keeps `fixes/l4d_console_spam.smx` resident because its patches last for the entire engine process. When maintaining a custom protected list, merge both entries. Keep the explicit profile loads to recover a missing or failed plugin.
2. Confogl runs [generalfixes.cfg](generalfixes.cfg), `confogl_plugins.cfg` and [sharedplugins.cfg](sharedplugins.cfg) in order. Each file resolves inside the profile first, then under `cfg/`. Literal `exec` paths start at `cfg/`. Reserve the global `sharedplugins.cfg` for server-wide additions.
3. The profile's `confogl.cfg` applies its settings on each map. The [Left 4 DHooks CFG](../plugins/left4dhooks/cfg/left4dhooks.cfg) disables client addons.
4. Use `!chmatch` to vote for a change, `!rmatch` to vote for a reset or `sm_resetmatch` at the console. Keep `confogl_resetcvars` before `pm_unload_plugins refresh` in `confogl_off.cfg`. [Confogl](../plugins/confoglcompmod/README.md#changing-profiles) switches directly to the destination plugin set and restores only the settings the next profile drops. Final unloads use the refresh to restore the idle plugins.

All selectable profiles use `confogl_addcvar l4d_ready_enabled 1` for manual ready-up and `confogl_addcvar l4d_ready_cfg_name "<name>"` for the panel title. Confogl carries both original values across profile changes and restores them on reset. Remove direct assignments from local startup and shutdown CFGs, including `l4d_ready_enabled 0`. To check the current phase in a plugin, use [ReadyUp’s `IsInReady()` native](../plugins/readyup/scripting/include/readyup.inc).

Profiles keep `confogl_addcvar l4d_ready_survivor_freeze 0` so survivors can move inside the saferoom. ReadyUp defaults to freezing survivors. The countdown and sound settings use the server’s current values. [ReadyUp defaults](../plugins/readyup/scripting/readyup/setup.inc) are `l4d_ready_delay 3`, `l4d_ready_enable_sound 1` and `l4d_ready_chuckle 0`.

### Temporary ConVars

Register fixed profile settings with `confogl_addcvar`, including `l4d_mapcvars_configdir` and NextMod's `l4d_bandw_type`. The map loader reads `mapcvars.txt` after the profile is ready. On a map change it releases the map settings. On a profile change it releases them before Confogl processes `confogl_resetcvars`.

The practice ammo, healing and ScavOgl plugins own their temporary changes. Each remembers the first value it replaces and releases it on match unload, with plugin unload as a fallback. Keep these plugins in their profile lists. Update the plugins and preserved profile CFGs together.

## Shared fixes

Keep general crash protection such as [HLTV Crash Fix](../plugins/l4d2_hltv_crash_fix/README.md) active in every mode. A fix with mode-specific behavior should check the current base mode inside the plugin because Confogl can load [generalfixes.cfg](generalfixes.cfg) before applying the profile settings. For example, [Consistent Escape Route](../plugins/l4d_consistent_escaperoute/README.md) only changes spawn positions and checks routes in Versus.

## Shared files and updates

Preserve the [original mode structure, values and gameplay](../docs/rules.md#game-mode-fidelity) across all team sizes. Each family has one [metadata.json](../cfgogl/zonemod/metadata.json) with its name, version and source repository URL. Record updates in the [family changelog](../cfgogl/zonemod/CHANGELOG.md) following the [versioning guide](../docs/metadata.md#competitive-profile-families). For SirPlease profiles, follow the [upstream review process](../docs/upstream.md). Compare the source directories by profile ID and preserve local changes and credits.

A directory under a family can also hold resources shared by several profiles. Packaging drops the family name, so directory names must be unique across families. Only playable profiles belong in the voting menu. Keep the menu and server paths independent of the family name.

[ProMod Elite](../cfgogl/promod/pmelite/) and [Deadman](../cfgogl/promod/deadman/) each have their own shared files. To preserve their original execution order, `confogl.cfg` runs `shared_cvars.cfg` before the team rules, then executes the profile CFG, which ends with `shared_settings.cfg`. The plugin list loads `shared_plugins.cfg` before Confogl, Water Slowdown and Match Vote.

Check the [competitive ConVar providers](../docs/aoc-migration.md#competitive-convar-providers) before copying settings between families. `make validate-cfg` checks these names against the effective plugin lists, including inherited loads and explicit unloads. On a live server, check the Confogl startup count for pending ConVars and compare `confogl_cvarsettings` with the profile.

- Versus profiles include `mapinfo.txt`. ScavOgl omits this file. Load [L4D2Lib](../plugins/l4d2lib/README.md) after Left 4 DHooks and before Confogl, saferoom detection and scoring. The minimal profile uses `configs/l4d2lib/mapinfo.txt`. Keep `mapcvars.txt` in the directory selected by `l4d_mapcvars_configdir`. Smaller ZoneHunters teams reuse the corresponding `zm` files. Promod Elite uses its own [holdout settings](../cfgogl/promod/pmelite/holdoutmapinfo.txt).
- Preserve the original plugin order. Promod Elite loads Penalty Bonus before Holdout Bonus. NeoMod unloads Lag Compensation Manager before loading Rock Lag Compensation. Load at most one Scoremod provider per profile.
- Keep [confogl_rates.cfg](confogl_rates.cfg) as a comment-only compatibility file. The four NextMod profiles skip it. The remaining menu profiles execute it. Set the server's rates in the [per-map configuration](../docs/server-configuration.md#per-map-settings).
- Reserve [confogl_personalize.cfg](confogl_personalize.cfg) for the operator's [match-only settings](../docs/server-configuration.md#match-only-settings). All menu profiles execute it before Confogl automatically activates server ConVar tracking. Keep `confogl_setcvars` out of the CFG chain. Back up local edits before updating. Refined ships both files without active commands.
- When adding a selectable profile, keep its `confogl.cfg`, `confogl_plugins.cfg`, `confogl_off.cfg` and maps together. Update the manual menu and this table. Follow `exec` references before changing shared files that affect several variants.

Run `make validate-cfg` to check the menu, paths, shared files, plugin lists, scoring and reset commands. Packaging checks both actual installation trees. On an isolated Versus server, inspect `pm_protect_list`, `sm plugins list`, `stripper_cfg_path` and the logs before and after a profile change and reset. Check ReadyUp, scoring and both halves with players. Static validation cannot confirm game behavior.

## Credits and source code

[SirPlease and contributors, Competitive Rework at 85139a24](https://github.com/SirPlease/L4D2-Competitive-Rework/tree/85139a242fafc913add3862c7066880b0ed9b991/cfg) supplied the competitive profiles and shared lists. The headers credit Sir (ZoneMod, Retro, ZoneHunters and Apex), robex (NeoMod), Spoon (NextMod), Visor and Derpduck (Acemod Revamped), Jacob, Epilimic, Stabby, CircleSquared and NF (ProMod and Deadman), and the Equilibrium contributors including Visor, Jahze, ProdigySim, Vintik, CanadaRox, Blade, Tabun, Stabby and Sir. Further credits including Forgetest and A1m remain in the original files.

Refined removed stray backslashes before the first comment in `eq/shared_plugins.cfg` and added the two comment-only Confogl files. The [AoC integration](../docs/aoc-migration.md) changed scoring plugin loads and ConVar names while preserving the menu and configured bonus values.

Lechuga provided the four rate presets in [AoC-L4D2-Competitive, revision d2531797](https://github.com/AoC-Gamers/AoC-L4D2-Competitive/tree/d25317977c912900ee65eaa0e3caa013d38c5b7c/left4dead2/cfg/server_rate). Refined retains the rate, interpolation and network pacing values from [Lechuga’s original configuration](https://github.com/lechuga16/aoc_gamers_server), version 2.0. Refined adapted the comments and formatting, moved `fps_max` to `autoexec.cfg` and adjusted [NextBot timing](../docs/tickrate.md) in each rate preset. Refined changed the [door speed multipliers](../docs/door-speed.md) from `1.3` to `1.67` for T100 and from `1.6` to `2.0` for T120. T30 and T60 retain the AoC value of `1.0`. The optional startup and per-map examples follow the AoC layout and reference [SirPlease's server settings](https://github.com/SirPlease/L4D2-Competitive-Rework/blob/85139a242fafc913add3862c7066880b0ed9b991/cfg/server.cfg).

AoC family sources and credits follow. Each family changelog lists the changes for Refined.

- [PracticeOgl Rework 2.4.2](https://github.com/AoC-Gamers/Practiceogl-Rework/tree/2085a2827bd6e45dd757decc2b0390278aae0741) · [PracticeOgl Rework notices](https://github.com/AoC-Gamers/Practiceogl-Rework/blob/2085a2827bd6e45dd757decc2b0390278aae0741/NOTICES.md)
- [ScavOgl Rework 2.4.2](https://github.com/AoC-Gamers/Scavogl-Rework/tree/2fcb94c426295cd7ff2979d46f928efc2f1955e2) · [ScavOgl Rework notices](https://github.com/AoC-Gamers/Scavogl-Rework/blob/2fcb94c426295cd7ff2979d46f928efc2f1955e2/NOTICES.md)
- [SuperVanilla 1.1.2](https://github.com/AoC-Gamers/SuperVanilla/tree/56825df9a816dcdeff14f9678d5e6c6bb3d0bdc5) · [SuperVanilla notices](https://github.com/AoC-Gamers/SuperVanilla/blob/56825df9a816dcdeff14f9678d5e6c6bb3d0bdc5/NOTICES.md)
- [Tier1 ZoneMod 2.9.2b](https://github.com/AoC-Gamers/T1-ZM/tree/7230d32cf667fae2ef81e5e5cf73e06c1c5a1ad8) · [Tier1 ZoneMod notices](https://github.com/AoC-Gamers/T1-ZM/blob/7230d32cf667fae2ef81e5e5cf73e06c1c5a1ad8/NOTICES.md)
- [WitchParty Rework 1.0.2](https://github.com/AoC-Gamers/WitchParty-Rework/tree/0d82ec479b4047afa33ff22e420648e0ce91a8e8) · [WitchParty Rework notices](https://github.com/AoC-Gamers/WitchParty-Rework/blob/0d82ec479b4047afa33ff22e420648e0ce91a8e8/NOTICES.md)

## Licenses and notices

Keep the original AoC notices in `cfgogl/<family>/NOTICES.md` alongside the matching family metadata and changelog. See the [ScavOgl notices](../cfgogl/scavogl/NOTICES.md) for an example. Their paths and release instructions refer to the source repositories. Check unresolved rights for third-party plugins, map filters and gamedata before publishing.

The [repository GPLv3 text](LICENSE) accompanies the original repository files. Profile headers that specify [CC BY-SA 3.0](https://creativecommons.org/licenses/by-sa/3.0/legalcode) retain their attribution and license notices. The corrected Equilibrium file and the four Lechuga presets under `templates/cfg/server_rate/` retain those terms.
