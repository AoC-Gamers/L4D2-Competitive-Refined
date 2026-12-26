# [L4D2] No Reload Animation Fix changelog

## 1.8.1 — 2026-12-26

- Expose the existing presence signal as `L4D2_RELOAD_FIX_LIBRARY` in `l4d2_reload_fix.inc`.
- The header supplies the library name for `LibraryExists` checks. It introduces no native calls or forwards.
