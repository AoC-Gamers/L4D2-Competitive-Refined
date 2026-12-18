"""Build the Linux x86 extension with SourceMod's pinned SafetyHook and Zydis."""
import json
from pathlib import Path
import sys

ctx = json.load(sys.stdin)
component = Path(ctx["component"])
sys.path.insert(0, str(component.parents[1]))
from scripts.build.native import compile_native

sdk = Path(ctx["deps"]) / "native"
hook = sdk / "safetyhook"
units = ("allocator", "easy", "inline_hook", "mid_hook", "utility", "vmt_hook", "os.linux")
compile_native(
    component, ctx["metadata"], Path(ctx["output"]),
    extra_includes=[hook / "include", hook / "zydis"],
    extra_sources=[sdk / "hl2sdk/tier1/convar.cpp", hook / "zydis/Zydis.c",
                   *(hook / "src" / (unit + ".cpp") for unit in units)],
    extra_link=["-pthread", "-Wl,-rpath,$ORIGIN/../../../../bin"],
)
