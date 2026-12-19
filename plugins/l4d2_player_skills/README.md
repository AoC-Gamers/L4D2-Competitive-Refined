# L4D2 Player Skills

Detects special plays and reports Tank and Witch damage. Use `!skills` for a player or `!skills_stats` for team comparisons. Player Stats supplies round boundaries when available. Tank Control EQ is optional.

Build with `make deps-smx` and `make build-smx`. The ZIP installs `optional/l4d2_player_skills.smx` under `competitive/addons/sourcemod/plugins/` and the matching translation file. Keep the [shared load and protection entries](../../cfg/README.md#player-skills-and-stats) together. Consumers use [<l4d2_player_skills>](scripting/include/l4d2_player_skills.inc).

## Credits and source code

- **Author** · lechuga, AoC-Gamers.
- **Source** · [L4D2-Player-Skills at `a662cbc2`](https://github.com/AoC-Gamers/L4D2-Player-Skills/tree/a662cbc262fbe0a55553e7b1425ea67bee425a9d). Refined imports the core, public API and translations. See the [changelog](CHANGELOG.md).

## Licenses and notices

Original code is [GPL-3.0-only](LICENSE). See the upstream [third-party notices](NOTICES.md). Refined uses the shared headers from this repository.

[Metadata](metadata.json)
