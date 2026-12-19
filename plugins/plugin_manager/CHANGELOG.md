# Plugin Manager changelog

## 1.2.1 — 2026-12-19

- Provide the shared PM_OverrideConVar stock for temporary settings. Keep the first value until the owning plugin restores it.

## 1.2.0 — 2026-12-19

- Add `pm_protect_shared` to protect active load entries from the global `cfg/sharedplugins.cfg` during normal and refresh unloads. The shipped configuration enables it. `pm_protect_list` shows the combined list without duplicate paths.

## 1.1.0 — 2026-12-19

- Add an in-memory ConVar handoff for plugin replacement. Restore unclaimed values on timeout or unload. Install this version with Confogl 3.1.0 for selective restoration during profile changes.
