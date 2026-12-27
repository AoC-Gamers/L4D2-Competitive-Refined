# Caster Assister changelog

## 2.3.6 — 2026-12-26

- Add 27 languages for all 3 phrases. Install the updated `translations/` directory to cover all 33 SourceMod language codes.

## 2.3.5 — 2026-12-26

- Complete the Simplified Chinese, Japanese, Korean and Brazilian Portuguese translations. Install the full translations directory with the plugin.

## 2.3.4 — 2026-12-26

- Provide English and Spanish messages about spectator speed command usage. Install the base and Spanish phrase files with the plugin.

## 2.3.3 — 2026-12-26

- Use `CASTER_SYSTEM_LIBRARY` for both the initial availability check and subsequent library load and unload callbacks.

## 2.3.2 — 2026-12-15

- Check caster registration by Steam AccountID through `bCaster`. Spectator controls remain available if Caster System is unloaded.
- Reject console and disconnected callers before reading a spectator’s team.
