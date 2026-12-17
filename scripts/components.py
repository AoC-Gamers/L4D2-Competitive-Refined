"""Shared component selection and the explicit build/package override contract."""

import json
import re
import subprocess
import sys
import tempfile
from dataclasses import dataclass
from pathlib import Path, PurePosixPath

from scripts.build.checks import verify

MAP = Path("scripts/package/package-map.json")
PLATFORM = "win" if sys.platform == "win32" else "linux"
SUFFIX = ".dll" if PLATFORM == "win" else ".so"
NATIVE = {"extensions", "metamod", "vsp"}
RESOURCES = {
    "gamedata": "addons/sourcemod/gamedata",
    "configs": "addons/sourcemod/configs",
    "translations": "addons/sourcemod/translations",
    "data": "addons/sourcemod/data",
    "cfg": "cfg/sourcemod",
}


def safe(path):
    parts = str(path).split("/")
    if any(not re.fullmatch(r"[a-zA-Z0-9_-][a-zA-Z0-9_.-]*", p) or p.endswith(".") for p in parts):
        raise ValueError(f"Invalid package path: {path}")
    return PurePosixPath(path)


def strings(values, label):
    if (not isinstance(values, list) or not all(isinstance(v, str) and v.strip() for v in values)
            or len(values) != len(set(values))):
        raise ValueError(f"{label} must be a list of unique nonempty strings")
    return values


@dataclass
class Component:
    root: Path
    spec: dict
    meta: dict

    @property
    def kind(self):
        return self.root.parent.name

    @property
    def name(self):
        return self.root.name

    def overrides(self, operation):
        return operation in self.meta.get("overrides", [])

    @property
    def target(self):
        """Primary file relative to the game's left4dead2 directory."""
        if self.kind == "plugins":
            return PurePosixPath("addons/sourcemod/plugins") / self.meta.get("install", "") / (self.name + ".smx")
        return safe(self.spec["binary"] + SUFFIX)

    @property
    def output(self):
        folder = Path(".build")
        if self.overrides("build"):
            folder = folder / "custom" / self.kind / self.name
        elif self.kind != "plugins":
            folder /= self.kind
        return folder / self.target.name

    def script(self, operation):
        return self.root / "scripts" / (operation + ".py")

    def validate(self):
        meta = self.meta
        label = self.root.as_posix()
        if not isinstance(meta, dict) or not isinstance(self.spec, dict):
            raise ValueError(f"{label}: expected JSON objects")
        for field in ("name", "version"):
            if not isinstance(meta.get(field), str) or not meta[field].strip():
                raise ValueError(f"{label}: missing or invalid {field}")
        strings(meta.get("tags"), f"{label}: tags")
        platforms = strings(meta.get("platforms", ["linux", "win"]), f"{label}: platforms")
        if not platforms or set(platforms) - {"linux", "win"}:
            raise ValueError(f"{label}: platforms must contain linux and/or win")
        for field in ("dependencies", "optional_dependencies"):
            strings(meta.get(field, []), f"{label}: {field}")
        if "install" in meta:
            if self.kind != "plugins" or not isinstance(meta["install"], str):
                raise ValueError(f"{label}: install is a plugin subdirectory")
            safe(meta["install"])
        if "autoload" in meta and (self.kind != "extensions" or type(meta["autoload"]) is not bool):
            raise ValueError(f"{label}: autoload must be an extension boolean")
        required = set(meta.get("dependencies", []))
        optional = set(meta.get("optional_dependencies", []))
        if required & optional or self.name in required | optional:
            raise ValueError(f"{label}: overlapping dependencies or self-dependency")
        for op in strings(meta.get("overrides", []), f"{label}: overrides"):
            if op not in ("build", "package") or self.kind == "libraries":
                raise ValueError(f"{label}: unsupported override {op!r}")
            path = self.script(op)
            if not path.is_file() or path.is_symlink() or path.parent.is_symlink():
                raise ValueError(f"{label}: missing or linked override {path}")
        if self.kind in NATIVE:
            binary = self.spec.get("binary")
            if not isinstance(binary, str) or not binary.startswith("addons/"):
                raise ValueError(f"{label}: expected a native binary path under addons/")
            safe(binary)
            if binary.endswith((".so", ".dll")):
                raise ValueError(f"{label}: omit the native platform suffix")
            if self.kind == "extensions" and not binary.startswith("addons/sourcemod/extensions/"):
                raise ValueError(f"{label}: extension must install under addons/sourcemod/extensions/")
            if meta.get("autoload") and not re.search(r"/[^/]+\.ext(?:\.[^/]+)?$", binary):
                raise ValueError(f"{label}: autoload requires an extension name such as example.ext")
        if not strings(self.spec.get("licenses"), f"{label}: licenses"):
            raise ValueError(f"{label}: missing licenses")
        for field, paths in self.spec.items():
            if field == "binary" and self.kind in NATIVE:
                continue
            if field != "licenses" and field not in RESOURCES:
                raise ValueError(f"{label}: unsupported resource {field}")
            for path in strings(paths, f"{label}: {field}"):
                safe(path)

    def run(self, operation, build, stage, **extra):
        if not self.overrides(operation):
            raise ValueError(f"{self.root}: undeclared override {operation}")
        context = dict(operation=operation, platform=PLATFORM, architecture="x86",
                       component=str(self.root.resolve()), metadata=self.meta,
                       deps=str(Path("deps").resolve()), build=str(build.resolve()),
                       stage=str(stage.resolve()), output=str((build / self.target.name).resolve()),
                       target=self.target.as_posix(), **extra)
        print(f"Running {self.script(operation)}", flush=True)
        result = subprocess.run([sys.executable, "-B", str(self.script(operation).resolve())],
                                input=json.dumps(context), text=True, cwd=self.root)
        if result.returncode:
            raise ValueError(f"{self.script(operation)} exited with status {result.returncode}")

    def custom_build(self, **extra):
        """Publish a fresh component directory only after validating its outputs."""
        dest = self.output.parent
        dest.parent.mkdir(parents=True, exist_ok=True)
        with tempfile.TemporaryDirectory(dir=dest.parent) as tmp:
            build, stage = Path(tmp) / "build", Path(tmp) / "stage"
            build.mkdir()
            stage.mkdir()
            self.run("build", build, stage, **extra)
            primary = build / self.target.name
            if build.is_symlink():
                raise ValueError(f"Linked build directory for {self.root}")
            verify(primary, self.kind)
            for path in regular_files(build):
                if path != primary and path.suffix.lower() in (".dll", ".so", ".smx"):
                    verify(path, "helper")
            backup = Path(tmp) / "previous"
            if dest.exists():
                dest.rename(backup)
            try:
                build.rename(dest)
            except OSError:
                if backup.exists():
                    backup.rename(dest)
                raise


def regular_files(folder):
    if folder.is_symlink() or not folder.is_dir():
        raise ValueError(f"Invalid output directory: {folder}")
    for path in sorted(folder.rglob("*")):
        if path.is_symlink() or not (path.is_file() or path.is_dir()):
            raise ValueError(f"Unexpected link or special file: {path}")
        if path.is_file():
            yield path


def components():
    result = {}
    outputs = set()
    identifiers = set()
    mapping = json.loads(MAP.read_text(encoding="utf-8"))
    for key, spec in mapping.items():
        kind, name = safe(key).parts
        root = Path(key)
        if kind not in NATIVE | {"plugins", "libraries"} or root.is_symlink() or root.parent.is_symlink():
            raise ValueError(f"Invalid component: {key}")
        if name.casefold() in identifiers:
            raise ValueError(f"Duplicate component: {key}")
        identifiers.add(name.casefold())
        item = Component(root, spec, json.loads((root / "metadata.json").read_text(encoding="utf-8")))
        item.validate()
        if PLATFORM not in item.meta.get("platforms", ["linux", "win"]):
            continue
        if kind != "libraries":
            path = item.output.as_posix().casefold()
            if path in outputs:
                raise ValueError(f"Duplicate build output: {path}")
            outputs.add(path)
        result[name] = item
    for item in result.values():
        missing = set(item.meta.get("dependencies", [])) - result.keys()
        if missing:
            raise ValueError(f"Missing dependencies for {item.root}: {sorted(missing)}")
    return result
