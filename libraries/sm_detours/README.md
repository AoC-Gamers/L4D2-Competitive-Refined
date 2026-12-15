# SourceMod CDetour

Actions, Charger Impact Fix and Resolve Collision Fix use the pre-SafetyHook CDetour implementation. This component keeps the original `CDetour/`, `asm/` and `libudis86/` directories together under `src/`. The extensions still use the project's pinned SourceMod SDK for their public interfaces.

Declare `sm_detours` in an extension's `dependencies` to compile these sources into that extension. Each consumer supplies its own `extension.h`. The library has no standalone binary or server configuration. CollisionHook retains its own upstream implementation.

## Credits and source code

- **Authors** · AlliedModders and contributors. The bundled udis86 sources credit Vivek Thampi.
- **Source code** · [AlliedModders SourceMod 1.11, public directory](https://github.com/alliedmodders/sourcemod/tree/f53cb134ef83b580c83e1f4bf35f60d11c4571dd/public)

## Licenses and notices

See the original [SourceMod license and exceptions](licenses/LICENSE.txt), [GPLv2](licenses/GPLv2.txt) and [GPLv3](licenses/GPLv3.txt). The bundled udis86 files retain their own redistribution terms and disclaimers in their headers. The package includes the collected notices alongside the license texts.

[Metadata](metadata.json)
