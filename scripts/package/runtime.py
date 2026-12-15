"""Select one packaging strategy per component and validate the resulting game files."""

import re
import shutil
import tempfile
from pathlib import Path, PurePosixPath

from scripts.build.checks import verify
from scripts.components import PLATFORM, RESOURCES, regular_files, safe


def standard(item):
    if item.kind != "libraries":
        yield item.target, item.output
    if item.kind in ("metamod", "vsp"):
        descriptor = item.root / (item.name + ".vdf")
        folder = "addons/metamod" if item.kind == "metamod" else "addons"
        yield PurePosixPath(folder) / descriptor.name, descriptor
    for folder, target in RESOURCES.items():
        for filename in item.spec.get(folder, []):
            yield PurePosixPath(target) / filename, item.root / folder / filename


def custom(item, folder):
    build, stage = folder / "build", folder / "stage"
    build.mkdir()
    stage.mkdir()
    # Give the script a private copy. Validation can run the same operation again.
    if item.overrides("build"):
        for path in regular_files(item.output.parent):
            dest = build / path.relative_to(item.output.parent)
            dest.parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(path, dest)
    else:
        shutil.copyfile(item.output, build / item.output.name)
    item.run("package", build, stage)
    for path in regular_files(stage):
        yield safe(path.relative_to(stage).as_posix()), path


def collect(item, entries, add):
    """Common checks also apply when package.py supplies the complete layout."""
    descriptor = None
    found = item.kind == "libraries"
    primary = None if found else item.target
    alias = None
    if PLATFORM == "linux" and item.kind == "metamod" and item.overrides("package"):
        alias = primary.with_name(primary.stem + "_i486.so")
    for target, source in entries:
        if target.as_posix().casefold() in ("cfg/server.cfg", "cfg/autoexec.cfg"):
            raise ValueError(f"{item.root}: server-specific destination {target}")
        if target.parts[0] not in ("addons", "cfg", "scripts"):
            raise ValueError(f"{item.root}: invalid game destination {target}")
        suffix = target.suffix.lower()
        if suffix == ".autoload":
            raise ValueError(f"{item.root}: use the autoload metadata field")
        if target in (primary, alias):
            if found:
                raise ValueError(f"{item.root}: duplicate primary output")
            if source != item.output and source.read_bytes() != item.output.read_bytes():
                raise ValueError(f"{item.root}: staged binary differs from build")
            found = True
        elif suffix in (".smx", ".so", ".dll"):
            verify(source, "helper")
        elif suffix == ".vdf":
            folder = "addons/metamod" if item.kind == "metamod" else "addons"
            if item.kind not in ("metamod", "vsp") or target.parent.as_posix() != folder or descriptor:
                raise ValueError(f"{item.root}: unexpected VDF {target}")
            descriptor = source
        add(source, target)
    if not found:
        raise ValueError(f"{item.root}: missing primary output {item.target}")
    if item.kind in ("metamod", "vsp"):
        binary = item.spec["binary"]
        expected = {binary}
        if binary.endswith("_i486"):
            expected.add(binary.removesuffix("_i486"))
        paths = re.findall(r'"file"\s*"([^"]+)"', descriptor.read_text(encoding="utf-8")) if descriptor else []
        if len(paths) != 1 or paths[0] not in expected:
            raise ValueError(f"{item.root}: missing VDF or descriptor does not match {binary}")
    if item.meta.get("autoload"):
        name = item.target.name.split(".ext.", 1)[0]
        add(None, item.target.with_name(name + ".autoload"))


def package(item, add):
    if item.kind == "plugins" and not item.overrides("build"):
        if not (item.root / "scripting" / (item.name + ".sp")).is_file():
            raise ValueError(f"Missing plugin source: {item.root}")
    if item.kind != "libraries":
        verify(item.output, item.kind)
    if item.overrides("package"):
        with tempfile.TemporaryDirectory() as tmp:
            collect(item, custom(item, Path(tmp)), add)
    else:
        collect(item, standard(item), add)
