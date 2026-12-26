# WitchParty Rework changelog

## 2.4.2 — 2026-12-26

- Use Player Skills as the sole source of Witch crown events. Remove the archived Skill Detect include, presence checks and fallback callbacks. Custom profiles need Player Skills for crown rewards.
- Remove the unused Left 4 DHooks availability flag and local library name. WitchParty still requires Left 4 DHooks for spawning and survivor effects.
- Detect Penalty Bonus by its registered name `penaltybonus` and track ReadyUp through `READYUP_LIBRARY`. Award configured crown points when Penalty Bonus is available.

## 2.4.1 — 2026-12-19

- Compile against the shared Player Skills API without requiring the retired Skill Detect header. Keep the original scoring and fallback callbacks.
