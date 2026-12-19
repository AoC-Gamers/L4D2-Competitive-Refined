# Manual server configurations

[Documentation](../README.md#documentation) · [Installation](../docs/installation.md) · [Match Vote menu](../plugins/match_vote/configs/matchmodes.txt)

Edit the UTF-8 configuration files directly. Packaging preserves their paths under `competitive/cfg/`. Keep credentials, `server.cfg` and `autoexec.cfg` on the server. See the [optional server templates](../templates/cfg/) for a starting point. Back up local edits before merging an update.

## Competitive profiles

Use `!match` to open the menu or run `sm_forcematch <id>` at the server console. The 25 menu entries follow the SirPlease catalog. Links open each profile directory. The last column identifies the [Stripper filter set](../metamod/stripper/README.md) under `cfg/stripper/`.

| Configuration | Main profile | Smaller teams | Stripper |
| --- | --- | --- | --- |
| ZoneMod 2.9.2b | [zonemod](cfgogl/zonemod/) | [zm3v3](cfgogl/zm3v3/), [zm2v2](cfgogl/zm2v2/), [zm1v1](cfgogl/zm1v1/) | `zonemod` |
| ZoneMod Retro 2.9.2b | [zoneretro](cfgogl/zoneretro/) | — | `zonemod` |
| NeoMod Tourney 0.4a | [neomod](cfgogl/neomod/) | — | `neomod` |
| NextMod 1.0.5 | [nextmod](cfgogl/nextmod/) | [nextmod3v3](cfgogl/nextmod3v3/), [nextmod2v2](cfgogl/nextmod2v2/), [nextmod1v1](cfgogl/nextmod1v1/) | `nextmod` |
| Promod Elite 1.1 | [pmelite](cfgogl/pmelite/) | — | `pmelite` |
| Deadman 5.0.3 | [deadman](cfgogl/deadman/) | — | `deadman` |
| Acemod RV 1.3 | [acemodrv](cfgogl/acemodrv/) | [amrv3v3](cfgogl/amrv3v3/), [amrv2v2](cfgogl/amrv2v2/), [amrv1v1](cfgogl/amrv1v1/) | `acemodrv` |
| Equilibrium 3.0c | [eq](cfgogl/eq/) | [eq3v3](cfgogl/eq3v3/), [eq2v2](cfgogl/eq2v2/), [eq1v1](cfgogl/eq1v1/) | `eq` |
| Apex 1.1.2 | [apex](cfgogl/apex/) | — | `apex` |
| ZoneHunters 2.9.2b | [zonehunters](cfgogl/zonehunters/) | [zh3v3](cfgogl/zh3v3/), [zh2v2](cfgogl/zh2v2/), [zh1v1](cfgogl/zh1v1/) | `zonemod` |

## 1v1 recovery

ZoneMod, NextMod, Acemod RV, Equilibrium and ZoneHunters load [AutoPause](../plugins/autopause/README.md) after Pause in 1v1. NextMod shares this load order across team sizes. A match manager such as Connect can request a timed pause for a disconnected player. Without a manager, AutoPause uses its standalone settings.

## Scoring

All 25 profiles load `optional/l4d2_hybrid_scoremod.smx`. Each family sets `confogl_addcvar smplus_mode` once in its shared settings or its own CFG. Apex, Deadman and Promod Elite use `0`. Acemod RV and Equilibrium use `1`. The other five families use `2`. Smaller team variants inherit the parent settings. See the [ConVar migration table](../docs/aoc-migration.md#scoring).

## Water slowdown

Deadman and ProMod Elite load [L4D2 Water Slowdown](../plugins/l4d2_water_slowdown/README.md) after Confogl. Keep `confogl_addcvar confogl_waterslowdown 1` in their match settings. Omit both the plugin and its ConVars in the other profiles. The separate [Slowdown Control](../plugins/l4d2_slowdown_control/README.md) still sets the water speed limits during Tank fights.

## Player Skills and Stats

All profiles use [Player Skills](../plugins/l4d2_player_skills/README.md) and [Player Stats](../plugins/l4d2_player_stats/README.md). SourceMod skips `plugins/optional/` at startup. Keep one explicit load per plugin in [sharedplugins.cfg](sharedplugins.cfg) and the matching protection entries in [protectedplugins.cfg](protectedplugins.cfg). Local profile overrides must include both if they replace the shared list.

- Use `!skills` and `!skills_stats` for individual plays and team comparisons. Announcement masks default to `sm_skills_announce_tank 15`, `sm_skills_announce_witch 7` and `sm_skills_announce_jockey 127`.
- Use `!mvp`, `!stats_rank`, `!stats_acc` and `!stats_help` for round results and accuracy. The default `sm_stats_tracking 3` enables tracking and announcements.
- EQ and AceMod RV use normal game damage. Skills reports a Jockey skeet when the Jockey dies during the leap. There is no extra kill at 215 shotgun damage.

See the [migration table](../docs/aoc-migration.md#player-skills-and-stats) before merging existing server settings.

## Match cycle

1. [Plugin Manager](../plugins/plugin_manager/README.md) protects itself and the entries in [protectedplugins.cfg](protectedplugins.cfg). [Confogl](../plugins/confoglcompmod/README.md) unloads unprotected plugins during transitions.
   The default list keeps `basecommands.smx` available for `sm_cvar` without refreshing the map list during each plugin replacement. It also keeps `fixes/l4d_console_spam.smx` resident because its patches last for the entire engine process. When maintaining a custom protected list, merge both entries. Keep the explicit profile loads to recover a missing or failed plugin.
2. Confogl runs [generalfixes.cfg](generalfixes.cfg), `confogl_plugins.cfg` and [sharedplugins.cfg](sharedplugins.cfg) in order. Each file resolves inside the profile first, then under `cfg/`. Literal `exec` paths start at `cfg/`. The global fixes list loads 79 plugins. Append local additions after the two shared providers.
3. The profile's `confogl.cfg` applies its settings on each map. [CVar Tracking](../plugins/l4d2_cvar_tracking/README.md) reads [KeyValues rules](../plugins/l4d2_cvar_tracking/data/cvar_tracking.txt) when the plugin loads and checks human players across mode changes. The [Left 4 DHooks CFG](../plugins/left4dhooks/cfg/left4dhooks.cfg) disables client addons.
4. Use `!chmatch` to vote for a change, `!rmatch` to vote for a reset or `sm_resetmatch` at the console. `confogl_off.cfg` clears the match settings and ends with `pm_unload_plugins refresh`.

The [refined](cfgogl/refined/) test profile uses a small local `generalfixes.cfg` and no tournament balance settings. It loads BaseCommands so that `sm_cvar` stays available in `server.cfg` on map changes. Run `sm_forcematch refined` by console. It uses the game’s own scoring and stays outside the voting menu. Match autoload remains disabled.

## Shared files and updates

Check the [competitive ConVar providers](../docs/aoc-migration.md#competitive-convar-providers) before copying settings between families. `make validate-cfg` checks these names against the effective plugin lists, including inherited loads and explicit unloads. On a live server, check the Confogl startup count for pending ConVars and compare `confogl_cvarsettings` with the profile.

- Each competitive profile has a `mapinfo.txt`. Load [L4D2Lib](../plugins/l4d2lib/README.md) after Left 4 DHooks and before Confogl, saferoom detection and scoring. The minimal profile uses `configs/l4d2lib/mapinfo.txt`. Keep `mapcvars.txt` in the directory selected by `l4d_mapcvars_configdir`. Smaller ZoneHunters teams reuse the corresponding `zm` files. Promod Elite uses its own [holdout settings](cfgogl/pmelite/holdoutmapinfo.txt).
- Preserve the original plugin order. Promod Elite loads Penalty Bonus before Holdout Bonus. NeoMod unloads Lag Compensation Manager before loading Rock Lag Compensation. Keep one scoring plugin per competitive profile.
- Keep [confogl_rates.cfg](confogl_rates.cfg) as a comment-only compatibility file. The four NextMod profiles skip it. The other 21 menu profiles execute it. Set the server's rates in the [per-map configuration](../docs/server-configuration.md#per-map-settings).
- Reserve [confogl_personalize.cfg](confogl_personalize.cfg) for the operator's [match-only settings](../docs/server-configuration.md#match-only-settings). All 25 menu profiles execute it before Confogl automatically activates server ConVar tracking. Keep `confogl_setcvars` out of the CFG chain. Back up local edits before updating. Refined ships both files without active commands.
- When adding a selectable profile, keep its `confogl.cfg`, `confogl_plugins.cfg`, `confogl_off.cfg` and maps together. Update the manual menu, this table and the profile inventory test. Follow `exec` references before changing shared files that affect several variants.

Run `make validate-cfg` to check the menu, paths, shared files, plugin lists, scoring and reset commands. Packaging checks both actual installation trees. On an isolated Versus server, inspect `pm_protect_list`, `sm plugins list`, `stripper_cfg_path` and the logs before and after a profile change and reset. Check ReadyUp, scoring and both halves with players. Static validation cannot confirm game behavior.

## Credits and source code

[SirPlease and contributors, Competitive Rework at 85139a24](https://github.com/SirPlease/L4D2-Competitive-Rework/tree/85139a242fafc913add3862c7066880b0ed9b991/cfg) supplied the competitive profiles and shared lists. The headers credit Sir (ZoneMod, Retro, ZoneHunters and Apex), robex (NeoMod), Spoon (NextMod), Visor and Derpduck (Acemod Revamped), Jacob, Epilimic, Stabby, CircleSquared and NF (ProMod and Deadman), and the Equilibrium contributors including Visor, Jahze, ProdigySim, Vintik, CanadaRox, Blade, Tabun, Stabby and Sir. Further credits including Forgetest and A1m remain in the original files.

Refined removed stray backslashes before the first comment in `eq/shared_plugins.cfg`, added the two comment-only Confogl files and kept a separate test profile. The [AoC integration](../docs/aoc-migration.md) changed scoring plugin loads and ConVar names while preserving the menu and configured bonus values.

Lechuga provided the four rate presets in [AoC-L4D2-Competitive, revision d2531797](https://github.com/AoC-Gamers/AoC-L4D2-Competitive/tree/d25317977c912900ee65eaa0e3caa013d38c5b7c/left4dead2/cfg/server_rate). Refined retains the rate, interpolation and network pacing values from [Lechuga’s original configuration](https://github.com/lechuga16/aoc_gamers_server), version 2.0. Refined adapted the comments and formatting, moved `fps_max` to `autoexec.cfg` and adjusted [NextBot timing](../docs/tickrate.md) in each rate preset. Refined changed the [door speed multipliers](../docs/door-speed.md) from `1.3` to `1.67` for T100 and from `1.6` to `2.0` for T120. T30 and T60 retain the AoC value of `1.0`. The optional startup and per-map examples follow the AoC layout and reference [SirPlease's server settings](https://github.com/SirPlease/L4D2-Competitive-Rework/blob/85139a242fafc913add3862c7066880b0ed9b991/cfg/server.cfg).

## Licenses and notices

The [repository GPLv3 text](LICENSE) accompanies the original repository files. Profile headers that specify [CC BY-SA 3.0](https://creativecommons.org/licenses/by-sa/3.0/legalcode) retain their attribution and license notices. The corrected Equilibrium file and the four Lechuga presets under `templates/cfg/server_rate/` retain those terms.
