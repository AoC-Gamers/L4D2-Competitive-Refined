# L4D2 Tank Control

Distributes the role of the tank evenly throughout the team, allows for overrides. (Includes forwards).

Build with `make deps-smx` and `make build-smx` from the repository root. The server ZIP installs `addons/sourcemod/plugins/optional/l4d_tank_control_eq.smx` under `competitive/`.

Player commands include `sm_boss`, `sm_tank`, `sm_witch`.

Admin commands include `sm_givetank`, `sm_tankshuffle`.

Public API files include [l4d_tank_control_eq.inc](scripting/include/l4d_tank_control_eq.inc).

Required providers declared by the SMX include `left4dhooks.smx`, `sdkhooks.ext`, `sdktools.ext`.

Tank Control tracks transfers directly through Left 4 DHooks and game events. It works with or without L4D2Lib. The public Tank Control API is unchanged.

[Boss Percents](../l4d_boss_percent/README.md) is optional at runtime. With its encounter API (3.4.0), Tank Control announces the selected player only when a Tank is still scheduled. This includes static Tanks. A live or dead Tank alone does not trigger a selection message. The same rule applies to the selection line in `sm_boss`, `sm_tank` and `sm_witch`.

If the first prediction is pending or incomplete, the next Tank prediction update can release one deferred broadcast. Private commands only use the current snapshot. Without Boss Percents, Tank Control keeps its original announcements. The filter leaves the Tank queue, tickets, administrator overrides and selection forwards unchanged.

The package includes [translations](translations/).

Use the Tank ID for one Tank lifetime. A change of controller keeps that ID. A substitute has its own ID and a link to its parent.

For direct passes, `L4D_OnReplaceTank` identifies the intended receiver. Tank Control checks the receiver on `player_spawn` and retries on the next frame if needed. An aborted death during a successful transfer keeps the same Tank ID. A blocked offer alone never changes the controller.

For transfers involving bots, `player_bot_replace` and `bot_player_replace` identify the outgoing and incoming controllers by user ID. On reassignment after a disconnect, the receiver inherits the saved frustration, remaining grace time and pass count. The outgoing slot may already be unavailable when the control change fires. In that case `oldClient` is `-1` and `oldWasBot` still identifies the previous controller type.

[Changelog](CHANGELOG.md)

## Credits and source code

arti, (Contributions by: Sheo, Sir, Altair-Sossai). Imported from [SirPlease and contributors at revision 85139a24](https://github.com/SirPlease/L4D2-Competitive-Rework/blob/85139a242fafc913add3862c7066880b0ed9b991/addons/sourcemod/scripting/l4d_tank_control_eq.sp).

Lechuga and AoC-Gamers contributed the [AoC adaptation at revision 0c38a0de](https://github.com/AoC-Gamers/L4D2-Competitive-Rework-Override/blob/0c38a0de748389822988fa20d13ff1f65e3e7fdc/addons/sourcemod/scripting/l4d_tank_control_eq.sp).

## Licenses and notices

The [GPLv3 text](LICENSE) comes from the SirPlease repository. The main source has no separate license header. Confirm redistribution terms with the authors before publishing.
