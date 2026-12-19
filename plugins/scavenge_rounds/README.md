# Scavenge Rounds

Manages Scavenge round counts and voting. The [ScavOgl Rework profiles](../../cfgogl/scavogl/) load `optional/scavenge_rounds.smx`. Build with `make deps-smx` and `make build-smx`.

A successful `!scavrounds` vote changes the round count for the current profile. When the profile ends, the plugin restores the previous `sm_scavenge_rounds` and current map round limit without starting another round. The automatic rematch temporarily changes `scavenge_match_finished_delay` and releases it when the countdown ends or is cancelled.

## Credits and source code

Lechuga. Imported from [Scavogl-Rework at 2fcb94c4](https://github.com/AoC-Gamers/Scavogl-Rework/blob/2fcb94c426295cd7ff2979d46f928efc2f1955e2/addons/sourcemod/scripting/scavenge_rounds.sp).

## Licenses and notices

GPL-3.0-only. See [LICENSE](LICENSE) and the [ScavOgl Rework notices](https://github.com/AoC-Gamers/Scavogl-Rework/blob/2fcb94c426295cd7ff2979d46f928efc2f1955e2/NOTICES.md) for attribution and resource provenance.
