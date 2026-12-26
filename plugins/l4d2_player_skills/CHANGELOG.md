# Changelog

## 1.2.2 — 2026-12-26

- Keep Tank damage and control history across aborted deaths during transfers, including direct passes without Tank Control EQ.
- Reconcile `TankControl_OnTankEnded` with `player_death` once per Tank. Preserve survivor kill credit and let the round lifecycle determine wipes and escapes.

## 1.2.1 — 2026-12-26

- Use the required Left 4 DHooks natives directly for game mode and safe area checks. Keep one pending update for mode changes and Player Stats transitions.
- Share the public skill types with the provider without a dependency on its own SMX. Document the infected and survivor indices for `PlayerSkills_GetSiLifeDamage`.
- Use this provider for skill announcements and Tank and Witch damage reports. The [standalone reporters](../../docs/plugins.md#historical-plugins-11) remain archived.

## 1.2.0 — 2026-12-19

- Expose `PlayerSkills_GetSiLifeDamage(infected, survivor)` for current-life damage queries. Reading the counter leaves assists, kill credit and skill classification unchanged.

## 1.1.0 — 2026-12-19

- Classify ranged Hunter pounce kills for Player Stats. Expose `properties/hunter_pounce_kill` on the existing `HunterSkeet` or `HunterKill` event. Competitive credit, ratings and announcements stay unchanged. Install Player Skills and Player Stats 1.1.0 together.

## 1.0.0 — 2026-12-19

- Import the core, public API and translations for shared use across profiles. Install the plugin under `optional/` and load it from each mode’s `shared_plugins.cfg`.
