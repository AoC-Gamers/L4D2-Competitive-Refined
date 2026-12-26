# Lightweight Spectating changelog

## 1.3.2 — 2026-12-26

- Expose `SPECRATES_LIBRARY` for library lookups. Share the public enum definitions with the provider.
- Use `CASTER_SYSTEM_LIBRARY` for Caster System availability checks at startup and when the provider changes.

## 1.3.1 — 2026-12-15

- Schedule spectator changes by user ID, skip disconnects and reset replicated state on reconnect. Synchronize `rate` with the two command and update rates and use the AccountID caster API.
- Use `sm_specrates_debug` to trace changes and `sm_specrates_replicate_always` to force replication.
