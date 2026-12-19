# Repository rules

[Documentation](../README.md#documentation) · [Development](development.md)

## Language

English is the working language of this repository. Use it for documentation, new file and directory names, metadata and tags, new code and comments, logs, diagnostics, build and CI messages, commit messages, issues, templates and pull requests.

Keep player translations in their respective languages. Preserve original author names, credits, license texts and notices. Leave imported comments and identifiers intact when the only reason for changing them would be translation. Keep filenames and paths required by the game or upstream tools.

## Component ownership

- Group components by technical type. Keep each identifier stable and use tags such as `fix`, `collision` or `api` to describe functionality.
- Keep source files, configuration, translations, gamedata and documentation with their owner. Create only the directories a component needs.
- Keep public includes alongside the plugin or extension that implements the API. Reserve `libraries/` for standalone libraries.
- Preserve the names and paths used by the server, competitive profiles and dependent components. Document any migration that consumers must perform.

## Importing and updating sources

Copy a specific revision into the repository and record its version. Use the same layout for local and third-party code. Avoid Git submodules, automatic upstream synchronization and build-time downloads of plugins or libraries. Prepare compilers and SDKs separately.

Check whether a local component already provides the API you need. Reuse that copy. When updating it, compare the new revision with the original import, identify local modifications and retest affected consumers.

## Game mode fidelity

Treat the original mode at its recorded revision as the reference for every team size and variant. Preserve profile IDs, the installed file structure, shared CFG execution order, map overrides, rules and effective values. This includes scoring, damage thresholds, spawn timing, movement and other behavior players experience. The family directory exists only in the repository.

When optimizing, replacing or refactoring a plugin, identify every responsibility it owns. Preserve each gameplay effect even when the setting name, units or provider change. For example, Player Skills can report a Jockey skeet, while Jockey Skeet enforces the damage threshold in Equilibrium and Acemod RV. Keep the original provider for any rule its replacement cannot reproduce.

Compare the affected profiles against the original CFGs and follow their shared files. Check the actual plugin defaults and hooks when a setting moves. Document the mapping and flag any unverified behavior for a focused gameplay check. A successful package build verifies files and paths only.

Follow the [family changelog convention](metadata.md#competitive-profile-families). Adopt changes to gameplay from the original mode and link the source revision. Keep the mode version unchanged for Refined maintenance, including corrections that restore the original behavior.

## Plugin and extension versions

Whenever you modify a plugin or extension in `plugins/`, `extensions/`, `metamod/` or `vsp/`, **bump its version and record the changes in its own `CHANGELOG.md`**. If a change affects multiple components, update each modified component separately.

1. Increment the version in [metadata.json](metadata.md) and in the source or build settings that report the version at runtime. For a bug fix, increment the patch number, for example `1.4.1` → `1.4.2`. Keep the [plugin catalog](plugins.md) in sync where applicable. Preserve the original upstream revision in the component README.
2. Create `CHANGELOG.md` beside the component's `metadata.json` if it does not exist. Add the newest entry first under a heading such as `## 1.4.2 — 2026-12-15`. Describe what changed and any steps server operators or API consumers need to take. Keep previous entries intact.

See the [Tickrate Fixes changelog](../plugins/TickrateFixes/CHANGELOG.md) for an example.

## Credits and licenses

Include both sections in every component README.

- **Credits and source code** identifies authors by name or alias and links directly to the code on GitHub or the author’s download page. Credit the original author and the maintainer of any variant separately. Link the imported revision and identify resources from other sources.
- **Licenses and notices** explains which files each license covers. Preserve original headers, attributions, exceptions and notices. Keep the component license in `LICENSE` and additional or partial license texts in `licenses/`.

The package builds `CREDITS.md` from these headings and the corresponding files. Include an HTTPS source link in the credits. Distinguish explicit terms, a repository license that demonstrably covers the component, and unconfirmed permission. Preserve attribution and identify local modifications. A public copy or an absent header alone does not establish redistribution rights. Verify unresolved permissions before publishing. See [Colors](../libraries/colors/README.md) for an example where the source repository provides a license but the library header does not specify one.

## Changes and verification

Keep [metadata](metadata.md) concise and update documentation with the code. Store generated outputs in `.build/` or `dist/`. Report build results, server checks and pending tests separately.
