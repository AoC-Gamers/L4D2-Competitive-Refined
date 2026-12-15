"""Resolve only the public build pins and runner labels for GitHub Actions."""
import json
import os
import re
from pathlib import Path

from scripts.deps.config import read_values, settings


def configure():
    if Path(".env").exists():
        raise SystemExit("CI must use repository variables or .env.example, not a local .env.")
    defaults = read_values(Path(".env.example"))
    if set(defaults) != {
        "MMS_VERSION", "MMS_SHA256_LINUX", "MMS_SHA256_WINDOWS",
        "SM_VERSION", "SM_SHA256_LINUX", "SM_SHA256_WINDOWS", "HL2SDK_COMMIT",
        "METAMOD_SOURCE_COMMIT", "SOURCEMOD_COMMIT", "AMTL_COMMIT", "SOURCEPAWN_COMMIT",
    }:
        raise SystemExit("Keep public pins in .env.example and the CI allowlist in sync.")
    # Actions supplies an empty string for unset repository variables.
    for key in defaults:
        if os.environ.get(key) == "":
            del os.environ[key]
    resolved = settings()
    pins = {key: resolved[key] for key in defaults}
    version = pins["SM_VERSION"]
    series = os.environ.get("SOURCEMOD_VERSION", "")
    if not re.fullmatch(r"[0-9]+\.[0-9]+", series):
        raise SystemExit("Set SOURCEMOD_VERSION to the SourceMod series, e.g. 1.12.")
    if not version.startswith(series + "."):
        raise SystemExit("SM_VERSION must be a full release matching SOURCEMOD_VERSION.")
    for prefix in ("SM", "MMS"):
        if pins[prefix + "_VERSION"] != defaults[prefix + "_VERSION"]:
            for system in ("LINUX", "WINDOWS"):
                key = f"{prefix}_SHA256_{system}"
                if pins[key] == defaults[key]:
                    raise SystemExit(f"Supply {key} for the selected release.")

    windows = os.environ.get("L4D2_EXT_WINDOWS_RUNNER", "").strip()
    if not re.fullmatch(r"[A-Za-z0-9_.-]+", windows):
        raise SystemExit("Set L4D2_EXT_WINDOWS_RUNNER to a single runner label.")
    matrix = []
    for tag, label in (("linux", "ubuntu-24.04"), ("win", windows)):
        matrix.append({
            "platform": tag,
            "runner": label,
            "archive": "source.zip" if tag == "win" else "source.tar.gz",
            "mms_sha256": pins["MMS_SHA256_WINDOWS" if tag == "win" else "MMS_SHA256_LINUX"],
            "sha256": pins["SM_SHA256_WINDOWS" if tag == "win" else "SM_SHA256_LINUX"],
        })
    serialized = json.dumps(pins, sort_keys=True)
    with open(os.environ["GITHUB_OUTPUT"], "a", encoding="utf-8") as out:
        print("matrix=" + json.dumps({"include": matrix}), file=out)
        print("pins=" + serialized, file=out)
    print(f"SourceMod {version}, Metamod:Source {pins['MMS_VERSION']}, Linux and Windows configurations validated.")


if __name__ == "__main__":
    configure()
