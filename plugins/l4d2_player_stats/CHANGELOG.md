# Changelog

## 1.2.11 — 2026-12-27

- Restore the original Spanish messages and the Brazilian Portuguese and Simplified Chinese damage and duel reports. Match the original MVP and LVP labels across chat and console, clarify 1v1 stats and distinguish round and half commands in the translated help. Install the updated translations with the plugin.
- Shorten command help and table labels so item counts, damage and other metrics fit their columns and retain their units.

## 1.2.10 — 2026-12-26

- Clarify round summaries, Scavenge halves, Survival attempts and command help. Install the updated phrase files with the plugin.

## 1.2.9 — 2026-12-26

- Add 27 languages for all 199 phrases. Install the updated `translations/` directory to cover all 33 SourceMod language codes.

## 1.2.8 — 2026-12-26

- Use the console viewer’s language for round duration and MVP damage.

## 1.2.7 — 2026-12-26

- Clarify SI and CI kills, FF, chip skeets and weapon names in round and duel reports. Install the updated Simplified Chinese, Brazilian Portuguese, Japanese and Korean phrase files with the plugin.

## 1.2.6 — 2026-12-26

- Align Spanish stat labels with Player Skills, shorten command help and clarify SI, CI, FF, chip and wipe reports. Install the updated Spanish phrase file with the plugin.

## 1.2.5 — 2026-12-26

- Complete the Simplified Chinese, Japanese, Korean and Brazilian Portuguese translations. Translate remaining English labels in the Spanish catalog. Install the full translations directory with the plugin.

## 1.2.4 — 2026-12-26

- Translate weapon names in the accuracy report for the viewer. Remove unused format arguments from the pipe bomb total. Install the base and Spanish phrase files with the plugin.

## 1.2.3 — 2026-12-26

- Move Spanish messages and the available Chinese and Portuguese messages to `translations/es/`, `translations/chi/` and `translations/pt/`. Install these folders with the English base file.

## 1.2.2 — 2026-12-26

- Credit effective survivor damage from finalized Player Skills Tank sessions once across combat, boss detail, team totals and the optional 1v1 Tank score. Keep local damage tracking when Skills is absent or disabled.
- Count Tank encounters by session. Follow player and bot handoffs, ignore aborted deaths and close the session on a real death regardless of the killer.
- Match local offensive stats to the control history from Skills. Show up to eight turns in `!stats_tank`, including control time and rock hits per throw.
- Accept Tank sessions finalized by Skills during the round-end notification before printing the half summary. Reject callbacks outside that round and map.

## 1.2.1 — 2026-12-26

- Read the game mode directly from the required Left 4 DHooks provider. Keep the existing trace flags and optional ReadyUp checks when refreshing a round.
- Check `CONFOGL_LIBRARY`, `READYUP_LIBRARY` and `L4D2_BOSS_PERCENTS_LIBRARY` at startup, on late load and when providers change.
- Share the statistics types with the provider without declaring a dependency on itself.

## 1.2.0 — 2026-12-19

- Integrate private pin damage reports from Nosey Parker. Set `sm_stats_damage_report 1` to show the survivor how much damage they dealt to their attacker. Requires Player Skills 1.2.0 or later. Disabled by default.

## 1.1.0 — 2026-12-19

- Integrate the SkeetStats 1v1 report, `!skeets`, three `sm_skeetstat_*` settings and four languages. Reuse the shared `[Stats]` prefix on every 1v1 line. Enable the report per profile with `confogl_addcvar sm_stats_1v1 1`. It replaces the automatic chat summary in 1v1 Versus and Scavenge while retaining console tables and manual commands. The default is off.
- Read normal and hurt skeets and deadstops from Player Skills 1.1.0. Remove the separate jump timer and shove detection. Update both plugins together.

## 1.0.1 — 2026-12-19

- Import the core, public API and translations for shared use across profiles. Install the plugin under `optional/` and load it from each mode’s `shared_plugins.cfg`. Use the current Player Skills enum name `L4D2ApiSkill_JockeyHighLeap` for the Jockey filter.
