# Changelog

## 1.2.0 — 2026-12-19

- Expose `PlayerSkills_GetSiLifeDamage(infected, survivor)` for current-life damage queries. Reading the counter leaves assists, kill credit and skill classification unchanged.

## 1.1.0 — 2026-12-19

- Classify ranged Hunter pounce kills for Player Stats. Expose `properties/hunter_pounce_kill` on the existing `HunterSkeet` or `HunterKill` event. Competitive credit, ratings and announcements stay unchanged. Install Player Skills and Player Stats 1.1.0 together.

## 1.0.0 — 2026-12-19

- Import the core, public API and translations for shared use across profiles. Install the plugin under `optional/` and load it from each mode’s `shared_plugins.cfg`.
