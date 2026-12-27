# Call Vote Manager changelog

## 2.2.29 — 2026-12-26

- Clarify vote initiators and when another vote can start. Install the updated phrase files with the plugin.

## 2.2.28 — 2026-12-26

- Add 27 languages for all 45 phrases. Install the updated `translations/` directory to cover all 33 SourceMod language codes.

## 2.2.27 — 2026-12-26

- Localize the shared Localizer progress notices and consumer details. Install the updated translations with the plugin.

## 2.2.26 — 2026-12-26

- Clarify messages about vote announcements, eligibility and cooldowns. Install the updated Simplified Chinese, Brazilian Portuguese, Japanese and Korean phrase files with the plugin.

## 2.2.25 — 2026-12-26

- Revise the Spanish wording for vote announcements, eligibility and cooldowns. Install the updated Spanish phrase files with the plugin.

## 2.2.24 — 2026-12-26

- Complete the Simplified Chinese, Japanese, Korean and Brazilian Portuguese translations. Install the full translations directory with the plugin.

## 2.2.23 — 2026-12-26

- Move Spanish messages for both Call Vote phrase files to `translations/es/`. Install both Spanish files alongside their English counterparts.

## 2.2.22 — 2026-12-21

- Install `callvote_manager.smx` in `plugins/fixes/` for automatic startup. Remove the previous copy in `plugins/optional/` before restarting.

## 2.2.21 — 2026-12-21

- Release Localizer resources on match unload without removing an inactive ConVar hook.

## 2.2.20 — 2026-12-21

- Require the `callvote_core` library from the updated Call Vote Core provider.

## 2.2.19 — 2026-12-21

- Initialize the logger with local ConVars and read its mode and mask directly for configuration diagnostics.

## 2.2.18 — 2026-12-21

- Use the shared logger without checking or creating the SourceMod log directory.

## 2.2.17 — 2026-12-21

- Write Manager debug messages to `logs/callvote_manager.log` using the updated Core logger.

## 2.2.16 — 2026-12-21

- Read request and vote snapshots from Call Vote Core 2.0.

## 2.2.15 — 2026-12-21

- Use SourceMod’s built-in `StringMap` for Localizer caches. Keep lookups case-insensitive without an additional header.

## 2.2.14 — 2026-12-21

- Use Localizer 0.96 and release its resources on unload. Detect the registered `builtinvotes` library and allow the extension to be absent at runtime.

## 2.2.13 — 2026-12-21

- Reuse caller validation for progress and announcements. Check human callers separately from kick targets, including bots and SourceTV.

## 2.2.12 — 2026-12-21

- Select difficulty and restart keys once per announcement. Translate labels for each human player in `printlocalized.sp` and keep the existing fallbacks.

## 2.2.11 — 2026-12-21

- Use the updated Core logger for debug mask checks and log directory creation.

## 2.2.10 — 2026-12-21

- Send Core and Localization messages directly to the logger. Read the log mode at write time and remove the directory change hook.

## 2.2.9 — 2026-12-21

- Use `LoadTranslations` directly and keep the startup check for missing phrase files.

## 2.2.8 — 2026-12-21

- Register `sm_cv_log_mode` and its debug folder change hook directly in Manager.

## 2.2.7 — 2026-12-21

- Execute `cfg/sourcemod/callvote_manager.cfg` only when present. Skip automatic file creation.

## 2.2.6 — 2026-12-21

- Read and generate `cfg/sourcemod/callvote_manager.cfg`. Move existing overrides out of the `callvote/` subfolder before upgrading.

## 2.2.5 — 2026-12-21

- Report `AoC-gamers` as the plugin author in SourceMod.

## 2.2.4 — 2026-12-21

- Compile against the shared Localizer, Language Manager and Campaign Manager headers in `libraries/`.

## 2.2.3 — 2026-12-21

- Move vote label helpers into a private SourcePawn module. Translation keys and fallback behavior stay unchanged.

## 2.2.2 — 2026-12-21

- Install under `optional/` for match-only loading from `generalfixes.cfg`. Retire the previous `callvote/` copy.

## 2.2.1 — 2026-12-21

- Import the component from CallVote-Manager revision `9cf5a3d`. See the [installation notes](README.md).
