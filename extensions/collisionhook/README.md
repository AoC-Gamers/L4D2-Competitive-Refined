# CollisionHook

Lets plugins participate in collision checks. Sir’s include uses modern SourcePawn syntax in place of the original 2013 declarations.

From the repository root run `make deps-extensions` followed by `make build-extensions`. See the [native build requirements](../../docs/development.md). Linux compilation has been checked. Runtime equivalence with Sir’s binaries remains unverified. The local CollisionHook port accepts the two additional collision cache arguments required by the L4D2 SDK. The SourcePawn forward retains its original signature.

## Credits and source code

- **Author** · VoiDeD.
- **Source code** · [voided/CollisionHook](https://github.com/voided/CollisionHook/tree/da8e6a5a1c54d91827aa46eebe2b035c003b9163)

## Licenses and notices

The include and gamedata come from [SirPlease](https://github.com/SirPlease/L4D2-Competitive-Rework/tree/85139a242fafc913add3862c7066880b0ed9b991). The [GPLv3 text](licenses/SirPlease-GPLv3.txt) accompanies those files. VoiDeD lists `GPL` in [smsdk_config.h](src/sdk/smsdk_config.h) without specifying a version in that declaration. The headers in `sdk/` and `CDetour/` retain the AlliedModders notices and linking exceptions. The GPL version applicable to the entire extension still needs confirmation.

This component includes the [SourceMod notices](licenses/sourcemod/LICENSE.txt) distributed by SirPlease and the GPL texts they reference. File-specific exceptions remain in the original headers.

[Metadata](metadata.json)
