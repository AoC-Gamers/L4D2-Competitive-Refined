"""Fetch the SDK revisions used for 32-bit L4D2 builds."""
from pathlib import Path
import subprocess
import tempfile
import argparse

from config import settings

SDK_KEYS = {
    "hl2sdk": "HL2SDK_COMMIT",
    "metamod-source": "METAMOD_SOURCE_COMMIT",
    "sourcemod": "SOURCEMOD_COMMIT",
    "amtl": "AMTL_COMMIT",
    "sourcepawn": "SOURCEPAWN_COMMIT",
}


def git(path, *args):
    return subprocess.check_output(["git", "-C", path, *args], text=True).strip()


def check(path, revision):
    if not (path / ".git").is_dir() or git(path, "rev-parse", "HEAD") != revision or git(path, "status", "--porcelain"):
        raise SystemExit(f"Unexpected SDK revision or local changes in {path}. Move it aside and run make deps.")


def fetch(name, revision, check_only):
    dest = Path("deps/native") / name
    print(f"Checking {name} at {revision}", flush=True)
    if not check_only and not dest.exists():
        dest.parent.mkdir(parents=True, exist_ok=True)
        with tempfile.TemporaryDirectory(dir=dest.parent) as tmp:
            stage = Path(tmp) / name
            stage.mkdir()
            git(stage, "init", "-q")
            git(stage, "fetch", "-q", "--depth=1", f"https://github.com/alliedmodders/{name}.git", revision)
            git(stage, "checkout", "-q", "--detach", revision)
            check(stage, revision)
            stage.rename(dest)
    check(dest, revision)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true", help="Verify local SDKs offline")
    parser.add_argument("sdks", nargs="+", choices=[*SDK_KEYS, "safetyhook"])
    args = parser.parse_args()
    config = settings()
    for name in args.sdks:
        if name == "safetyhook":
            # Match the gitlink of the verified SourceMod SDK without modifying its checkout.
            sm = Path("deps/native/sourcemod")
            check(sm, config["SOURCEMOD_COMMIT"])
            revision = git(sm, "rev-parse", "HEAD:public/safetyhook")
        else:
            revision = config[SDK_KEYS[name]]
        fetch(name, revision, args.check)
