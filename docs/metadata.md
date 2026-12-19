# Component metadata

[Documentation](../README.md#documentation) · [Repository rules](rules.md)

Each build component has a `metadata.json` file. Its directory name supplies the identifier and the parent directory determines the type. For example, `extensions/collisionhook/` identifies the extension `collisionhook`.

## Common fields

[Tickrate Enabler](../vsp/tickrate_enabler/metadata.json) uses the three common fields.

```json
{
  "name": "Tickrate Enabler",
  "version": "1.6",
  "tags": ["server", "tickrate"]
}
```

- `name` preserves the public name and capitalization.
- `version` records the current component version as a string. On initial import, use the upstream version or `git-<short-commit>` from the last change for unversioned sources. Link the full revision in the component README. For subsequent changes, follow the [plugin and extension version rules](rules.md#plugin-and-extension-versions).
- `tags` supports filtering by functionality. Reuse existing English tags when they describe the same concept.

## Optional fields

The [ladder plugin](../plugins/l4d2_fix_ladder_collision/metadata.json) requires an extension and installs into a subdirectory.

```json
{
  "name": "Fix Infected Ladder Collision",
  "version": "1.1",
  "tags": ["fix", "collision", "infected"],
  "dependencies": ["collisionhook"],
  "install": "fixes"
}
```

- `dependencies` lists required components by their local identifiers. Omit it when there are no internal dependencies. Document environment requirements in the component README.
- `optional_dependencies` lists local providers whose public headers are used when present. Missing optional providers are allowed. Keep these IDs separate from required dependencies and handle their absence in the component.
- `autoload` is a boolean for SourceMod extensions only. Set it to `true` to include an empty `<name>.autoload` beside the extension. Omit it by default.
- `overrides` lists the operations replaced by [component scripts](overrides.md). Use `["build"]`, `["package"]` or `["build", "package"]`. Omit it for the standard flow.
- `platforms` limits build and packaging to `"linux"`, `"win"` or both. Omit it to support both hosts. Use it when a native fix has verified engine signatures for only one platform.
- `install` specifies a SourcePawn plugin subdirectory relative to `addons/sourcemod/plugins/`. Omit it when the SMX belongs directly in that directory.

A runtime provider can be optional even when its header is mandatory. A plugin with an unconditional `#include <l4d2_health_temp_bonus>` needs `l4d2_health_temp_bonus` in `dependencies`. The consumer controls runtime availability through the SourcePawn include contract. Reserve `optional_dependencies` for code that compiles successfully without the header.

Tags have no effect on installation. Here, `fix` describes the plugin and `fixes` preserves its server path.

The [package map](../scripts/package/package-map.json) selects the components. The SourcePawn build adds public include directories from each plugin’s declared dependencies. Runtime-only providers such as Plugin Manager need no include. For native SourceMod extensions, a required dependency with a `libraries/<id>/src/` tree contributes headers and compilation units to the build. See [Charger Impact Fix](../extensions/impactfix/metadata.json).

## Competitive profile families

Keep one `metadata.json` and one `CHANGELOG.md` in each `cfgogl/<family>/` directory for [profile updates](../cfg/README.md#shared-files-and-updates). When the source includes a `NOTICES.md` file, keep it alongside the metadata and update it with the family revision. See [ScavOgl](../cfgogl/scavogl/NOTICES.md).

For example, [ZoneMod](../cfgogl/zonemod/metadata.json) uses the following fields.

```json
{
  "name": "ZoneMod",
  "version": "2.9.2b",
  "url": "https://github.com/SirPlease/L4D2-Competitive-Rework"
}
```

- `name` identifies the family and `url` links to its source repository.
- `version` records the current mode version as a string, including suffixes such as `2.9.2b`. For an unversioned profile, use `git-<short-commit>` for the last change to its configuration files.
- Use `profile_versions` only for exceptions within a family. For example, [ProMod](../cfgogl/promod/metadata.json) uses `1.1` for ProMod Elite and `5.0.3` for Deadman.

### Recording updates

Follow the [game mode fidelity rules](rules.md#game-mode-fidelity). Group entries in the [family changelog](../cfgogl/equilibrium/CHANGELOG.md) by original mode version. Dates record when Refined integrated the changes. Put the newest entries first and include only the sections that apply.

- **Original mode** records the initial reference or a change from the original project. Link the exact revision, identify affected variants and describe the changes to the mode. Update `version` only when the original version changes. If the update affects a separately versioned variant, update its entry in `profile_versions` instead.
- **Refined integration** records dated plugin replacements, refactors, optimizations and fixes under the existing mode version. Identify the previous and current providers, the responsibility transferred and how the original behavior is preserved or restored. Track changes to plugin code in the plugin's own version and changelog.

For SirPlease updates, compare each upstream `cfg/cfgogl/<id>/` with its local `cfgogl/<family>/<id>/`. The [review baseline](../upstream.json) applies to all families from that repository. Keep profile IDs in the directory names and voting labels in [Match Vote](../plugins/match_vote/configs/matchmodes.txt). Packaging discovers the directories locally and leaves family metadata and changelogs out of the ZIP.
