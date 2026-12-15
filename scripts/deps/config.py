"""Read plain build settings without evaluating shell or Make expressions."""

import os
import re
from pathlib import Path


def read_values(path):
    values = {}
    for number, line in enumerate(path.read_text(encoding="utf-8-sig").splitlines(), 1):
        line = line.strip()
        if not line or line.startswith("#"):
            continue
        key, sep, value = line.partition("=")
        key = key.strip()
        if not sep or not re.fullmatch(r"[A-Z][A-Z0-9_]*", key) or key in values:
            raise SystemExit(f"{path}:{number}: expected a unique KEY=value entry")
        values[key] = value.strip()
    return values


def settings():
    defaults = read_values(Path(".env.example"))
    local = read_values(Path(".env")) if Path(".env").exists() else {}
    keys = set(defaults) | {"SM_SCRIPTING", "SPCOMP"}
    unknown = local.keys() - keys
    if unknown:
        raise SystemExit("Unknown .env settings: " + ", ".join(sorted(unknown)))
    values = {**defaults, **local, **{k: os.environ[k] for k in keys if k in os.environ}}
    for key, value in values.items():
        if key.endswith("_COMMIT") and not re.fullmatch(r"[a-fA-F0-9]{40}", value):
            raise SystemExit(f"{key} must be a full Git commit hash.")
        if key.endswith("_COMMIT"):
            values[key] = value.lower()
        if key in ("SM_VERSION", "MMS_VERSION") and not re.fullmatch(r"[0-9]+(?:[.][0-9]+){3}", value):
            raise SystemExit(f"{key} must have four numeric parts.")
        if key.startswith(("SM_SHA256_", "MMS_SHA256_")):
            if not re.fullmatch(r"[a-fA-F0-9]{64}", value):
                raise SystemExit(f"{key} must be a SHA-256 digest.")
    return values
