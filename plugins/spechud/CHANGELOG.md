# Hyper-V HUD Manager changelog

## 3.10.3 — 2026-12-26

- Remove the unused BuiltinVotes include and extension requirement.
- Use shared library names for ReadyUp, Pause, Boss Percents, Scoremod+, Lerp Monitor and Tankifier. Continue checking snapshot support before enabling the score panel.

## 3.10.2 — 2026-12-26

- Use `L4D2_BOSS_PERCENTS_LIBRARY`, `L4D2_HYBRID_SCOREMOD_LIBRARY`, `LERPMONITOR_LIBRARY`, `PAUSE_LIBRARY`, `READYUP_LIBRARY`, `WITCH_AND_TANKIFIER_LIBRARY` for library detection.

## 3.10.1 — 2026-12-18

- Complete the Brazilian Portuguese and Simplified Chinese HUD translations and correct untranslated Spanish labels. Install the base catalog and its three language files together.

## 3.10.0 — 2026-12-15

- Read consolidated scoring snapshots, boss updates and Tank control changes. Show latency, bonus points and percentages. Defer spectator re-entry briefly when the round goes live.
- Updated English, Spanish, Portuguese and Chinese HUD messages. Install the new phrase files, scoring provider and HUD together.
- Follow Tank Control availability across reloads. Skip the bonus panel when a standalone Zone provider lacks the snapshot API.
