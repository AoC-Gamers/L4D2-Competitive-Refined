# Working on L4D2 Competitive Refined

These instructions apply throughout the repository. Read the [project overview and documentation index](README.md#documentation) and check `git status --short` before editing. Preserve unrelated changes.

## Language

Use English for project documentation, new file and directory names, metadata, tags, new code and comments, diagnostics, build and CI messages, commits, issues, templates and pull requests. Preserve imported code and comments, original credits, legal notices and player translations. Follow the [language policy](docs/rules.md#language).

## Before changing a component

1. Read its README and `metadata.json`. Identify the APIs it provides or consumes and check affected components.
2. Follow the [repository structure](docs/structure.md) to keep resources with their owner and preserve server paths.
3. Apply the [repository rules](docs/rules.md) when importing code. Record the source revision and credits in the component README and preserve license headers.
4. Follow the [metadata guide](docs/metadata.md) for version, tag, dependency or installation changes. See [component overrides](docs/overrides.md) for custom builds and packaging.
5. Update the relevant guide when a shared convention changes. Link new guides from the [root index](README.md#documentation).

## Before handing off

- For each modified plugin or extension, verify the [version bump and component changelog](docs/rules.md#plugin-and-extension-versions). The new version must match across `metadata.json`, the runtime version where declared and the latest `CHANGELOG.md` entry.
- Check edited links and JSON files.
- Use the [root Makefile](Makefile) and the [development guide](docs/development.md) for applicable builds. Run `make deps` followed by `make build`. Both detect the host automatically. For a single component type, pair its setup and build targets, such as `make deps-vsp` followed by `make build-vsp`. Test affected consumers after changing a shared API.
- For [CI changes](docs/ci.md), run `actionlint .github/workflows/*.yml` and verify the Make commands in a clean checkout without a local `.env`.
- For [manual configurations](cfg/README.md), follow the [game mode fidelity rules](docs/rules.md#game-mode-fidelity). Preserve upstream gameplay, structure and effective settings. Separate upstream changes from Refined maintenance in the [family changelog](docs/metadata.md#recording-updates). Edit the CFG files directly and run `make validate-cfg`.
- For [packaging changes](docs/packaging.md), check the package map and run `make package` followed by `make validate-artifact`.
- Review new and changed files. Keep local `.env` settings private. Update `.env.example` for deliberate changes to shared defaults. Keep generated binaries, `.build/` and `dist/` out of commits.
- Report what you verified and what remains untested. Distinguish compilation, server loading and gameplay checks.
