"""Read verified framework releases without extracting them to the workspace."""

import stat
import tarfile
from pathlib import PurePosixPath
from zipfile import ZipFile

from scripts.deps.releases import release
from scripts.package import clean_base


def entries(archive):
    if archive.suffix == ".zip":
        with ZipFile(archive) as bundle:
            for item in bundle.infolist():
                if stat.S_ISLNK(item.external_attr >> 16):
                    raise ValueError(f"Unexpected link: {item.filename}")
                if not item.is_dir():
                    yield item.filename, bundle.read(item)
    else:
        with tarfile.open(archive, "r:gz") as bundle:
            for item in bundle:
                if item.isdir():
                    continue
                if not item.isfile():
                    raise ValueError(f"Unexpected archive entry: {item.name}")
                yield item.name, bundle.extractfile(item).read()


def frameworks(config, platform):
    native = clean_base.binaries(platform)
    files = {}
    sources = {}
    for key in ("SM", "MMS"):
        package = release(config, platform, key)
        if not package.verified(package.archive):
            raise ValueError(f"Missing archive or SHA-256 mismatch: {package.archive}. Run make deps.")
        repo = package.url.split("/releases/download/")[0]
        sources[package.name] = {
            "repository": repo, "archive": f"{repo}/archive/refs/tags/{package.version}.zip",
            "version": package.version, "url": package.url, "sha256": package.digest,
        }
        skipped = 0
        for path, data in entries(package.archive):
            if (not path.startswith(("addons/", "cfg/")) or "\\" in path or ":" in path
                    or any(p in ("", ".", "..") for p in path.split("/"))):
                raise ValueError(f"Invalid framework path: {path}")
            if not clean_base.keep(path, data, platform, native):
                skipped += 1
                continue
            if "base/" + path in files:
                raise ValueError(f"Duplicate framework file: {path}")
            files["base/" + path] = data

        print(f"{package.name}: excluded {skipped} files from the L4D2 x86 runtime.")

    required = native | clean_base.GAME_FILES | {
        "addons/metamod.vdf", "addons/metamod/sourcemod.vdf",
        "addons/sourcemod/LICENSE.txt", "addons/sourcemod/GPLv2.txt",
        "addons/sourcemod/GPLv3.txt", "cfg/sourcemod/sourcemod.cfg",
    }
    for path in sorted(required):
        if not files.get("base/" + path):
            raise ValueError(f"Missing L4D2 framework file: {path}")
    # Preserve the two empty SourceMod runtime directories on fresh installs.
    for directory in ("data", "logs"):
        files[f"base/addons/sourcemod/{directory}/"] = b""
    return files, sources


def check_destinations(files):
    """Both install trees merge into the same game directory."""
    targets = {}
    directories = set()
    for name in files:
        root, _, path = name.partition("/")
        if root not in ("base", "competitive"):
            continue
        target = PurePosixPath(path.casefold())
        directories.update(target.parents)
        if name.endswith("/"):
            directories.add(target)
        elif target in targets:
            raise ValueError(f"Install collision: {name} and {targets[target]}")
        else:
            targets[target] = name
    for target in directories.intersection(targets):
        raise ValueError(f"Install file shadows directory: {targets[target]}")
