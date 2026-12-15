# Tickrate Fixes changelog

## 1.4.2 — 2026-12-15

- Fixed a startup override that forced `sv_gravity` to `750` at every tickrate. The plugin now preserves the server's gravity setting. Door speed adjustments are unchanged.

If an earlier version already set gravity to `750`, reloading the plugin leaves that value in place. See the [upgrade instructions](../../docs/gravity.md#upgrading-an-existing-server).
