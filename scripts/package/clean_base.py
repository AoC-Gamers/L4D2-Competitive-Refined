"""Select L4D2 x86 runtime files without modifying the verified release archives."""

from pathlib import PurePosixPath

SM = "addons/sourcemod/"
MM = "addons/metamod/"

# Shared entries and the left4dead2 selections in SourceMod's master.games.txt files.
GAMEDATA = {
    "core.games": ("common.games.txt", "blocklist.plugins.txt", "engine.l4d2.txt"),
    "sdkhooks.games": ("common.games.txt", "game.l4d2.txt"),
    "sdktools.games": ("common.games.txt", "engine.l4d2.txt", "game.left4dead2.txt"),
}
GAME_FILES = {SM + "gamedata/funcommands.games.txt"} | {
    f"{SM}gamedata/{folder}/{name}" for folder, names in GAMEDATA.items()
    for name in ("master.games.txt", *names)
}


def binaries(platform):
    """Only the x86 loaders, L4D2 builds and shared stock extensions."""
    suffix = {"linux": ".so", "win": ".dll"}[platform]
    loaders = ["server", "metamod.2.l4d2"]
    if platform == "linux":
        loaders.append("server_i486")
    bridge = "sourcemod_mm_i486" if platform == "linux" else "sourcemod_mm"
    core = [bridge, "sourcemod.2.l4d2", "sourcemod.logic", "sourcepawn.jit.x86"]
    extensions = [
        "bintools", "clientprefs", "dbi.mysql", "dbi.pgsql", "dbi.sqlite", "dhooks",
        "geoip", "regex", "topmenus", "updater", "webternet",
    ]
    names = [MM + "bin/" + name for name in loaders]
    names += [SM + "bin/" + name for name in core]
    names += [SM + "extensions/" + name + ".ext" for name in extensions]
    names += [SM + "extensions/" + name + ".ext.2.l4d2" for name in ("sdkhooks", "sdktools")]
    return {name + suffix for name in names}


def is_x86(data, platform):
    # ELF32 little-endian EM_386 or PE32 IMAGE_FILE_MACHINE_I386.
    if platform == "linux":
        return data.startswith(b"\x7fELF\x01\x01") and data[18:20] == b"\x03\x00"
    offset = int.from_bytes(data[60:64], "little")
    return (data.startswith(b"MZ") and offset >= 64
            and data[offset:offset + 6] == b"PE\0\0\x4c\x01"
            and data[offset + 24:offset + 26] == b"\x0b\x01")


def keep(path, data, platform, native):
    if path in native:
        if not is_x86(data, platform):
            raise ValueError(f"Expected an x86 {platform} binary: {path}")
        return True
    if path.startswith((MM + "bin/", SM + "bin/", SM + "extensions/", SM + "scripting/")):
        return False
    if path.startswith(SM + "gamedata/"):
        return path in GAME_FILES
    if path.endswith((".dll", ".so", ".exe", "/.gitkeep", "/nextmap.phrases.txt")):
        return False
    if path in ("addons/metamod_x64.vdf", SM + "plugins/nextmap.smx"):
        return False
    return not {"x64", "linux64", "win64"}.intersection(PurePosixPath(path).parts)
