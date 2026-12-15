# Boomer Horde Equalizer (Refactored)

Fixes boomer hordes being different sizes based on wandering commons (1.5) as well as adding zombies to the queue rather than relying on max_mob_size.

Build with `make deps-smx` and `make build-smx` from the repository root. The server ZIP installs `addons/sourcemod/plugins/optional/boomer_horde_equalizer_refactored.smx` under `competitive/`.

Server commands include `boomer_horde_amount`.

Required providers declared by the SMX include `left4dhooks.smx`, `sdkhooks.ext`, `sdktools.ext`, `sourcescramble.ext`.

Keep [boomer_horde_equalizer.txt](../boomer_horde_equalizer/gamedata/boomer_horde_equalizer.txt) from `boomer_horde_equalizer` installed. Sharing this file alone does not require loading its owner.

## Credits and source code

Visor, Jacob, A1m\`, Sir. Imported from [SirPlease and contributors at revision 85139a24](https://github.com/SirPlease/L4D2-Competitive-Rework/blob/85139a242fafc913add3862c7066880b0ed9b991/addons/sourcemod/scripting/boomer_horde_equalizer_refactored.sp).

## Licenses and notices

The [GPLv3 text](LICENSE) comes from the SirPlease repository. The main source has no separate license header. Confirm redistribution terms with the authors before publishing.
