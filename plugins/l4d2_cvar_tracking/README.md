# L4D2 CVar Tracking

SourceMod loads `anticheat/l4d2_cvar_tracking.smx` automatically. The plugin checks human clients whenever enabled, including outside matches and on Vanilla. It needs [Colors](../../libraries/colors/README.md) at compile time. It has no runtime dependency on Confogl.

Install the plugin and [cvar_tracking.txt](data/cvar_tracking.txt) together under `addons/sourcemod/plugins/anticheat/` and `addons/sourcemod/data/`, respectively. Copy the [translations](translations/l4d2_cvar_tracking.phrases.txt) into `addons/sourcemod/translations/`. Update Confogl to 3.1.0 and remove client tracking commands from old profiles first. Keep the plugin protected across Plugin Manager transitions.

## Administration

The `Tag` phrase sets the shared prefix for chat and administrative replies. Console output strips color tags. Kick reasons omit the prefix.

| ConVar | Default | Effect |
| --- | --- | --- |
| `sm_cvar_tracking_enable` | `1` | Set to `0` to pause checks or `1` to resume. |
| `sm_cvar_tracking_show_reason` | `1` | Set to `0` to silence public kick announcements or `1` to announce the player and reason in chat. |

Both settings take effect immediately. Use a server CFG to persist them. With announcements disabled, the plugin also disables the engine broadcast of the matching disconnect event. Server-side listeners still receive the event. The kicked player and server log always receive the reason.

Run the following commands from the server console or with SourceMod's configuration flag.

| Command | Effect |
| --- | --- |
| `sm_cvar_tracking_list` | Show the current status and rules in the console. |
| `sm_cvar_tracking_add <cvar> <min\|-> <max\|-> [kick\|log]` | Add a rule with at least one inclusive bound. A dash omits that bound. |
| `sm_cvar_tracking_remove <cvar>` | Remove a rule by name. Removing the last rule suspends queries. |

For example, `sm_cvar_tracking_add cl_showfps 0 2 log` logs values outside the range. Remove it with `sm_cvar_tracking_remove cl_showfps`. Check that clients support a ConVar before adding it. **Missing, protected or otherwise unavailable ConVars cause a kick even for a log rule.** A cancelled query is ignored. When enabled, kick announcements use Colors. Chat and kick reasons use each recipient’s language. For a disallowed value, detailed messages show the reported value followed by the required value or bounds in parentheses, without trailing decimal zeros. If the client returns no value, the reason identifies a missing ConVar, a protected ConVar or a command with the same name. Out-of-range values on log rules stay in the server log.

Adding and removing rules changes only this plugin instance. Changes take effect immediately and survive map changes and toggles. Reloading the plugin or restarting the server restores the file's rules. To make a permanent change, edit the KeyValues file and reload the plugin.

## File format

Use a unique name per ConVar, ignoring case. Omit either bound for a one-sided check. Equal bounds require an exact value. The default action is `kick`.

```text
"CvarTracking"
{
    "cl_bob"         { "min" "0.002"  "max" "0.002" }
    "mat_queue_mode" { "min" "-1"     "max" "2" }
}
```

The plugin divides each five-second cycle into 50 batches and staggers the extra queries across slots. It stops polling when the last human leaves. Reconnects, map changes, toggles and rule edits invalidate outstanding queries. Late loads include players already in the server.

Build with `make deps-smx` and `make build-smx`. Run `make test-confogl` on Linux after `make deps` for the scheduler simulation. On an isolated server check the list, disable and re-enable polling, edit a rule and verify that a reload restores the file. Check both Competitive and Vanilla with human players.

## Credits and source code

Confogl Team, A1m&#96; and AoC-Gamers. Extracted from [Refined ClientSettings at 516fc85](https://github.com/AoC-Gamers/L4D2-Competitive-Refined/blob/516fc85094ab74313bfe91807b12c1c6abb23100/plugins/confoglcompmod/scripting/confoglcompmod/ClientSettings.sp), based on [SirPlease and contributors](https://github.com/SirPlease/L4D2-Competitive-Rework/tree/85139a242fafc913add3862c7066880b0ed9b991). Refined replaces match registration with server-wide KeyValues rules and administrative commands.

## Licenses and notices

Distributed under the [GPLv3](LICENSE) with the original Confogl attribution. See [metadata](metadata.json) and [changelog](CHANGELOG.md).
