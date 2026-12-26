"""Prepare the server releases and run the host SourcePawn compiler."""

import shutil
import subprocess
import sys
import tarfile
import tempfile
import zipfile
from pathlib import Path

from scripts.build.checks import verify
from scripts.components import components
from scripts.deps.config import settings
from scripts.deps.releases import release

PREFIX = "addons/sourcemod/scripting/"


def extract(archive, stage, compiler):
    windows = archive.suffix == ".zip"
    with (zipfile.ZipFile(archive) if windows else tarfile.open(archive, "r:gz")) as bundle:
        if windows:
            names = (entry.filename for entry in bundle.infolist() if not entry.is_dir())
        else:
            names = (entry.name for entry in bundle if entry.isfile())
        for name in names:
            if not name.startswith(PREFIX):
                continue
            relative = name[len(PREFIX):]
            if relative != compiler and not relative.startswith("include/"):
                continue
            if "\\" in relative or ":" in relative or any(
                part in ("", ".", "..") for part in relative.split("/")
            ):
                raise ValueError(f"Invalid archive path: {name}")
            output = stage / relative
            output.parent.mkdir(parents=True, exist_ok=True)
            with (bundle.open(name) if windows else bundle.extractfile(name)) as src:
                with output.open("xb") as dst:
                    shutil.copyfileobj(src, dst)
    if not (stage / compiler).is_file() or not (stage / "include/sourcemod.inc").is_file():
        raise ValueError("Missing compiler or standard includes in SourceMod archive.")
    if not windows:
        (stage / compiler).chmod(0o755)


def main(platform, action):
    config = settings()
    if action == "metamod":
        release(config, platform, "MMS").fetch()
        return
    sm = release(config, platform, "SM")
    directory = sm.archive.parent
    executable = "spcomp64.exe" if platform == "win" else "spcomp64"
    if action == "deps":
        from scripts.deps import smx_cache
        if platform == "linux" and smx_cache.enabled():
            from dataclasses import replace
            smx_cache.resolve(sm.archive, sm.digest,
                              lambda path: replace(sm, archive=path).fetch(), private=True)
        else:
            sm.fetch()
        with tempfile.TemporaryDirectory(dir=directory) as tmp:
            stage = Path(tmp)
            extract(sm.archive, stage, executable)
            shutil.copytree(stage / "include", directory / "include", dirs_exist_ok=True)
            (stage / executable).replace(directory / executable)
        print(f"SourcePawn compiler and includes ready in {directory}")
    elif action == "build":
        scripting = Path(config.get("SM_SCRIPTING") or directory)
        compiler = config.get("SPCOMP") or scripting / executable
        providers = components()
        Path(".build").mkdir(exist_ok=True)
        for item in providers.values():
            if item.kind != "plugins":
                continue
            source = item.root / "scripting"
            includes = [source, source / "include"]
            for dep in item.meta.get("dependencies", []) + item.meta.get("optional_dependencies", []):
                provider = providers.get(dep)
                if provider:
                    api = "scripting/include" if provider.kind == "plugins" else "include"
                    includes.append(provider.root / api)
            includes.append(scripting / "include")
            includes = [str(d.resolve()) for d in includes if d.is_dir()]
            if item.overrides("build"):
                compiler_path = str(Path(shutil.which(str(compiler)) or compiler).resolve())
                item.custom_build(compiler=compiler_path, includes=includes)
                continue
            if not (scripting / "include/sourcemod.inc").is_file():
                raise ValueError("Missing SourceMod includes. Run make deps-smx or set SM_SCRIPTING.")
            print(f"Building {item.name}", flush=True)
            with tempfile.TemporaryDirectory(dir=".build") as tmp:
                output = Path(tmp) / item.output.name
                subprocess.run([compiler, "-E", *(f"-i{d}" for d in includes),
                                f"-o{output}", source / f"{item.name}.sp"], check=True)
                verify(output, "plugins")
                output.replace(item.output)
    else:
        raise ValueError("Expected deps, metamod or build.")


if __name__ == "__main__":
    try:
        main(*sys.argv[1:])
    except (OSError, ValueError, subprocess.CalledProcessError, tarfile.TarError,
            zipfile.BadZipFile) as exc:
        sys.exit(f"SourcePawn toolchain failed: {exc}")
