# L4D2 Player Stats

Tracks combat, accuracy, support and round MVP/LVP. Use `!mvp`, `!stats_rank`, `!stats_acc` or `!stats_help`. Integrates with Player Skills, ReadyUp and Boss Percent when available.

Build with `make deps-smx` and `make build-smx`. The ZIP installs `optional/l4d2_player_stats.smx` under `competitive/addons/sourcemod/plugins/` and the matching [translation files](translations/) under `competitive/addons/sourcemod/translations/`. Follow the [profile load order](../../cfg/README.md#player-skills-and-stats) in each mode’s `shared_plugins.cfg`. Consumers use [<l4d2_player_stats>](scripting/include/l4d2_player_stats.inc).

## Tank sessions

With [Player Skills 1.2.3](../l4d2_player_skills/README.md), Stats credits survivor damage when Skills finalizes the Tank. The combat and boss detail counters, team total and optional 1v1 Tank damage use the same effective health loss. Hit counts still come from game events. When Skills is missing or disabled, Stats estimates damage from `player_hurt`. This fallback can miss lethal damage if the engine skips the event.

In competitive modes, `!stats_tank` shows one encounter across transfers. The console displays up to eight control turns in groups of four. After finalization, Skills supplies the control times and the rock row shows hits/throws. Local turns show rock hits only. Stats keeps measuring damage dealt by the Tank to survivors under `sm_stats_tank_valid_damage`, along with punches, hittables, incapacitations and deaths for each turn.

## Pin damage report

`sm_stats_damage_report` defaults to `0`. Add `confogl_addcvar sm_stats_damage_report 1` to the individual profile CFG to replace `l4d2_nosey_parker.smx`. Remove the old load. Install both 1.2.0 plugins and the Stats translations together.

With live tracking and announcements enabled, only the pinned survivor sees the damage they dealt to that Hunter, Jockey, Charger or Smoker. A Smoker reports on choke or after a sustained drag. Repeat reports respect `z_ghost_delay_min` and show only new damage. Missing Skills support or zero damage suppresses the message. The 1v1 summary is independent.

## 1v1 report

Player Stats uses the regular MVP/LVP summary by default, including in 1v1. To enable the skeet report in a Versus or Scavenge profile with both team limits set to 1, add this line to its individual CFG.

```cfg
confogl_addcvar sm_stats_1v1 1
```

The survivor side's report replaces the automatic chat summary at the end of each half. Console tables and manual `!mvp` remain available. `!skeets` prints the report on demand. Omit the line in profiles that use the regular summary. Confogl restores the previous setting on unload.

Install [Player Skills 1.2.0](../l4d2_player_skills/README.md#hunter-pounce-kills) alongside Player Stats. Skills supplies normal and hurt skeets and deadstops. Stats counts each accepted event once and hides the skeet line if the Skills library is missing. Each shot or melee swing can score one hit. Pellet accuracy is estimated from damage. The counters follow the survivor side through substitutions and reset with the round snapshot.

| ConVar | Default | Effect |
| --- | --- | --- |
| `sm_stats_1v1` | `0` | Enable skeet tracking, `!skeets` and the 1v1 chat report. |
| `sm_skeetstat_brevity` | `32` | Add flags to hide fields. 1 hides the kills line, 2 common kills, 4 accuracy, 8 skeets and deadstops, 32 melee accuracy and 64 damage. |
| `sm_skeetstat_counttank` | `0` | Include Tank damage in the report. |
| `sm_skeetstat_countwitch` | `0` | Include Witch damage in the report. |

The report respects `sm_stats_tracking` and `sm_stats_accuracy`. Update the SMX and its translations together. Remove any old `1v1_skeetstats.smx` load before enabling Player Stats. Keep `1v1.smx` for gameplay rules.

## Credits and source code

- **Pin damage report** · Adapted from [L4D2 Display Infected HP](../l4d2_nosey_parker/README.md) by Visor and A1m\` at `85139a24`.
- **1v1 report** · Adapted from [Tabun’s SkeetStats](../1v1_skeetstats/README.md) and the translations from SirPlease and contributors at `85139a24`.
- **Author** · lechuga, AoC-Gamers.
- **Source** · [L4D2-Player-Stats at `5837322c`](https://github.com/AoC-Gamers/L4D2-Player-Stats/tree/5837322c5d01cbf910cbbc9cbc13b77ca4dceacd). Refined imports the core, public API and translations. See the [changelog](CHANGELOG.md).

## Licenses and notices

Original code is [GPL-3.0-only](LICENSE). See the upstream [third-party notices](NOTICES.md). Refined uses the shared headers from this repository.

[Metadata](metadata.json)
