"""Build Stripper's loader, parser with static PCRE2, and L4D2 game module."""

import json
import os
from pathlib import Path
import subprocess
import sys

ctx = json.load(sys.stdin)
component = Path(ctx["component"])
repo = component.parents[1]
sys.path.insert(0, str(repo))
from scripts.build.native import compile_native
from scripts.build.checks import verify

src = component / "src"
pcre = repo / "libraries/pcre2/src"
mm = Path(ctx["deps"]) / "native/metamod-source/core"
stage = Path(ctx["stage"])
build = Path(ctx["build"])
loader = Path(ctx["output"])
core = build / ("stripper.core" + loader.suffix)
game = build / ("stripper.16.l4d2" + loader.suffix)
windows = ctx["platform"] == "win"


def run(*args):
    subprocess.run(args, cwd=stage, check=True)


# Compile only the 8-bit PCRE2 implementation, without the optional JIT.
units = sorted(pcre.glob("*.c"))
defines = ["-DHAVE_CONFIG_H", "-DPCRE2_CODE_UNIT_WIDTH=8", "-DSUPPORT_PCRE2_8",
           "-DPCRE2_STATIC", "-DSUPPORT_UNICODE", "-DHAVE_MEMMOVE", "-DNDEBUG"]
includes = ["-I" + str(path) for path in (pcre, mm, mm / "sourcehook")]
if windows:
    run("cl", "/nologo", "/O2", "/MT", "/c", "/TC", "/D_CRT_SECURE_NO_WARNINGS",
        *defines, *includes, *units)
    cpp = ["cl", "/nologo", "/O2", "/MT", "/LD", "/EHsc", "/std:c++17",
           "/DWIN32", "/D_CRT_SECURE_NO_WARNINGS", "/DNDEBUG", *includes]
    run(*cpp, src / "loader/stripper_loader.cpp", "/Fe:" + str(loader), "/link", "/MACHINE:X86")
    run(*cpp, src / "parser.cpp", src / "support.cpp", *sorted(stage.glob("pcre2_*.obj")),
        "/Fe:" + str(core), "/link", "/MACHINE:X86")
else:
    flags = ["-m32", "-O2", "-fPIC", *includes]
    run(os.getenv("CC", "gcc"), *flags, "-fvisibility=hidden", "-c", *defines, *units)
    cpp = [os.getenv("CXX", "g++"), *flags, "-std=c++17", "-D_LINUX", "-DPOSIX", "-Dstricmp=strcasecmp",
           "-DNDEBUG", "-shared", "-Wl,-z,defs"]
    run(*cpp, src / "loader/stripper_loader.cpp", "-ldl", "-o", loader)
    # Keep the core's allocator overrides private to the parser.
    (stage / "core.map").write_text("{ global: LoadStripper; local: *; };\n")
    run(*cpp, "-Wl,--version-script=core.map", src / "parser.cpp", src / "support.cpp",
        *sorted(stage.glob("pcre2_*.o")), "-o", core)

verify(loader, "metamod", exports=["CreateInterface_MMS"])
verify(core, "helper", exports=["LoadStripper"])
version = ctx["metadata"]["version"]
(stage / "stripper_version_auto.h").write_text(f'#define STRIPPER_FULL_VERSION "{version}"\n')
compile_native(component, ctx["metadata"], game, source_dir=src / "gameshim",
               extra_includes=[stage], extra_defines=[] if windows else ["_GLIBCXX_USE_CXX11_ABI=0"])
