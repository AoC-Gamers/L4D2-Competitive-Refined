# Source Scramble

Provides SourcePawn memory blocks and game configuration utilities. Declare `sourcescramble` in consumer metadata and use `#include <sourcescramble>`.

SourceMod loads this extension on demand. Keep consumer-specific gamedata with each plugin. SirPlease does not ship the optional upstream manager plugin or its configuration, so this component excludes them.

## Build

Run `make deps-extensions` followed by `make build-extensions` from the repository root. This extension has a generic binary name without the engine suffix.

## Restoring page permissions

Install Refined Source Scramble 0.8.2 before adding this setting to consumer gamedata. Earlier versions reject unknown keys. Inside a named `MemPatches` entry or its platform section, add the following line.

```text
"restore_permissions" "1"
```

Each `Enable()` and `Disable()` records the current protections of every affected page, adds write access where necessary and restores the recorded protections before returning successfully. Closing the handle disables an active patch. Check the result of `Enable()`. A failed disable raises a native error and retains the backup for cleanup. Monitor SourceMod errors if the operating system refuses recovery.

Omitting the key or setting it to `"0"` keeps the legacy writable behavior. Migrate direct writes through `MemoryPatch.Address` first. A subsequent `StoreToAddress` can independently change permissions or fault on a read-only page. Serialize edits and avoid overlapping patches. This setting preserves existing write access, including access left by another extension.

### Detours

If a detour leaves a function entry page writable, use `CodePageGuard.Capture(config, signature)` **before** installing it. Capture one guard per entry page. A missing signature or a page that is already writable returns null. Call `guard.Restore()` immediately after attaching and again after detaching, then delete the guard. Check each result and unwind installed hooks on failure. Closing the guard retries restoration.

The guard covers only the page containing the signature. It accepts an unchanged RX page or removes write access from an RWX page captured as RX. It never changes instruction bytes. Keep the module mapped and coordinate with any other writers for the lifetime of the guard.

See the [changelog](CHANGELOG.md).

## Credits and source code

- **Author** · nosoop.
- **Source code** · [nosoop/SMExt-SourceScramble at 815d2ff2](https://github.com/nosoop/SMExt-SourceScramble/tree/815d2ff2acb9d8cdcde373bb3b7c4e374215dd87)
- **Integration** · The selected revision was the upstream branch tip at the [SirPlease update](https://github.com/SirPlease/L4D2-Competitive-Rework/commit/7b2ea406a03dccfc77cc5303ae0fff4350b59225). The public include comes from the [competitive distribution](https://github.com/SirPlease/L4D2-Competitive-Rework/tree/85139a242fafc913add3862c7066880b0ed9b991/addons/sourcemod/scripting/include).

## Licenses and notices

The upstream [GPLv3 text](LICENSE) accompanies the extension. The original SourceMod headers retain their individual notices and exceptions. See the [SourceMod terms and exceptions](licenses/sourcemod/LICENSE.txt) for the SDK files. The build retains the original source headers.

[Metadata](metadata.json)
