# L4D2Lib

Provides map data and saferoom queries for L4D2 plugins in every game mode.

Build with `make deps-smx` and `make build-smx` from the repository root. The server ZIP installs `addons/sourcemod/plugins/optional/l4d2lib.smx` under `competitive/`.

Admin commands include `confogl_midata_save`, `confogl_save_location`.

The public API in [l4d2lib.inc](scripting/include/l4d2lib.inc) exposes 18 MapInfo natives. Consumers decide which settings apply to the current mode. Changing game mode keeps the selected file unless the Confogl profile also changes.

The SMX requires `sdktools.ext`.

For Versus Tank transfers, use [Tank Control](../l4d_tank_control_eq/README.md) 0.1.4 or later. Its [public API](../l4d_tank_control_eq/scripting/include/l4d_tank_control_eq.inc) identifies the same Tank across controller changes.

## MapInfo

Refined profiles load L4D2Lib after Left 4 DHooks and before any map consumer. L4D2Lib reads the profile name from `confogl_customcfg` during plugin replacement, without importing Confogl natives. It reselects the file when Confogl appears or disappears and selects the current map after a file change. The server reads the file once per selection and reuses the KeyValues tree across maps.

The selected `cfg/cfgogl/<profile>/mapinfo.txt` takes precedence over [the default file](configs/l4d2lib/mapinfo.txt). The default also works without Confogl. A missing map uses caller defaults. A map section can contain only overrides, such as static boss flags. Without `start_point`, the library estimates the start from four first aid kits. Without `end_point`, it disables the end radius. Either point can be provided independently. Map value queries still read the section and use caller defaults for absent keys. A file that cannot be parsed disables overrides and logs an error. Admin edits write to the selected file and restore the current map cursor.

### Querying other maps

L4D2Lib 3.4.0 adds six [MapInfo natives](scripting/include/l4d2lib.inc) with the map name as their first argument. They read the selected tree in memory, including when the running map has no entry. Use a top-level map name such as `c1m1_hotel`. Empty names and nested paths are invalid. The original natives still read the active map.

```sourcepawn
int distance = L4D2_GetMapValueIntByName("c1m1_hotel", "max_distance", -1);

KeyValues limits = new KeyValues("ItemLimits");
if (L4D2_CopyMapSubsectionByName("c1m1_hotel", limits, "ItemLimits"))
{
    int pills = limits.GetNum("pain_pills", -1);
    PrintToServer("Distance %d, pill limit %d", distance, pills);
}
delete limits;
```

- `L4D2_IsMapDataAvailableByName` checks for a map section in the selected file. It does not check whether the BSP is installed.
- `L4D2_GetMapValueIntByName`, `L4D2_GetMapValueFloatByName`, `L4D2_GetMapValueVectorByName` and `L4D2_GetMapValueStringByName` use the caller's default when the map or key is absent.
- `L4D2_CopyMapSubsectionByName` copies into the caller's KeyValues at its current position. Pass an empty section name to copy the entire map. Missing maps and sections return false and leave the destination untouched.

Install the updated SMX before loading a consumer that requires the new natives. Consumers supporting older providers can use `GetFeatureStatus` to check for the new native after loading the include with `REQUIRE_PLUGIN` undefined.

See the [changelog](CHANGELOG.md).

The package includes [configs](configs/).

## Credits and source code

Confogl Team. Imported from [SirPlease and contributors at revision 85139a24](https://github.com/SirPlease/L4D2-Competitive-Rework/blob/85139a242fafc913add3862c7066880b0ed9b991/addons/sourcemod/scripting/l4d2lib.sp).

## Licenses and notices

The [GPLv3 text](LICENSE) comes from the SirPlease repository. The main source has no separate license header. Confirm redistribution terms with the authors before publishing.
