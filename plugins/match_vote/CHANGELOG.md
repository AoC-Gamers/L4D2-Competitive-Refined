# Match Vote changelog

## 1.6.0 — 2026-12-15

- Expose menu, vote and configuration operations through `MatchVote_*`. Check `MatchVote_OnCanAccessConfig` when listing and executing configurations.
- Default `mv_maxplayers` to `-1` to restore the server slot setting. Handle a missing `sv_maxplayers` safely. Review any existing `cfg/sourcemod/match_vote.cfg` and keep the manual mode catalog.
- Validate command callers, release vote resources on unload and include the new vote messages.
