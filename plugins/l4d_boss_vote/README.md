# [L4D2] Vote Boss

Votin for boss change.

Build with `make deps-smx` and `make build-smx` from the repository root. The server ZIP installs `addons/sourcemod/plugins/optional/l4d_boss_vote.smx` under `competitive/`.

Player commands include `sm_bossvote`, `sm_voteboss`.

Admin commands include `sm_ftank`, `sm_fwitch`.

Include [l4d_boss_vote.inc](scripting/include/l4d_boss_vote.inc) to receive `OnUpdateBosses`. For presence checks alone, define `L4D_BOSS_VOTE_LIBRARY_ONLY` around the include and use `LibraryExists(L4D_BOSS_VOTE_LIBRARY)`.

Required providers declared by the SMX include `builtinvotes.ext`.

Optional providers declared by the SMX include `l4d_boss_percent.smx`, `readyup.smx`, `witch_and_tankifier.smx`.

The package includes [translations](translations/).

## Credits and source code

Spoon, Forgetest. Imported from [SirPlease and contributors at revision 85139a24](https://github.com/SirPlease/L4D2-Competitive-Rework/blob/85139a242fafc913add3862c7066880b0ed9b991/addons/sourcemod/scripting/l4d_boss_vote.sp).

## Licenses and notices

The [GPLv3 text](LICENSE) comes from the SirPlease repository. The main source has no separate license header. Confirm redistribution terms with the authors before publishing.
