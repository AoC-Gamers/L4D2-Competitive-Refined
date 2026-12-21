# Block Trolls changelog

## 2.0.1.6 — 2026-12-21

- Require the `callvote_core` library from the updated Call Vote Core provider.

## 2.0.1.5 — 2026-12-21

- Read the request snapshot from Call Vote Core 2.0.

## 2.0.1.4 — 2026-12-21

- Remove the indirect SteamIDTools build dependency from the Call Vote Core integration.

## 2.0.1.3 — 2026-12-21

- Apply the loading gate to Core requests. Keep the separate ballot listener and the six joins or 40 seconds threshold. Load [Core](../callvote_core/README.md) and [Manager](../callvote_manager/README.md) first.
