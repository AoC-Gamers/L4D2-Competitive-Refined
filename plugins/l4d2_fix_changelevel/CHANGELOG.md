# [L4D2] Fix Changelevel changelog

## 1.3.3 — 2026-12-26

- Expose the existing presence signal as `L4D2_FIX_CHANGELEVEL_LIBRARY` in `l4d2_fix_changelevel.inc`.
- The header supplies the library name for `LibraryExists` checks. It introduces no native calls or forwards.

## 1.3.2 — 2026-12-15

- Register the `l4d2_fix_changelevel` library in `AskPluginLoad2` so consumers can detect the fix with `LibraryExists` and library callbacks. Keep the existing gamedata and a single copy in `fixes/`.
