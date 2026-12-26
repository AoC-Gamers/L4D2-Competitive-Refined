# L4D2 Survivor Progress changelog

**Obsolete in Refined.** The server ZIP excludes this plugin. Use [Boss Percents](../l4d_boss_percent/README.md). Version 3.4.0 handles both `!cur` and `!current`. Remove the separate Current load and install the full [Boss Percents translations directory](../l4d_boss_percent/translations/).

## 2.0.8 — 2026-12-23

- Move the progress commands into Boss Percents 3.4.0. The archived source uses the same survivor flow calculation.
- Use Left4DHooks to select the leading survivor and read the map flow once per command. Keep the current position when survivors backtrack.
- Apply `versus_boss_buffer` only in Versus. Coop uses the same flow scale as Boss Percents.
- Report unavailable progress when there is no valid living leader or usable navigation data. Limit valid percentages to 0–100 and check for `versus_boss_buffer` at startup.
