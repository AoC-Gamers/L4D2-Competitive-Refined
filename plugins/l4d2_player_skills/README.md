# L4D2 Player Skills

Detects special plays and reports Tank and Witch damage. Use `!skills` for a player or `!skills_stats` for team comparisons. Player Stats supplies round boundaries when available. Tank Control EQ is optional.

Build with `make deps-smx` and `make build-smx`. The ZIP installs `optional/l4d2_player_skills.smx` under `competitive/addons/sourcemod/plugins/` and the matching [translation files](translations/) under `competitive/addons/sourcemod/translations/`. Follow the [profile load order](../../cfg/README.md#player-skills-and-stats) in each mode’s `shared_plugins.cfg`. Consumers use [<l4d2_player_skills>](scripting/include/l4d2_player_skills.inc).

## Tank transfers and deaths

Tank contributions measure the combat health lost on each hit. Incapacitation ends combat health even when the Tank remains alive during its death animation. Damage from the environment stays unassigned, so survivor contributions can total less than the Tank’s maximum health.

An aborted `player_death` during a pass leaves the Tank session open. Without Tank Control EQ, Player Skills follows the replacement through Left 4 DHooks and confirms the new controller in game. With Tank Control EQ, `TankControl_OnTankEnded` can confirm a death even if the old controller has disconnected. Player Skills waits one frame for a matching game event before closing without killer credit. The round lifecycle still determines wipes and escapes.

## Damage per infected life

`PlayerSkills_GetSiLifeDamage(infected, survivor)` reads the damage attributed to that survivor during the special infected's current life. Pass client indexes. The native returns zero outside live play, for invalid clients, dead infected, Tanks or missing damage. It leaves the counters intact. [Player Stats](../l4d2_player_stats/README.md#pin-damage-report) queries this native on capture.

## Hunter pounce kills

Player Skills 1.1.0 classifies a Hunter killed by bullets or buckshot during a jump. The Hunter counts as hurt if its health at takeoff was below `z_pounce_damage_interrupt`. This classification follows the [1v1 SkeetStats](../1v1_skeetstats/README.md) rule from Tabun.

The existing `HunterSkeet` or `HunterKill` event carries `properties/hunter_pounce_kill` (`L4D2ApiHunterPounceKill`). A missing key or 0 means no qualifying kill, 1 means normal and 2 means hurt. Only one event owns the death. Consumers can still use `HunterDeadstop` for interrupted jumps. The [Player Stats report](../l4d2_player_stats/README.md#1v1-report) consumes these events.

## Credits and source code

- **Author** · lechuga, AoC-Gamers.
- **Source** · [L4D2-Player-Skills at `a662cbc2`](https://github.com/AoC-Gamers/L4D2-Player-Skills/tree/a662cbc262fbe0a55553e7b1425ea67bee425a9d). Refined imports the core, public API and translations. See the [changelog](CHANGELOG.md).

## Licenses and notices

Original code is [GPL-3.0-only](LICENSE). See the upstream [third-party notices](NOTICES.md). Refined uses the shared headers from this repository.

[Metadata](metadata.json)
