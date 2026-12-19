# Changelog

## 1.1.0 — 2026-12-19

- Integrate the SkeetStats 1v1 report, `!skeets`, three `sm_skeetstat_*` settings and four languages. Reuse the shared `[Stats]` prefix on every 1v1 line. Enable the report per profile with `confogl_addcvar sm_stats_1v1 1`. It replaces the automatic chat summary in 1v1 Versus and Scavenge while retaining console tables and manual commands. The default is off.
- Read normal and hurt skeets and deadstops from Player Skills 1.1.0. Remove the separate jump timer and shove detection. Update both plugins together.

## 1.0.1 — 2026-12-19

- Import the core, public API and translations for shared use across profiles. Install the plugin under `optional/` and load it from each mode’s `shared_plugins.cfg`. Use the current Player Skills enum name `L4D2ApiSkill_JockeyHighLeap` for the Jockey filter.
