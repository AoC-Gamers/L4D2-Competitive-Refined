"""Build the L4D2 NextBot implementation with action constructors enabled."""

import json
from pathlib import Path
import sys

ctx = json.load(sys.stdin)
component = Path(ctx["component"])
sys.path.insert(0, str(component.parents[1]))
from scripts.build.native import compile_native

sdk = component / "src/sdk"
windows = ctx["platform"] == "win"
defines = ["INCLUDE_ACTIONS_CONSTRUCTOR"]
if windows:
    defines.append("_CRT_NO_VA_START_VALIDATION")
else:
    # Match the SDK calling conventions even in units that include actions_tools.h first.
    defines.extend(["__cdecl=", "__stdcall=__attribute__ ((__stdcall__))", "_GLIBCXX_USE_CXX11_ABI=0"])

compile_native(
    component, ctx["metadata"], Path(ctx["output"]),
    extra_includes=[sdk / "shared", sdk / "l4d2", sdk / "l4d2/nextbot"],
    extra_defines=defines,
    extra_link=[] if windows else ["-static-libstdc++"],
)
