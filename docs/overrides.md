# Component overrides

Use an override when a component needs its own compiler invocation or runtime layout. For ordinary plugins, extensions, Metamod plugins and VSPs, keep the standard build and list resources in `scripts/package/package-map.json`. Include-only libraries have no override operations.

## Choose the smallest change

| Need | Component setting | What stays standard |
| --- | --- | --- |
| Plugin subdirectory | `"install": "fixes"` | Compilation and packaging |
| Extension autoload marker | `"autoload": true` | Compilation and packaging |
| Public headers from an optional component | `"optional_dependencies": ["provider_id"]` | Compilation and packaging |
| Different source entry point or build system | `"overrides": ["build"]` | Packaging |
| Custom resource paths or generated configuration | `"overrides": ["package"]` | Compilation |
| Multiple build products that must ship together | `"overrides": ["build", "package"]` | Shared validation and ZIP creation |

Register the component in the package map. Keep its `licenses` list and, for native code, its `binary` path relative to the game directory without the platform suffix. Keep dependencies, tags and version in the component's `metadata.json`. Explain the exception, required tools and expected server paths in its README.

Only explicitly listed operations run. Each replaces its entire standard operation for this component. The runner chooses `scripts/build.py` or `scripts/package.py` under the component root. An undeclared script is ignored. A missing declared script, duplicate operation, invalid result or nonzero exit fails the command. There is no automatic retry with the standard operation.

## Walkthrough with Left 4 DHooks

Try this in a disposable checkout. Left 4 DHooks already works with the standard flow. This example reproduces its normal layout so you can compare the results. Set `plugins/left4dhooks/metadata.json` to the following for the exercise.

```json
{
  "name": "Left 4 DHooks Direct",
  "version": "1.174",
  "tags": ["hooks", "api"],
  "overrides": ["build", "package"]
}
```

### 1. Compile the primary file

Create `plugins/left4dhooks/scripts/build.py`. The runner passes the selected compiler and the ordered include search paths. Adapt the entry point or compiler arguments for your own component.

```python
import json
import subprocess
import sys
from pathlib import Path

ctx = json.load(sys.stdin)
entry = Path(ctx["component"]) / "scripting" / "left4dhooks.sp"
subprocess.run([
    ctx["compiler"], "-E",
    *(f"-i{folder}" for folder in ctx["includes"]),
    "-o" + ctx["output"], str(entry),
], check=True)
```

Write the primary file to `output`. Keep intermediate files in `stage`, which is discarded after compilation. Put any additional products needed by your package script under `build`. The runner validates the new files before replacing `.build/custom/<type>/<id>/`. Standard packaging uses only the primary build product and the usual component resources.

### 2. Stage the runtime files

Create `plugins/left4dhooks/scripts/package.py`. A package override takes responsibility for **all** runtime resources, including any previously listed in the map. The example includes all three Left 4 DHooks resources. For a permanent override, remove redundant resource lists from the map and retain the required license and native binary declarations.

```python
import json
import shutil
import sys
from pathlib import Path

ctx = json.load(sys.stdin)
root = Path(ctx["component"])
stage = Path(ctx["stage"])


def copy(source, destination):
    path = stage / destination
    path.parent.mkdir(parents=True, exist_ok=True)
    shutil.copyfile(source, path)


copy(ctx["output"], ctx["target"])
copy(root / "data/left4dhooks.l4d2.cfg", "addons/sourcemod/data/left4dhooks.l4d2.cfg")
copy(root / "gamedata/left4dhooks.l4d2.txt", "addons/sourcemod/gamedata/left4dhooks.l4d2.txt")
copy(root / "cfg/left4dhooks.cfg", "cfg/sourcemod/left4dhooks.cfg")
```

Use game-relative destinations starting with `addons/`, `cfg/` or `scripts/`. The ZIP writer supplies the `competitive/` prefix. Leave `left4dead2/`, `base/`, server-specific files such as `cfg/server.cfg` and `cfg/autoexec.cfg`, source files, build tools, licenses and release documentation out of the stage. Use regular files and directories. Symlinks and colliding paths fail validation.

### 3. Verify and revert the exercise

Run these commands at the repository root on each target host.

```sh
make deps
make validate-cfg
make package
make validate-artifact
python -m unittest discover -s tests
```

Use `python3` where required. Look for both `Running plugins/left4dhooks/scripts/...` messages during packaging. Confirm that the ZIP contains `competitive/addons/sourcemod/plugins/left4dhooks.smx` and the three destinations above under `competitive/`. Verify the resource contents. Generic validation cannot infer that your plugin needs a particular undeclared file. Add a component test for such requirements.

The offline CFG preflight can see primary plugin paths and standard resources only. Keep CFG files referenced by manual `exec` commands in the standard layout. Full package validation checks the actual staged files.

Try listing just one operation. The other should use the standard path. To restore the original behavior, remove the example's `overrides` field and both example scripts, retain the original resource lists and run `make package` again. Test loading and behavior separately on a development server.

## Script interface

The runner uses its own Python interpreter and the component root as the working directory. Read one JSON object from standard input. Log to standard output or standard error. Return zero on success and propagate subprocess failures. Filesystem paths are absolute strings except for `target`.

| Key | Meaning |
| --- | --- |
| `operation` | `build` or `package` |
| `platform`, `architecture` | `linux` or `win`, and `x86` |
| `component`, `metadata` | Component root and parsed metadata object |
| `deps` | Local dependencies from Make. Native SDKs are under `native/` here. |
| `build` | Fresh output directory during compilation. A private copy of the build products during packaging. |
| `output` | Primary binary path inside `build`. Write it during compilation and read it during packaging. |
| `stage` | Empty scratch directory during compilation. Empty game tree to populate during packaging. |
| `target` | Primary destination relative to the server's `left4dead2/`, with forward slashes and the correct suffix |
| `compiler`, `includes` | SourcePawn build only. Compiler path and existing search directories in order, including available dependency headers. |

Each invocation gets fresh temporary paths. Use the supplied values each time. Package validation runs the package script again and compares the results with the ZIP. Keep it deterministic and offline. Avoid timestamps, random values, downloads and edits to the checkout. These scripts run with the permissions of the local user or CI runner. Review them as executable code. The temporary directories provide separate workspaces. They do not sandbox the scripts.

## Native components

- See the [Actions build script](../extensions/actions/scripts/build.py) for a working extension that reuses the shared native compiler with custom settings and standard packaging.
- [Stripper:Source](../metamod/stripper/README.md) shows how to build multiple libraries and package them with resource trees. Its two scripts check a different export for each binary role.
- Use the host toolchain to build x86 code. Write the final library to `output`, which already ends in `.so` or `.dll`. The verifier checks the architecture and the primary export, `GetSMExtAPI` for SourceMod extensions or `CreateInterface` for Metamod plugins and VSPs.
- Copy the primary file byte for byte to `stage / target`. For a Linux Metamod plugin requiring the loader suffix, a package override may use `<stem>_i486.so` in place of `<stem>.so`.
- A package override for Metamod or VSP must stage one VDF under `addons/metamod/` or `addons/`, respectively. Its quoted `"file"` value must match the mapped binary path. For example, a Metamod component with `"binary": "addons/demo/bin/demo_mm"` can stage `addons/metamod/demo.vdf` with `"file" "addons/demo/bin/demo_mm"`.
- For a SourceMod extension that needs early loading, set `"autoload": true` in its metadata. The packager creates an empty `demo.autoload` beside `demo.ext.so` or `demo.ext.2.l4d2.dll` in either strategy. Omit the field to skip the marker. A script must leave marker creation to the packager.
- Never create the ZIP or write to `dist/` from a component. The shared packager verifies the binaries, descriptors, paths, CFG references, licenses and checksums and writes the archive.
