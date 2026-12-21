# Block Trolls

Prevents calling votes while others are loading.

Build with `make deps-smx` and `make build-smx` from the repository root. The server ZIP installs `addons/sourcemod/plugins/optional/blocktrolls.smx` under `competitive/`.

The package includes [translations](translations/).

Apply the loading gate to Core requests. Keep the separate ballot listener and the six joins or 40 seconds threshold. Load [Core](../callvote_core/README.md) and [Manager](../callvote_manager/README.md) first.

## Credits and source code

ProdigySim, CanadaRox, darkid. Imported from [SirPlease and contributors at revision 85139a24](https://github.com/SirPlease/L4D2-Competitive-Rework/blob/85139a242fafc913add3862c7066880b0ed9b991/addons/sourcemod/scripting/blocktrolls.sp).

## Licenses and notices

The plugin header specifies GPLv3 or later. See the [GPLv3 text](LICENSE). Preserve all individual file notices.
