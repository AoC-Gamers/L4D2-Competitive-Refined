# Migrating from SirPlease and AoC Override

Refined originally imported the 15 plugins from [AoC Override `0c38a0de`](https://github.com/AoC-Gamers/L4D2-Competitive-Rework-Override/tree/0c38a0de748389822988fa20d13ff1f65e3e7fdc) and compatible Spanish updates for Skill Detection. The version table records that import. Some sources now remain only for reference. Each entry below links to the component changelog. The [plugin catalog](plugins.md) lists the installed paths and public headers.

## AoC game modes

Refined now ships [PracticeOgl, ScavOgl, SuperVanilla, Tier1 ZoneMod and WitchParty](../cfg/README.md#competitive-profiles). Remove separate downloads and mode-specific installation hooks when switching to a package that includes these families. Merge any local Match Vote menu separately. For PracticeOgl 1v1, replace `pr1v1` with `practiceogl` in local menus, autoload settings and commands. The profile and its shared files now live together in `cfg/cfgogl/practiceogl/`. Other profile IDs stay the same.

Keep native scoring for these modes, including WitchParty’s Penalty Bonus integration. Load Player Skills and Player Stats through each mode’s `shared_plugins.cfg` and remove obsolete Confogl client tracking commands. Install ScavOgl’s resources alongside Refined’s Source Scramble extension.

## Updating an existing installation

1. Back up the current installation, including local CFGs, `matchmodes.txt`, translations and custom plugins. Stage the [Refined distribution](installation.md) on a development server.
2. Replace the SirPlease and Override installation steps with the Refined package. Disable post-install edits that rename scoring plugins or inject `smplus_mode`. Keep unrelated server customizations separate.
3. Install binaries, phrases and CFGs together. Keep one copy of each plugin. In particular, keep `fixes/l4d_votepoll_fix.smx` and remove a stale copy at the plugin root. Keep `gamedata/l4d2_fix_changelevel.txt` with its fix.
4. Review generated `cfg/sourcemod/` settings. Match Vote defaults to `mv_maxplayers -1` and restores the server slot count. Existing files may still force `30`. Caster System keeps entries in memory. Review `caster_selfreg`, `caster_whitelist` and `caster_addons` before admitting players. Reapply any required account entries after a reload.
5. Rebuild external consumers of changed APIs before enabling them. Refined keeps the stock match menu and ships no AoC account lists or credentials.

## Player Skills and Stats

Refined installs both providers in `plugins/optional/`. Keep Skills before Stats in the mode’s `shared_plugins.cfg`. Remove both from `cfg/sharedplugins.cfg` and `cfg/protectedplugins.cfg`, then move any old copies out of `plugins/custom/` before restarting. This prevents SourceMod from loading a second copy at startup. The following sources remain in the repository for reference. Remove their loads from private profiles and move stale binaries outside the active plugin tree after backing them up.

| Current provider | Retired plugins | Settings to drop |
| --- | --- | --- |
| Player Skills | `l4d2_skill_detect`, `l4d2_stats` | `sm_skill_report_enable`, `sm_skill_report_crow`, `sm_skill_report_drawcrow` |
| Player Skills | `l4d_tank_damage_announce`, `l4d_witch_damage_announce` | `l4d_tankdamage_enabled` |
| Player Stats | `l4d2_playstats`, `survivor_mvp`, `1v1_skeetstats`, `l4d2_nosey_parker` | `sm_survivor_mvp_brevity`, `sm_survivor_mvp_brevity_latest`, `sm_stats_autoprint_vs_round` |

Keep [Jockey Skeet](../plugins/l4d2_jockey_skeet/README.md) in the Equilibrium and Acemod RV shared plugin lists. It enforces the original `z_leap_damage_interrupt 215` rule. Set `jockey_skeet_report 0` in both shared settings files so only Player Skills announces the kill. When updating a previous Refined installation, install the optional SMX and merge both CFG changes together.

Update external mode packages together with Refined. Disable separate installers for these two providers. Merge [profile loads](../cfg/README.md#player-skills-and-stats) into preserved CFGs. Remove `1v1_skeetstats.smx` from 1v1 profiles when upgrading Player Skills and Player Stats to 1.2.0. Install both plugins and their translations together. Player Stats now owns `!skeets` and the `sm_skeetstat_*` settings. Add `confogl_addcvar sm_stats_1v1 1` to each preserved 1v1 profile that needs the skeet report. Keep `1v1.smx` for gameplay rules and `l4d2_tank_announce` for the Tank spawn sound in profiles that use them.

Replace each `l4d2_nosey_parker.smx` load with `confogl_addcvar sm_stats_damage_report 1` in the corresponding individual profile CFG. The report uses the [current-life damage native](../plugins/l4d2_player_skills/README.md#damage-per-infected-life) from Skills 1.2.0.

Migrate consumers of `PLAYSTATS_*`, `SURVMVP_*` and Skill Detect forwards to the [Skills](../plugins/l4d2_player_skills/scripting/include/l4d2_player_skills.inc) and [Stats](../plugins/l4d2_player_stats/scripting/include/l4d2_player_stats.inc) APIs. Review bindings for the retired aliases `!acc`, `!ff`, `!skill`, `!stats`, `!stats_auto` and `!mvpme`.

## Competitive ConVar providers

When merging local CFGs, check which plugins the profile actually loads. Remove obsolete declarations from local overrides to avoid unknown commands and pending registrations in Confogl.

| Setting in older CFGs | Current behavior |
| --- | --- |
| `confogl_waterslowdown`, `confogl_slowdown_factor` | Load [L4D2 Water Slowdown](../plugins/l4d2_water_slowdown/README.md) after Confogl in Deadman and ProMod Elite. Remove both settings from other profiles unless they load this plugin. |
| `confogl_password`, `confogl_password_reloaded` | Confogl 3.0.0 removes PasswordSystem. Configure access independently before updating. The engine's `sv_password` is unchanged. |
| `confogl_remove_parachutist`, `confogl_disable_ghost_hurt`, `confogl_erdata_reload` | Drop these commands and any obsolete `configs/confogl/entityremove.txt` file. Review custom entity changes in Stripper. |
| `confogl_limit_sniper` | Review the weapon limits plugin and the profile's existing limits. |
| `confogl_match_allowvoting` | [Match Vote](../plugins/match_vote/README.md) controls `sm_match`, `sm_chmatch` and `sm_rmatch` through `sm_match_vote_enabled` (default `1`). Set it and the minimum player count (`sm_match_player_limit`) in `cfg/sourcemod/match_vote.cfg`. SourceMod runs this file after `server.cfg`. Deadman inherits these settings. |
| `confogl_match_checkversion` | Remove the line. The current Confogl match module has no version check setting. |
| `confogl_boss_unprohibit` | [Boss Spawning Fix](../plugins/bossspawningfix/README.md) uses `l4d_obey_boss_spawn_cvars` and `l4d_obey_boss_spawn_except_static`. The 25 SirPlease profiles already set both to `1`. |
| `confogl_ghost_warp`, `confogl_ghost_warp_reload` | [Infected Warp](../plugins/l4d2_ghost_warp/README.md) uses `l4d2_ghost_warp_flag` and `l4d2_ghost_warp_delay`. Deadman keeps command-only warp (`1`) with a 0.45 second delay. The optional button is secondary attack. Reload has no equivalent. |
| `hc_bridge_car_damage` | [Hittable Control](../plugins/l4d2_hittable_control/README.md) has no bridge-only setting. Deadman keeps `hc_car_standing_damage 100.0` and inherits the default `hc_gauntlet_finale_multiplier` of `0.25`. Changing either would affect more than bridge cars. |
| `l4d2_tank_bypass_extra_flow` | [Tank Horde Monitor](../plugins/l4d2_tank_horde_monitor/README.md) still provides this setting. Keep `1500` in ZoneMod, ZoneHunters, their smaller team variants and ZoneRetro. NeoMod omits the plugin and the setting. |

## Survivor progress and Tank selection

[Boss Percents](../plugins/l4d_boss_percent/README.md) 3.4.0 provides `!cur` and `!current`. Remove `current.smx` from custom load lists and install the four Boss Percents translations. Deploy [Tank Control](../plugins/l4d_tank_control_eq/README.md) 0.1.4 with [L4D2Lib](../plugins/l4d2lib/README.md) 3.4.5. Tank Control tracks transfers and consults Boss Percents before announcing a selection. L4D2Lib now provides MapInfo only.

## Scoring

The 14 AoC profiles retain native scoring. The 25 SirPlease profiles use `optional/l4d2_hybrid_scoremod.smx`. Choose one mode with `confogl_addcvar smplus_mode <value>` per resolved profile. The smaller team variants inherit their family settings.

| Mode | Profiles | Previous provider |
| --- | --- | --- |
| `0` legacy | Apex, Deadman, Promod Elite | `l4d2_scoremod.smx` |
| `1` hybrid | Acemod RV, Equilibrium | `l4d2_hybrid_scoremod.smx` |
| `2` Zone | ZoneMod, ZoneMod Retro, ZoneHunters, NeoMod, NextMod | `l4d2_hybrid_scoremod_zone.smx` |

The ZIP excludes the two [obsolete standalone providers](plugins.md#historical-plugins-11). Replace their loads in custom profiles and remove old copies when updating an existing installation. The standalone Zone plugin advertises the same library name as Scoremod+ but lacks its snapshot API. SpecHUD needs the unified provider to display the new bonus panel.

For custom profiles, keep the previous numerical values and migrate the following names. Remove `confogl_SM_enable` and other `confogl_SM_*` settings. Confogl 3.0.0 removed its internal scoring module. The 25 SirPlease profiles already use Scoremod+.

| Previous name | Current name |
| --- | --- |
| `sm2_bonus_per_survivor_multiplier` | `smplus_bonus_per_survivor_multiplier` |
| `sm2_permament_health_proportion` | `smplus_permanent_health_proportion` |
| `sm2_pills_hp_factor`, `sm2_pills_max_bonus` | `smplus_pills_hp_factor`, `smplus_pills_max_bonus` |
| `SM_enable` | `smplus_legacy_enable` |
| `SM_healthbonusratio`, `SM_survivalbonusratio` | `smplus_legacy_health_bonus_ratio`, `smplus_legacy_survival_bonus_ratio` |
| `SM_tempmulti_incap_0` through `_2` | `smplus_legacy_temp_multi_incap_0` through `_2` |
| `SM_first_aid_heal_percent` | `smplus_legacy_first_aid_heal_percent` |
| `SM_pain_pills_health_value` | `smplus_legacy_pain_pills_health_value` |
| `SM_adrenaline_health_buffer` | `smplus_legacy_adrenaline_health_buffer` |
| `SM_mapmulti`, `SM_custommaxdistance` | `smplus_legacy_map_multi`, `smplus_legacy_custom_max_distance` |

## Consumer changes

- [Caster System](../plugins/caster_system/scripting/include/caster_system.inc) uses Steam AccountIDs. Replace client-index lookups with `bCaster(accountId, CasterSystemAction_Get)`. Update registration callbacks to `OnCaster` and `OffCaster`. [SteamIDTools 4.0.0](../libraries/steamidtools/README.md) is a compile-time dependency.
- [Scoremod+](../plugins/l4d2_hybrid_scoremod/scripting/include/l4d2_hybrid_scoremod.inc) exposes `SMPlus_GetMode`, team and client snapshots, external bonuses and score forwards. Replace the six individual `SMPlus_Get*Bonus` getters.
- [Match Vote](../plugins/match_vote/scripting/include/match_vote.inc) allows integrations to filter both menu display and vote execution. [Team Shuffle](../plugins/l4d2_fix_team_shuffle/scripting/include/l4d2_fix_team_shuffle.inc) reports when moving clients is safe. [Fix Changelevel](../plugins/l4d2_fix_changelevel/README.md) exposes a presence-only library.
- [Boss Percents](../plugins/l4d_boss_percent/scripting/include/l4d2_boss_percents.inc) announces stored changes. [Tank Control](../plugins/l4d_tank_control_eq/scripting/include/l4d_tank_control_eq.inc) distinguishes a Tank’s identity from its current controller.

## Imported versions

| Component | Previous Refined | AoC source | Integrated |
| --- | --- | --- | --- |
| [autopause](../plugins/autopause/CHANGELOG.md) | 2.4.1 | 2.4.1 | 2.4.2 |
| [caster_assister](../plugins/caster_assister/CHANGELOG.md) | 2.3.1 | 2.3.1 | 2.3.2 |
| [caster_system](../plugins/caster_system/CHANGELOG.md) | 1.0.1 | 2.0 | 2.0.1 |
| [l4d2_character_fix](../plugins/l4d2_character_fix/CHANGELOG.md) | 0.2.1 | 0.2.1 | 0.2.2 |
| [l4d2_fix_changelevel](../plugins/l4d2_fix_changelevel/CHANGELOG.md) | 1.3 | 1.3.1 | 1.3.2 |
| [l4d2_fix_team_shuffle](../plugins/l4d2_fix_team_shuffle/CHANGELOG.md) | 1.0.1 | 1.1.0 | 1.1.1 |
| [l4d2_hybrid_scoremod](../plugins/l4d2_hybrid_scoremod/CHANGELOG.md) | 2.2.7 | 3.0.0 | 3.0.1 |
| [l4d_boss_percent](../plugins/l4d_boss_percent/CHANGELOG.md) | 3.2.8 | 3.2.7 | 3.3.0 |
| [l4d_tank_control_eq](../plugins/l4d_tank_control_eq/CHANGELOG.md) | 0.0.30 | 0.0.28 | 0.1.0 |
| [l4d_tank_damage_announce](../plugins/l4d_tank_damage_announce/CHANGELOG.md) | 0.6.7 | 0.6.7 | 0.6.8 |
| [l4d_votepoll_fix](../plugins/l4d_votepoll_fix/CHANGELOG.md) | 1.3 | 1.3 | 1.3.1 |
| [match_vote](../plugins/match_vote/CHANGELOG.md) | 1.5.1 | 1.4 | 1.6.0 |
| [readyup](../plugins/readyup/CHANGELOG.md) | 10.3.1 | 10.2.6 | 10.3.2 |
| [spechud](../plugins/spechud/CHANGELOG.md) | 3.9.2 | 3.9.0 | 3.10.0 |
| [specrates](../plugins/specrates/CHANGELOG.md) | 1.3 | 1.3 | 1.3.1 |
| [l4d2_skill_detect](../plugins/l4d2_skill_detect/CHANGELOG.md) | 1.1.3 | Translation only | 1.1.4 |

The import keeps Refined’s current Left 4 DHooks and L4D2 Utilities headers. [Colors](../libraries/colors/README.md) includes the two AoC statement terminators. The archived Skill Detection plugin uses different argument lists for nine phrases, so the original merge kept its format definitions. The historical `l4d2_scoremod.phrases.txt` files have no consumer in this build. The unified plugin loads `l4d2_hybrid_scoremod.phrases.txt`.

## Verification

Run `make validate-cfg`, `make deps`, `make package` and `make validate-artifact`. On an isolated development server, start Apex, Equilibrium and ZoneMod separately. Verify `smplus_mode`, `sm_mapinfo`, score changes across both halves and the spectator panel. Reset the match between runs. Check a caster reconnect, an AFK survivor bot during transition, an infected disconnect, a Tank handoff, a vote and a return to the default plugins. Test co-op readiness separately. Inspect the SourceMod error log for missing natives, translations and invalid client indices.
