# L4D2 Health and Temporary Bonus API

This header declares six `SMNext_*` scoring natives used by [SpecHUD](https://github.com/SirPlease/L4D2-Competitive-Rework/blob/85139a242fafc913add3862c7066880b0ed9b991/addons/sourcemod/scripting/spechud.sp). SirPlease distributes the include without the provider binary. Refined makes the header available for compilation and leaves the scoring plugin uninstalled.

Declare `l4d2_health_temp_bonus` in `dependencies` when using an unconditional include. To keep the provider optional at runtime, include the header while `REQUIRE_PLUGIN` is undefined. Restore the previous setting before including required plugins. Only use the natives while the provider library is available. SpecHUD checks `LibraryExists("l4d2_health_temp_bonus")` before choosing this scoring path.

If the provider is imported later, move this header to its `scripting/include/` directory and retain the component identifier.

## Credits and source code

- **Contributors** · SirPlease imported the interface from work credited to Forgetest and Target in the [import history](https://github.com/SirPlease/L4D2-Competitive-Rework/commit/2b6c4f002ebcee61899314ab077d54f5a4823f6d). A1mDev subsequently updated the header. It identifies no individual author.
- **Source code** · [l4d2_health_temp_bonus.inc in SirPlease/L4D2-Competitive-Rework](https://github.com/SirPlease/L4D2-Competitive-Rework/blob/85139a242fafc913add3862c7066880b0ed9b991/addons/sourcemod/scripting/include/l4d2_health_temp_bonus.inc). The version records the [last header change](https://github.com/SirPlease/L4D2-Competitive-Rework/commit/39da1ccee26b8113c181be9f5722aadc5cdf7db4).

## Licenses and notices

The header contains no separate license declaration. The [included GPLv3 text](licenses/SirPlease-GPLv3.txt) accompanies the source repository. Confirm the original interface terms before redistribution.

[Metadata](metadata.json)
