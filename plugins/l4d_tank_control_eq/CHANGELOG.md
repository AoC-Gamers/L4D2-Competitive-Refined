# L4D2 Tank Control changelog

## 0.1.9 — 2026-12-26

- Clarify Tank selection, failed passes and control meter refills. Install the updated phrase files with the plugin.

## 0.1.8 — 2026-12-26

- Add 27 languages for all 10 phrases. Install the updated `translations/` directory to cover all 33 SourceMod language codes.

## 0.1.7 — 2026-12-26

- Clarify Tank transfers and control meter notices. Install the updated Simplified Chinese, Brazilian Portuguese, Japanese and Korean phrase files with the plugin.

## 0.1.6 — 2026-12-26

- Clarify Tank assignment, passes and control meter notices. Install the updated Spanish phrase file with the plugin.

## 0.1.5 — 2026-12-26

- Complete the Japanese and Korean translations. Translate remaining English labels in the Spanish catalog. Install the full translations directory with the plugin.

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
