# L4D2 - Fix team shuffle

Fix teams shuffling during map switching.

Build with `make deps-smx` and `make build-smx` from the repository root. The server ZIP installs `addons/sourcemod/plugins/fixes/l4d2_fix_team_shuffle.smx` under `competitive/`.

Public API files include [l4d2_fix_team_shuffle.inc](scripting/include/l4d2_fix_team_shuffle.inc).

Required providers declared by the SMX include `left4dhooks.smx`, `sdkhooks.ext`, `sdktools.ext`.

Optional providers declared by the SMX include `readyup.smx`.

The package includes [translations](translations/).

## Versus map transitions

The plugin saves both teams at the end of the second half. Only the next map can use that snapshot. A same-map restart, a new match with both scores at zero or a second half skips restoration.

Organization finishes as soon as all saved players are on their expected teams. The maximum wait starts at `round_start` and includes player loading. Set `l4d2_fix_team_shuffle_organization_time` in `cfg/sourcemod/l4d2_fix_team_shuffle.cfg` to adjust the 30-second limit. Zero skips organization. Set `l4d2_fix_team_shuffle_announcer` to control announcements.

On normal completion, including timeout with an active roster, `L4D2FixTeamShuffle_OnSafeToMovePlayers` runs once with the absent players from the previous map. Consumers can inspect saved teams during that callback. The plugin updates the snapshot afterwards.

ReadyUp going live, the first survivor leaving the safe area or a forced Versus start cancels any remaining work. Cancellation ends active organization without calling Autofill. Later connections and team changes are left to the game.

[Changelog](CHANGELOG.md)

## Credits and source code

Altair Sossai. Imported from [SirPlease and contributors at revision 85139a24](https://github.com/SirPlease/L4D2-Competitive-Rework/blob/85139a242fafc913add3862c7066880b0ed9b991/addons/sourcemod/scripting/l4d2_fix_team_shuffle.sp).

Lechuga and AoC-Gamers contributed the [AoC adaptation at revision 0c38a0de](https://github.com/AoC-Gamers/L4D2-Competitive-Rework-Override/blob/0c38a0de748389822988fa20d13ff1f65e3e7fdc/addons/sourcemod/scripting/l4d2_fix_team_shuffle.sp).

## Licenses and notices

The [GPLv3 text](LICENSE) comes from the SirPlease repository. The main source has no separate license header. Confirm redistribution terms with the authors before publishing.
