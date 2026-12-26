# Skill Detection (skeets, crowns, levels) changelog

**Obsolete in Refined.** The server ZIP excludes this plugin. Use [Player Skills](../l4d2_player_skills/README.md). Migrate skill event consumers to the Player Skills API.

## 1.1.5 — 2026-12-26

- Remove the `skill_detect` registration and its shared plugin declaration. Keep the original forward signatures and document their parameters.

## 1.1.4 — 2026-12-15

- Applied AoC’s Spanish special infected names to compatible messages. Kept the current argument order and phrase keys for skeets, tongue clears, death charges and bunny hops. Detection logic is unchanged.
- Restored the missing plural placeholder in the Chinese BunnyHop message so the speed remains the third argument.
