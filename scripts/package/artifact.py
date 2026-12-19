"""Assemble and verify the host's L4D2 server ZIP without network access."""

import argparse
import hashlib
import json
import os
from pathlib import Path, PurePosixPath
import re
import subprocess
import sys
import tempfile
from tarfile import TarError
from zipfile import BadZipFile, ZipFile, ZipInfo, ZIP_DEFLATED

from scripts.build.native import HOOKS, MM, SM as SM_SDK
from scripts.components import components as load_components, safe
from scripts.deps.config import settings
from scripts.package import base, cfg, publication, runtime

PLATFORM = "windows" if sys.platform == "win32" else "linux"
OS_TAG = "win" if PLATFORM == "windows" else "linux"
OUTPUT = Path("dist") / f"l4d2cr-{OS_TAG}-dev.zip"
GAME = PurePosixPath("competitive")
SM = GAME / "addons/sourcemod"


def sha(data):
    return hashlib.sha256(data).hexdigest()


def source_notices(root, kind):
    """Keep the original copyright blocks with the binaries, outside the game tree."""
    sources = sorted(p for p in root.rglob("*") if p.suffix in {".cpp", ".h", ".hpp", ".cc", ".cxx", ".c", ".sp", ".inc"})
    if kind == "extensions" and not any(p.name == "smsdk_ext.cpp" for p in sources):
        sources.extend(SM_SDK / "public" / name for name in ("smsdk_ext.cpp", "smsdk_ext.h"))
    if kind == "vsp":
        sources += [MM / "sourcehook" / (name + ".cpp") for name in HOOKS]
    blocks = {}
    for source in sources:
        if source.is_symlink():
            raise ValueError(f"Symlink in source notices: {source}")
        raw = source.read_bytes()
        try:
            text = raw.decode("utf-8-sig")
        except UnicodeDecodeError:
            text = raw.decode("cp1252")
        text = text.replace("\r\n", "\n")
        for block in re.findall(r"/\*.*?\*/|^[ \t]*//[^\n]*(?:\n[ \t]*//[^\n]*)*", text, re.S | re.M):
            if re.search(r"copyright|license:|all rights reserved|special exception|GNU General Public License", block, re.I):
                if source.is_relative_to(SM_SDK):
                    label = source.relative_to(SM_SDK.parent)
                elif source.is_relative_to(MM):
                    label = source.relative_to(MM)
                else:
                    label = source.relative_to(root)
                blocks.setdefault(block, []).append(label.as_posix())
    if not blocks and kind in ("extensions", "metamod", "vsp"):
        raise ValueError(f"No native notices found for {root}")
    return "\n\n".join(", ".join(paths) + "\n" + block for block, paths in blocks.items()).encode()


def check_configs(files):
    def under(folder, suffix):
        prefix = f"{folder}/"
        return {name[len(prefix):]: data for name, data in files.items()
                if name.startswith(prefix) and name.endswith(suffix)}

    # Stripper filters use entity blocks, not console commands.
    configs = {name: data for name, data in under(GAME / "cfg", ".cfg").items()
               if not name.startswith("stripper/")}
    filter_paths = {PurePosixPath(name).parent.relative_to(GAME).as_posix()
                    for name in files if name.startswith((f"{GAME}/cfg/stripper/", f"{GAME}/addons/stripper/"))
                    and name.endswith("/global_filters.cfg")}
    plugins = under(SM / "plugins", ".smx")
    plugins.update(under("base/addons/sourcemod/plugins", ".smx"))
    resources = under(GAME / "cfg", ".txt")
    menu = files.get(f"{SM}/configs/matchmodes.txt")
    cfg.validate(configs, plugins, filter_paths, resources, menu)
    print(f"Checked {len(configs)} CFGs against {len(plugins)} packaged plugin paths.")


def check_runtime(files):
    for name in files:
        path = PurePosixPath(name.lower())
        if "scripting" in path.parts or path.suffix in {".sp", ".inc", ".c", ".cpp", ".h", ".hpp", ".cc", ".cxx", ".py"}:
            raise ValueError(f"Source file in runtime package: {name}")


def inventory():
    files = {}
    documents = {}
    seen = set()
    components = {}

    def add(source, target):
        name = safe(target).as_posix()
        if name.casefold() in seen:
            raise ValueError(f"Duplicate destination: {name}")
        if source is None and name.endswith(".autoload"):
            seen.add(name.casefold())
            files[name] = b""
            return
        if any(p.is_symlink() for p in (source, *source.parents)):
            raise ValueError(f"Symlink in package input: {source}")
        data = source.read_bytes()
        # An empty map filter can deliberately replace an earlier version on update.
        if not data and not re.fullmatch(r"competitive/cfg/stripper/[^/]+/maps/[^/]+[.]cfg", name):
            raise ValueError(f"Empty package input: {source}")
        seen.add(name.casefold())
        destination = files if name.startswith((f"{GAME}/", "templates/")) else documents
        destination[name] = data

    add(MM.parent / "LICENSE.txt", "metamod-source/LICENSE.txt")
    for item in load_components().values():
        root, kind, name = item.root, item.kind, item.name
        key = root.as_posix()
        components[name] = {"name": item.meta["name"], "version": item.meta["version"], "type": kind}
        notices = source_notices(root, kind)
        if notices:
            documents[f"{key}/source-headers.txt"] = notices
        for filename in ["README.md", *item.spec["licenses"]]:
            add(root / safe(filename), PurePosixPath(key) / filename)
        runtime.package(item, lambda source, target: add(source, GAME / target))

    for source, relative in cfg.inputs():
        add(source, GAME / "cfg" / relative)
    for relative in cfg.SERVER_TEMPLATES:
        path = PurePosixPath("templates/cfg") / relative
        add(Path(path), path)
    for notice in sorted(Path("cfgogl").glob("*/NOTICES.md")):
        add(notice, f"cfg/{notice.parent.name}.md")
    add(Path("cfg/LICENSE"), "cfg/LICENSE")
    add(Path("cfg/README.md"), "cfg/README.md")

    frameworks, sources = base.frameworks(settings(), OS_TAG)
    files.update(frameworks)
    base.check_destinations(files)
    check_configs(files)
    check_runtime(files)
    source = publication.project_source()
    publication.documents(files, documents, components, source, sources)
    manifest = {
        "source": source, "frameworks": sources,
        "platform": PLATFORM, "architecture": "x86", "components": components,
        "sha256": {path: sha(data) for path, data in files.items() if not path.endswith("/")},
    }
    files["manifest.json"] = (json.dumps(manifest, indent=2, sort_keys=True) + "\n").encode()
    return files


def permissions(name):
    if name.endswith("/"):
        return 0o40755
    if name.endswith(".so"):
        return 0o100755
    return 0o100644


def validate(path, files):
    with ZipFile(path) as archive:
        if sorted(archive.namelist()) != sorted(files):
            raise ValueError("ZIP inventory differs from the expected package.")
        for entry in archive.infolist():
            data = files[entry.filename]
            if entry.external_attr >> 16 != permissions(entry.filename):
                raise ValueError(f"Unexpected ZIP permissions: {entry.filename}")
            if entry.file_size != len(data) or archive.read(entry) != data:
                raise ValueError(f"Content mismatch: {entry.filename}")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("action", choices=["create", "validate"])
    args = parser.parse_args()
    files = inventory()
    if args.action == "create":
        OUTPUT.parent.mkdir(exist_ok=True)
        with tempfile.TemporaryDirectory(dir=OUTPUT.parent) as tmp:
            staged = Path(tmp) / OUTPUT.name
            with ZipFile(staged, "w") as archive:
                for name, data in sorted(files.items()):
                    entry = ZipInfo(name)
                    entry.create_system = 3
                    entry.external_attr = permissions(name) << 16
                    if name.endswith("/"):
                        entry.external_attr |= 0x10
                    archive.writestr(entry, data, compress_type=ZIP_DEFLATED, compresslevel=3)
            validate(staged, files)
            staged.replace(OUTPUT)
    else:
        validate(OUTPUT, files)
    if args.action == "validate" and os.environ.get("GITHUB_STEP_SUMMARY"):
        manifest = json.loads(files["manifest.json"])
        with open(os.environ["GITHUB_STEP_SUMMARY"], "a", encoding="utf-8") as summary:
            print(f"## {OUTPUT.name}\n", file=summary)
            print(publication.source_links(manifest["source"], manifest["frameworks"]), file=summary)
    print(f"Verified {OUTPUT} ({len(files)} entries)\nSHA-256 {sha(OUTPUT.read_bytes())}")


if __name__ == "__main__":
    try:
        main()
    except (OSError, ValueError, KeyError, BadZipFile, TarError, subprocess.CalledProcessError) as error:
        sys.exit(f"Package error: {error}")
