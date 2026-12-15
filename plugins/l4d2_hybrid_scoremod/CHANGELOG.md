# L4D2 Scoremod+ changelog

## 3.0.1 — 2026-12-15

- Combined legacy, hybrid and Zone scoring in a single plugin with localized messages, external bonuses, round snapshots and a console breakdown via `sm_mapinfo`.
- Load only `l4d2_hybrid_scoremod.smx`. Set `smplus_mode` to `0`, `1` or `2` and migrate old ConVars using the [profile guide](../../docs/aoc-migration.md#scoring).
- The library now registers as `l4d2_hybrid_scoremod`. Replace individual bonus getters with `SMPlus_FillSnapshot` or `SMPlus_FillClientSnapshot` and recompile consumers.
