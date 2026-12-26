# Scavenge GameMode changelog

## 1.2.5 — 2026-12-26

- Use `CONFOGL_LIBRARY` and `READYUP_LIBRARY` for both the initial availability check and subsequent library load and unload callbacks.

## 1.2.4 — 2026-12-19

- Defer profile limits until Scavenge is configured. Preserve the original class limits through mode votes and restore them on exit.

## 1.2.3 — 2026-12-19

- Keep the ReadyUp title set by the ScavOgl profile during votes. Track the selected rules independently of the title and remove `sm_scavenge_gamemode_forcename`.

## 1.2.2 — 2026-12-19

- Leave the ReadyUp title untouched when the plugin unloads. The shared ScavOgl shutdown CFG clears it after `confogl_resetcvars`.
