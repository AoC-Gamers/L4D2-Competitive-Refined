"""Build the native L4D2 components for the current host."""
from pathlib import Path
import os
import subprocess
import sys
import tempfile

from scripts.components import components
from scripts.build.checks import verify

ROOT = Path(__file__).resolve().parents[2]
SDK = ROOT / "deps/native"
HL = SDK / "hl2sdk"
MM = SDK / "metamod-source/core"
SM = SDK / "sourcemod"
WINDOWS = sys.platform == "win32"
HOOKS = ["sourcehook", "sourcehook_impl_chookidman", "sourcehook_impl_cproto",
         "sourcehook_hookmangen", "sourcehook_hookmangen_x86", "sourcehook_impl_chookmaninfo", "sourcehook_impl_cvfnptr"]


def build(kind):
    for item in components().values():
        if item.kind != kind:
            continue
        if item.overrides("build"):
            item.custom_build()
        else:
            standard_build(item)


def standard_build(item):
    compile_native(item.root.resolve(), item.meta, item.output.absolute())


def sources_in(directory):
    return sorted(p for p in directory.rglob("*") if p.suffix in (".cpp", ".cc", ".cxx", ".c"))


def compile_native(component, metadata, target, *, extra_includes=(), extra_defines=(),
                   extra_link=(), extra_sources=(), source_dir=None):
    """Compile a native component, optionally with project-specific toolchain settings."""
    kind = component.parent.name
    src = source_dir or component / "src"
    sources = sources_in(src)
    sources.extend(extra_sources)
    if not sources:
        raise ValueError(f"Missing native sources: {src}")
    if kind == "vsp":
        sources.extend(MM / "sourcehook" / (hook + ".cpp") for hook in HOOKS)
    includes = [src, *extra_includes]
    if kind == "extensions":
        includes.extend([src / "sdk", src / "CDetour"])
        if not any(p.name == "smsdk_ext.cpp" for p in sources):
            sources.append(SM / "public/smsdk_ext.cpp")
        for dependency in metadata.get("dependencies", []):
            library = ROOT / "libraries" / dependency / "src"
            if library.is_dir():
                includes.append(library)
                sources.extend(sources_in(library))
    includes.extend([MM, MM / "sourcehook"])
    if kind in ("extensions", "vsp"):
        includes.extend([SM / "public", SM / "core/logic", SDK / "amtl", SDK / "amtl/amtl"])
    if kind == "extensions":
        includes.extend([SM / "public/extensions", SDK / "sourcepawn/include"])
    includes.extend(HL / d for d in ["public", "public/engine", "public/mathlib",
        "public/vstdlib", "public/tier0", "public/tier1", "public/game/server",
        "public/toolframework", "game/shared", "common"])
    defines = ["NDEBUG", "SOURCE_ENGINE=15", "SE_LEFT4DEAD2=15", "_L4D2",
               "NETWORK_VARS_ENABLED"]
    if kind == "extensions":
        defines += ["SOURCEMOD_BUILD", "SDK_EXPORTS", "HAVE_STRING_H"]
    if WINDOWS:
        defines += ["WIN32", "_WINDOWS", "COMPILER_MSVC", "COMPILER_MSVC32",
                    "_CRT_SECURE_NO_WARNINGS", "_CRT_NONSTDC_NO_DEPRECATE"]
        command = ["cl", "/nologo", "/LD", "/O2", "/MT", "/EHsc", "/std:c++17"]
        libs = [HL / "lib/public" / (lib + ".lib") for lib in ["tier1", "mathlib", "tier0", "vstdlib"]]
        link = ["/link", "/MACHINE:X86", "legacy_stdio_definitions.lib", "user32.lib", "advapi32.lib"]
    else:
        # The Windows SDK exposes g_pMemAlloc to Actions only with allocator overrides enabled.
        defines += ["NO_HOOK_MALLOC", "NO_MALLOC_OVERRIDE",
                    "_LINUX", "POSIX", "COMPILER_GCC", "HAVE_STDINT_H", "GNUC",
                    "stricmp=strcasecmp", "_stricmp=strcasecmp", "strnicmp=strncasecmp",
                    "_strnicmp=strncasecmp", "_snprintf=snprintf", "_vsnprintf=vsnprintf",
                    "_alloca=alloca", "strcmpi=strcasecmp"]
        command = [os.getenv("CXX", "g++"), "-std=c++17", "-m32", "-msse", "-O2",
                   "-fno-strict-aliasing", "-fvisibility=hidden", "-fvisibility-inlines-hidden",
                   "-fPIC", "-shared", "-Wno-register", "-Wno-attributes"]
        libs = [HL / "lib/linux" / f for f in ["tier1_i486.a", "mathlib_i486.a"]]
        link = ["-L" + str(HL / "lib/linux"), "-ltier0_srv", "-lvstdlib_srv", "-ldl", "-lm", "-Wl,-z,defs"]
    defines.extend(extra_defines)
    link.extend(extra_link)
    dest = target.parent
    dest.mkdir(parents=True, exist_ok=True)
    output = target.name
    with tempfile.TemporaryDirectory(dir=dest) as tmp:
        flags = ["/Fe:" + output] if WINDOWS else ["-o", output]
        command += flags + ["-D" + d for d in defines] + ["-I" + str(i) for i in includes]
        print(f"Building {output} for L4D2 x86", flush=True)
        # Compile C separately on Linux so C++ name mangling cannot change C imports.
        if not WINDOWS:
            for index, source in enumerate(sources):
                if source.suffix != ".c":
                    continue
                obj = f"unit{index}.o"
                subprocess.run([os.getenv("CC", "gcc"), "-m32", "-fPIC", "-O2", "-fvisibility=hidden",
                                *["-D" + d for d in defines], *["-I" + str(i) for i in includes],
                                "-c", source, "-o", obj], cwd=tmp, check=True)
                sources[index] = obj
        subprocess.run(command + sources + libs + link, cwd=tmp, check=True)
        verify(Path(tmp) / output, kind)
        (Path(tmp) / output).replace(dest / output)


if __name__ == "__main__":
    try:
        build(sys.argv[1])
    except ValueError as error:
        sys.exit(str(error))
    except FileNotFoundError as error:
        sys.exit(f"Missing build input or tool: {error.filename}. See docs/development.md.")
    except subprocess.CalledProcessError as error:
        sys.exit(error.returncode)
