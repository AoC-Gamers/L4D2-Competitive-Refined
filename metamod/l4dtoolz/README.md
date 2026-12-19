# L4DToolZ

A Metamod plugin for managing player limits. The original import corresponds to version 2.1.0 of Sir’s Linux binary.

From the repository root run `make deps-metamod` followed by `make build-metamod`. See the [native build requirements](../../docs/development.md). Linux compilation has been checked. Runtime equivalence with Sir’s binaries remains unverified.

The packaged [descriptor](l4dtoolz.vdf) loads `addons/l4dtoolz/bin/l4dtoolz_mm` with the platform suffix. See the [changelog](CHANGELOG.md) for the previous path.

## Credits and source code

- **Authors** · Accelerator and Ivailosp.
- **Source code** · [accelerator74/l4dtoolz](https://github.com/accelerator74/l4dtoolz/tree/aa143fb0e03893dbd90eb85526ec50e9cb4e8aa1)

## Licenses and notices

[GetLicense()](src/l4dtoolz_mm.cpp) declares [GPLv3](LICENSE). The installation VDF comes from [SirPlease](https://github.com/SirPlease/L4D2-Competitive-Rework/tree/85139a242fafc913add3862c7066880b0ed9b991). The source retains notices from A1m\` in [baseserver.h](src/baseserver.h), AlliedModders and ProdigySim in MemoryUtils, and AlliedModders in [sm_symtable.h](src/sm_symtable.h).

This component includes the [SourceMod notices](licenses/sourcemod/LICENSE.txt) distributed by SirPlease and the GPL texts they reference. File-specific exceptions remain in the original headers.

[Metadata](metadata.json)
