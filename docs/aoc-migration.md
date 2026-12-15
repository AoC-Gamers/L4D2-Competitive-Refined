# Migrating from SirPlease and AoC Override

Refined includes the 15 plugins from [AoC Override `0c38a0de`](https://github.com/AoC-Gamers/L4D2-Competitive-Rework-Override/tree/0c38a0de748389822988fa20d13ff1f65e3e7fdc) and compatible Spanish updates for Skill Detection. It builds these sources and their dependencies locally. Each entry below links to the component changelog. The [plugin catalog](plugins.md) lists the installed paths and public headers.

## Updating an existing installation

1. Back up the current installation, including local CFGs, `matchmodes.txt`, translations and custom plugins. Stage the [Refined distribution](installation.md) on a development server.
2. Replace the SirPlease and Override installation steps with the Refined package. Disable post-install edits that rename scoring plugins or inject `smplus_mode`. Keep unrelated server customizations separate.
3. Install binaries, phrases and CFGs together. Keep one copy of each plugin. In particular, keep `fixes/l4d_votepoll_fix.smx` and remove a stale copy at the plugin root. Keep `gamedata/l4d2_fix_changelevel.txt` with its fix.
4. Review generated `cfg/sourcemod/` settings. Match Vote defaults to `mv_maxplayers -1` and restores the server slot count. Existing files may still force `30`. Caster System keeps entries in memory. Review `caster_selfreg`, `caster_whitelist` and `caster_addons` before admitting players. Reapply any required account entries after a reload.
5. Rebuild external consumers of changed APIs before enabling them. Refined keeps the stock match menu and ships no AoC account lists or credentials.

## Scoring

The bundled Versus profiles use just `optional/l4d2_hybrid_scoremod.smx`. Choose one mode with `confogl_addcvar smplus_mode <value>` per resolved profile. The smaller team variants inherit their family settings.

| Mode | Profiles | Previous provider |
| --- | --- | --- |
| `0` legacy | Apex, Deadman, Promod Elite | `l4d2_scoremod.smx` |
| `1` hybrid | Acemod RV, Equilibrium | `l4d2_hybrid_scoremod.smx` |
| `2` Zone | ZoneMod, ZoneMod Retro, ZoneHunters, NeoMod, NextMod | `l4d2_hybrid_scoremod_zone.smx` |

The two older standalone binaries remain in `optional/` for custom configurations. Never load multiple scoring providers together. The standalone Zone plugin advertises the same library name as Scoremod+ but lacks its snapshot API. SpecHUD needs the unified provider to display the new bonus panel.

For custom profiles, keep the previous numerical values and migrate the following names. Leave `confogl_SM_enable` alone. It belongs to Confogl’s internal scoring module.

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

The import keeps Refined’s current Left 4 DHooks and L4D2 Utilities headers. [Colors](../libraries/colors/README.md) includes the two AoC statement terminators. The current Skill Detection plugin uses different argument lists for nine phrases, so its format definitions take precedence. The historical `l4d2_scoremod.phrases.txt` files have no consumer in this build. The unified plugin loads `l4d2_hybrid_scoremod.phrases.txt`.

## Verification

Run `make validate-cfg`, `make deps`, `make package` and `make validate-artifact`. On an isolated development server, start Apex, Equilibrium and ZoneMod separately. Verify `smplus_mode`, `sm_mapinfo`, score changes across both halves and the spectator panel. Reset the match between runs. Check a caster reconnect, an AFK survivor bot during transition, an infected disconnect, a Tank handoff, a vote and a return to the default plugins. Test co-op readiness separately. Inspect the SourceMod error log for missing natives, translations and invalid client indices.
