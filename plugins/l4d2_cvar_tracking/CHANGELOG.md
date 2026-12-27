# Changelog

**Documentation update.** Remove instructions for the retired `make test-confogl` scheduler simulation. The polling rules and plugin version are unchanged.

## 1.1.6 — 2026-12-26

- Add 27 languages for all 22 phrases. Install the updated `translations/` directory to cover all 33 SourceMod language codes.

## 1.1.5 — 2026-12-26

- Clarify messages about client ConVar limits and reasons for kicks. Install the updated Simplified Chinese, Brazilian Portuguese, Japanese and Korean phrase files with the plugin.

## 1.1.4 — 2026-12-26

- Revise the Spanish wording for client ConVar limits and reasons for kicks. Install the updated Spanish phrase file with the plugin.

## 1.1.3 — 2026-12-26

- Complete the Japanese and Korean translations. Localize the tracking prefix in Simplified Chinese, Spanish and Brazilian Portuguese. Install the full translations directory with the plugin.

## 1.1.2 — 2026-12-26

- Move Spanish, Chinese and Portuguese messages to `translations/es/`, `translations/chi/` and `translations/pt/`. Install the language folders with the English base file.

## 1.1.1 — 2026-12-19

- Silence public kick announcements when `sm_cvar_tracking_show_reason` is `0`. Remove the name-only translation. The default remains `1`.

## 1.1.0 — 2026-12-19

- Add `sm_cvar_tracking_show_reason` (default `1`). Set it to `0` to announce only the player name and suppress the matching engine disconnect broadcast. The kicked player and server log still get the reason.
- Install the updated translation file with the plugin.

## 1.0.3 — 2026-12-19

- Move the shared chat and command prefix to the `Tag` phrase and localize administrative replies.
- Omit the prefix from kick reasons. Install the updated translation file with the plugin.

## 1.0.2 — 2026-12-19

- Use `[CVar Tracking]` for chat announcements, kick reasons and administrative replies.

## 1.0.1 — 2026-12-19

- Localize kick reasons and distinguish invalid values from missing, protected or non-ConVar responses.
- Trim trailing decimal zeros in chat and kick reasons. Show the expected value or range in parentheses.
- Update the plugin and its translation file together.

## 1.0.0 — 2026-12-19

- Extract client ConVar checks from Confogl into `l4d2_cvar_tracking.smx` and run them independently of match mode.
- Read `data/cvar_tracking.txt` and support enabling, listing, adding and removing checks in memory until plugin reload.
- Keep staggered polling and discard stale replies across connections and rule changes.
- Announce kicks with Colors in English, Spanish, Portuguese and Simplified Chinese.
