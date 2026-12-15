"""Stage the three x86 libraries, VDF and map resources in the L4D2 layout."""

import json
from pathlib import Path
import shutil
import sys

ctx = json.load(sys.stdin)
component = Path(ctx["component"])
sys.path.insert(0, str(component.parents[1]))
from scripts.build.checks import verify
from scripts.components import regular_files

stage = Path(ctx["stage"])
loader = Path(ctx["output"])
target = Path(ctx["target"])
if ctx["platform"] == "linux":
    target = target.with_name("stripper_mm_i486.so")


def copy(source, relative):
    if source.is_symlink() or not source.is_file():
        raise ValueError(f"Missing or linked Stripper input: {source}")
    path = stage / relative
    path.parent.mkdir(parents=True, exist_ok=True)
    shutil.copyfile(source, path)


verify(loader, "metamod", exports=["CreateInterface_MMS"])
copy(loader, target)
for name, symbol in (("stripper.core", "LoadStripper"), ("stripper.16.l4d2", "CreateInterface")):
    binary = loader.with_name(name + loader.suffix)
    verify(binary, "helper", exports=[symbol])
    copy(binary, target.with_name(binary.name))
copy(component / "stripper.vdf", "addons/metamod/stripper.vdf")

for folder, base, suffix in (("defaults", "addons/stripper", ".cfg"),
                             ("filters", "cfg/stripper", ".cfg"),
                             ("vscripts", "scripts/vscripts", ".nut")):
    root = component / folder
    for source in regular_files(root):
        if source.suffix != suffix:
            raise ValueError(f"Unexpected Stripper resource: {source}")
        copy(source, Path(base) / source.relative_to(root))

# The game resolves these by map name, so filter references cannot verify them.
for finale in ("c1m4_atrium_finale.nut", "c14m2_lighthouse_finale.nut"):
    if not (stage / "scripts/vscripts" / finale).is_file():
        raise ValueError(f"Missing finale VScript: scripts/vscripts/{finale}")
