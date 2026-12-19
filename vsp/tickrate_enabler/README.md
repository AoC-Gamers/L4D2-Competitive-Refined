# Tickrate Enabler

A Valve Server Plugin for setting the server tick rate. [SirPlease pull request #841](https://github.com/SirPlease/L4D2-Competitive-Rework/pull/841) identifies the Linux revision.

From the repository root run `make deps-vsp` followed by `make build-vsp`. See the [native build requirements](../../docs/development.md). Linux compilation has been checked. Runtime equivalence with Sir’s binaries remains unverified.

The packaged [descriptor](tickrate_enabler.vdf) loads `addons/tickrate_enabler/bin/tickrate_enabler` with the platform suffix. See the [changelog](CHANGELOG.md) for the previous path.

## Credits and source code

- **Original author** · Michael “ProdigySim” Busby.
- **Variant** · jensewe. See the [original credits and contributions](src/README.MD).
- **Source code** · [jensewe/Tickrate-Enabler](https://github.com/jensewe/Tickrate-Enabler/tree/aaabd7f0f4a547904e844ac6a4354c48a604fb33)

## Licenses and notices

The [upstream README](src/README.MD) specifies [GPLv3](LICENSE) with AlliedModders exceptions and credits code adapted from SourceMod and from Left4Downtown2 by Igor “Downtown1” Smirnov and contributors. The installation VDF comes from [SirPlease](https://github.com/SirPlease/L4D2-Competitive-Rework/tree/85139a242fafc913add3862c7066880b0ed9b991). The Valve Corporation notice remains in [convar_sm_l4d.h](src/convar_sm_l4d.h). Redistribution rights for that header still need verification.

This component includes the [SourceMod notices](licenses/sourcemod/LICENSE.txt) distributed by SirPlease and the GPL texts they reference. File-specific exceptions remain in the original headers.

[Metadata](metadata.json)
