# L4D2 Tank Control changelog

## 0.1.4 — 2026-12-26

- When [Boss Percents](../l4d_boss_percent/README.md) is installed, use version 3.4.0 to check the scheduled Tank before announcing a selection. Wait for pending predictions and include static Tanks. Suppressing a message leaves the selection queue intact.
- Keep the Tank ID across direct passes, including the outgoing player's aborted death. Confirm each change once using Left 4 DHooks and game events.
- Track controllers by user ID and restore frustration, grace time and the Director's pass count on reassignment through a bot.
- Remove the L4D2Lib dependency from Tank Control. Existing natives and forwards remain available.

## 0.1.3 — 2026-12-26

- Remove the unused ReadyUp dependency. Tank Control can load without ReadyUp.

## 0.1.2 — 2026-12-26

- Include L4D2Lib's declaration of `L4D2_OnTankPassControl` and keep the provider optional at runtime. The existing callback and Tank handoff logic are unchanged.

## 0.1.1 — 2026-12-26

- Use `L4D2_BOSS_PERCENTS_LIBRARY` for library detection.

## 0.1.0 — 2026-12-15

- Track each Tank through controller changes. Report primary and substitute IDs, their relationship and confirmed transitions through the new `TankControl_*` natives and forwards.
- Keep `GetTankSelection` and the existing queue forwards. Guard commands and debug output when a human controller is unavailable.
