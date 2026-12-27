# L4D2 Scoremod+ changelog

## 3.0.8 — 2026-12-26

- Use the competitive term wipe in the round summary. Install the updated phrase files with the plugin.

## 3.0.7 — 2026-12-26

- Add 27 languages for all 21 phrases. Install the updated `translations/` directory to cover all 33 SourceMod language codes.

## 3.0.6 — 2026-12-26

- Align bonus labels with the spectator HUD. Install the updated Simplified Chinese, Brazilian Portuguese and Korean phrase files with the plugin.

## 3.0.5 — 2026-12-26

- Use consistent terminology for wipes, pills and scoring bonuses. Install the updated Spanish phrase file with the plugin.

## 3.0.4 — 2026-12-26

- Complete the Simplified Chinese, Japanese, Korean and Brazilian Portuguese translations. Translate remaining English labels in the Spanish catalog. Install the full translations directory with the plugin.

## 3.0.3 — 2026-12-26

- Translate bonus summaries and survivor status for each recipient. Snapshots use the server language. Install the base and Spanish phrase files with the plugin.

## 3.0.2 — 2026-12-26

- Expose `L4D2_HYBRID_SCOREMOD_LIBRARY` for library lookups. Share the public enum definitions with the provider.
- Detect MapInfo and ReadyUp through `L4D2LIB_LIBRARY` and `READYUP_LIBRARY` at startup and on library changes.
- The ZIP now ships Scoremod+ as the sole custom scoring provider. Replace the two [retired plugins](../../docs/aoc-migration.md#scoring) with `smplus_mode 0` for legacy scoring or `smplus_mode 2` for Zone. Mode `1` keeps hybrid scoring.

## 3.0.1 — 2026-12-15

- Combined legacy, hybrid and Zone scoring in a single plugin with localized messages, external bonuses, round snapshots and a console breakdown via `sm_mapinfo`.
- Load only `l4d2_hybrid_scoremod.smx`. Set `smplus_mode` to `0`, `1` or `2` and migrate old ConVars using the [profile guide](../../docs/aoc-migration.md#scoring).
- The library now registers as `l4d2_hybrid_scoremod`. Replace individual bonus getters with `SMPlus_FillSnapshot` or `SMPlus_FillClientSnapshot` and recompile consumers.
