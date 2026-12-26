# Source Scramble changelog

## 0.8.2 — 2026-12-24

- Release the `CodePageGuard` handle type on unload so a reload can register it again.
- Add per-patch `restore_permissions` for reversible permission changes during enable, disable and cleanup. Existing definitions keep their writable behavior by default.
- Add `CodePageGuard` for detours on initially read-only executable pages. Update the extension before loading gamedata or plugins that use these features.
