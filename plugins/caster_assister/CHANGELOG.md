# Caster Assister changelog

## 2.3.3 — 2026-12-26

- Use `CASTER_SYSTEM_LIBRARY` for both the initial availability check and subsequent library load and unload callbacks.

## 2.3.2 — 2026-12-15

- Check caster registration by Steam AccountID through `bCaster`. Spectator controls remain available if Caster System is unloaded.
- Reject console and disconnected callers before reading a spectator’s team.
