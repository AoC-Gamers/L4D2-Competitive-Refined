"""Prepare the CFGs of a stopped, disposable L4D2 dedicated server for Versus tests."""

import argparse
from pathlib import Path
import shutil

VERSUS = b"sm_cvar mp_gamemode versus\n"
BLOOM = b"mat_bloom_scalefactor_scalar .5"


def prepare(root):
    cfg = root / "left4dead2/cfg"
    if not cfg.is_dir() or not any((root / name).is_file() for name in ("srcds_linux", "srcds.exe")):
        raise ValueError("Expected a dedicated server root containing left4dead2/cfg")
    server = cfg / "server.cfg"
    mod = cfg / "modsettings.cfg"
    backup = cfg / "modsettings.cfg.bak"
    if any(p.is_symlink() for p in (cfg.parent, cfg, server, mod, backup)):
        raise ValueError("Use a private copy of the server CFGs")
    if server.exists() and server.read_bytes() != VERSUS:
        raise ValueError("Existing server.cfg: merge the Versus setting manually")

    if mod.exists():
        data = mod.read_bytes()
        lines = data.splitlines(keepends=True)
        # Keep other Valve settings, comments and line endings byte-for-byte.
        updated = b"".join(b"// " + line if line.strip() == BLOOM else line for line in lines)
        if updated != data:
            if mod.stat().st_nlink != 1:
                raise ValueError("Use a private copy of modsettings.cfg")
            if backup.exists():
                if backup.read_bytes() != data:
                    raise ValueError("Existing modsettings.cfg.bak differs from the current file")
            else:
                shutil.copy2(mod, backup)
            mod.write_bytes(updated)

    if not server.exists():
        with server.open("xb") as stream:
            stream.write(VERSUS)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("root", type=Path, help="Dedicated server directory containing srcds_linux or srcds.exe")
    try:
        prepare(parser.parse_args().root)
    except (OSError, ValueError) as exc:
        parser.error(str(exc))
    print("Start with +map c1m1_hotel, omit +mp_gamemode and verify with sm_cvar mp_gamemode.")
