# L4D2 Scoremod+ changelog

## 3.0.2 — 2026-12-26

- Expose `L4D2_HYBRID_SCOREMOD_LIBRARY` for library lookups. Share the public enum definitions with the provider.
- Detect MapInfo and ReadyUp through `L4D2LIB_LIBRARY` and `READYUP_LIBRARY` at startup and on library changes.
- The ZIP now ships Scoremod+ as the sole custom scoring provider. Replace the two [retired plugins](../../docs/aoc-migration.md#scoring) with `smplus_mode 0` for legacy scoring or `smplus_mode 2` for Zone. Mode `1` keeps hybrid scoring.

## 3.0.1 — 2026-12-15

- Combined legacy, hybrid and Zone scoring in a single plugin with localized messages, external bonuses, round snapshots and a console breakdown via `sm_mapinfo`.
- Load only `l4d2_hybrid_scoremod.smx`. Set `smplus_mode` to `0`, `1` or `2` and migrate old ConVars using the [profile guide](../../docs/aoc-migration.md#scoring).
- The library now registers as `l4d2_hybrid_scoremod`. Replace individual bonus getters with `SMPlus_FillSnapshot` or `SMPlus_FillClientSnapshot` and recompile consumers.
