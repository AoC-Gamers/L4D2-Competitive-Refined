# L4D HOTs changelog

## 2.4.2 — 2026-12-26

- Use `CONFOGL_LIBRARY` for both the initial availability check and subsequent library load and unload callbacks.

## 2.4.1 — 2026-12-19

- Preserve the server values and flags for pills and adrenaline. Stop the corresponding event hooks when healing over time is disabled and release both overrides before profile cleanup.
