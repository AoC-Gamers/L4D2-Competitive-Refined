# L4D2 Caster System changelog

## 2.0.8 — 2026-12-26

- Clarify caster add-on permissions, registration and how to leave the role. Install the updated phrase files with the plugin.

## 2.0.7 — 2026-12-26

- Add 27 languages for all 57 phrases. Install the updated `translations/` directory to cover all 33 SourceMod language codes.

## 2.0.6 — 2026-12-26

- Localize the admin menu, player selection hints and console lists. Install the updated translations with the plugin.

## 2.0.5 — 2026-12-26

- Clarify caster registration and spectator votes. Install the updated Simplified Chinese, Brazilian Portuguese, Japanese and Korean phrase files with the plugin.

## 2.0.4 — 2026-12-26

- Distinguish the active caster list from the list of authorized casters. Install the updated Spanish phrase file with the plugin.

## 2.0.3 — 2026-12-26

- Complete the Simplified Chinese, Japanese, Korean and Brazilian Portuguese translations. Install the full translations directory with the plugin.

## 2.0.2 — 2026-12-26

- Use `CASTER_SYSTEM_LIBRARY` in the public include for presence checks and the shared plugin declaration. The registered name remains `caster_system`.

## 2.0.1 — 2026-12-15

- Manage casters, whitelist entries and kick immunity by Steam AccountID in memory. Added admin menu integration and self-registration controls. SteamIDTools is compiled into the plugin.
- Replace `IsClientCaster` and `IsIDCaster` with `bCaster(accountId, CasterSystemAction_Get)`. The `OnCaster` and `OffCaster` forwards pass an AccountID. Rebuild consumers and review `cfg/sourcemod/caster_system.cfg`. SQL entries are not imported.
- Export `myinfo` for SourceMod and attach to an existing admin menu on late load. Removed obsolete translation keys and added Spanish phrases.
