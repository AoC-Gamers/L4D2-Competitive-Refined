# L4D2 Caster System changelog

## 2.0.2 — 2026-12-26

- Use `CASTER_SYSTEM_LIBRARY` in the public include for presence checks and the shared plugin declaration. The registered name remains `caster_system`.

## 2.0.1 — 2026-12-15

- Manage casters, whitelist entries and kick immunity by Steam AccountID in memory. Added admin menu integration and self-registration controls. SteamIDTools is compiled into the plugin.
- Replace `IsClientCaster` and `IsIDCaster` with `bCaster(accountId, CasterSystemAction_Get)`. The `OnCaster` and `OffCaster` forwards pass an AccountID. Rebuild consumers and review `cfg/sourcemod/caster_system.cfg`. SQL entries are not imported.
- Export `myinfo` for SourceMod and attach to an existing admin menu on late load. Removed obsolete translation keys and added Spanish phrases.
