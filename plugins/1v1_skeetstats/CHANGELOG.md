# 1v1 SkeetStats changelog

**Obsolete in Refined.** The server ZIP excludes this plugin. Use [Player Stats](../l4d2_player_stats/README.md). Keep [1v1](../1v1/README.md) loaded for gameplay and set `sm_stats_1v1 1` for `!skeets` and the end-of-half report.

## 0.1i — 2026-12-26

- Use `READYUP_LIBRARY` for both the initial availability check and subsequent library load and unload callbacks.

## 0.1h — 2026-12-19

- Use ReadyUp’s optional `IsInReady()` native for the frozen-player filter in weapon fire and common infected damage events. Stop tracking `l4d_ready_enabled`. Support loading and unloading ReadyUp during a session.
