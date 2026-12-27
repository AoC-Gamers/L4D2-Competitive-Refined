# Scavenge GameMode changelog

## 1.2.10 — 2026-12-26

- Add 27 languages for all 14 phrases. Install the updated `translations/` directory to cover all 33 SourceMod language codes.

## 1.2.9 — 2026-12-26

- Translate the mode menu for its viewer and resolve the shared vote result before display. Install the updated translations with the plugin.

## 1.2.8 — 2026-12-26

- Clarify messages about Scavenge mode selection and voting restrictions. Install the updated Simplified Chinese, Brazilian Portuguese, Japanese and Korean phrase files with the plugin.

## 1.2.7 — 2026-12-26

- Revise the Spanish wording for Scavenge mode selection and voting restrictions. Install the updated Spanish phrase file with the plugin.

## 1.2.6 — 2026-12-26

- Complete the Japanese, Korean and Brazilian Portuguese translations. Install the full translations directory with the plugin.

## 1.2.5 — 2026-12-26

- Use `CONFOGL_LIBRARY` and `READYUP_LIBRARY` for both the initial availability check and subsequent library load and unload callbacks.

## 1.2.4 — 2026-12-19

- Defer profile limits until Scavenge is configured. Preserve the original class limits through mode votes and restore them on exit.

## 1.2.3 — 2026-12-19

- Keep the ReadyUp title set by the ScavOgl profile during votes. Track the selected rules independently of the title and remove `sm_scavenge_gamemode_forcename`.

## 1.2.2 — 2026-12-19

- Leave the ReadyUp title untouched when the plugin unloads. The shared ScavOgl shutdown CFG clears it after `confogl_resetcvars`.
