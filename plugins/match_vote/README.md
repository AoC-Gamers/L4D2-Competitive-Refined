# Match Vote

Lets players vote to start, change or end a match.

Build with `make deps-smx` and `make build-smx` from the repository root. The server ZIP installs `addons/sourcemod/plugins/match_vote.smx` under `competitive/`.

Required providers declared by the SMX include `builtinvotes.ext`.

Optional providers declared by the SMX include `confoglcompmod.smx`.

The package includes [translations](translations/) and [configs](configs/).

The `sm_match`, `sm_chmatch` and `sm_rmatch` commands use Confogl. L4DToolZ provides `sv_maxplayers`. Review `mv_maxplayers` (default 30) before use. Maintain [matchmodes.txt](configs/matchmodes.txt) manually. The upstream menu lists [25 competitive profiles](../../cfg/README.md#competitive-profiles). Use `sm_forcematch refined` at the server console for the separate test profile. Reload this plugin after Confogl during match transitions.

## Credits and source code

vintik, Sir, StarterX4. Imported from [SirPlease and contributors at revision 85139a24](https://github.com/SirPlease/L4D2-Competitive-Rework/blob/85139a242fafc913add3862c7066880b0ed9b991/addons/sourcemod/scripting/match_vote.sp). The [original mode catalog](https://github.com/SirPlease/L4D2-Competitive-Rework/blob/85139a242fafc913add3862c7066880b0ed9b991/addons/sourcemod/configs/matchmodes.txt) is unchanged.

## Licenses and notices

The [GPLv3 text](LICENSE) comes from the SirPlease repository. The main source has no separate license header. Confirm redistribution terms with the authors before publishing.
