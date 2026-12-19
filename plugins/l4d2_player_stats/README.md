# L4D2 Player Stats

Tracks combat, accuracy, support and round MVP/LVP. Use `!mvp`, `!stats_rank`, `!stats_acc` or `!stats_help`. Integrates with Player Skills, ReadyUp and Boss Percent when available.

Build with `make deps-smx` and `make build-smx`. The ZIP installs `optional/l4d2_player_stats.smx` under `competitive/addons/sourcemod/plugins/` and the matching translation file. Keep the [shared load and protection entries](../../cfg/README.md#player-skills-and-stats) together. Consumers use [<l4d2_player_stats>](scripting/include/l4d2_player_stats.inc).

## Credits and source code

- **Author** · lechuga, AoC-Gamers.
- **Source** · [L4D2-Player-Stats at `5837322c`](https://github.com/AoC-Gamers/L4D2-Player-Stats/tree/5837322c5d01cbf910cbbc9cbc13b77ca4dceacd). Refined imports the core, public API and translations. See the [changelog](CHANGELOG.md).

## Licenses and notices

Original code is [GPL-3.0-only](LICENSE). See the upstream [third-party notices](NOTICES.md). Refined uses the shared headers from this repository.

[Metadata](metadata.json)
