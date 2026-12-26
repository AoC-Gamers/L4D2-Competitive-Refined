# L4D(2) map-based convar loader changelog

## 0.1.2 — 2026-12-26

- Use `CONFOGL_LIBRARY` for both the initial availability check and subsequent library load and unload callbacks.

## 0.1.1 — 2026-12-19

- Apply map overrides after the profile is ready. Remove them before restoring profile settings and ignore directory changes during teardown.
