"""Compile the public API and execute ReqMatch in SourceMod's Linux VM."""
import json
import platform
import re
import subprocess
import tarfile
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
FIXTURES = ROOT / "tests/confogl"
PLUGIN = ROOT / "plugins/confoglcompmod"
SCRIPTING = PLUGIN / "scripting"
MODULE = SCRIPTING / "confoglcompmod/ReqMatch.sp"
SDK = next((ROOT / "deps").glob("sourcemod-*-linux"), None)


class Contract(unittest.TestCase):
    def test_single_mapinfo_provider(self):
        providers = ROOT / "plugins"
        library = providers / "l4d2lib"
        saferoom = providers / "l4d2_saferoom_detect"
        confogl = "\n".join(p.read_text() for p in SCRIPTING.rglob("*") if p.suffix in {".sp", ".inc"})
        self.assertNotIn("MODULE_MAPINFO", confogl)
        self.assertNotRegex(confogl, r"LGO_(?:GetMapValue|CopyMapSubsection|IsMapDataAvailable)")
        self.assertFalse((PLUGIN / "configs/confogl/mapinfo.txt").exists())
        data = (library / "configs/l4d2lib/mapinfo.txt").read_text()
        for chapter in ("c14m1_junkyard", "c14m2_lighthouse"):
            self.assertIn(f'"{chapter}"', data)
        for consumer in (PLUGIN, saferoom):
            self.assertIn("l4d2lib", json.loads((consumer / "metadata.json").read_text())["dependencies"])
        self.assertNotIn("confoglcompmod", json.loads((library / "metadata.json").read_text())["dependencies"])
        for command in ("confogl_midata_save", "confogl_save_location"):
            self.assertNotIn(command, confogl)
            self.assertIn(f'RegAdminCmd("{command}"', (library / "scripting/l4d2lib/mapinfo.sp").read_text())

    def test_retired_modules(self):
        source = (SCRIPTING / "confoglcompmod.sp").read_text()
        for name in ("PasswordSystem", "WeaponCustomization", "EntityRemover", "GhostWarp", "UnprohibitBosses", "ClientSettings"):
            self.assertNotIn("MODULE_" + name.upper(), source)
            self.assertFalse((MODULE.parent / (name + ".sp")).exists())
        self.assertFalse((PLUGIN / "configs/confogl/entityremove.txt").exists())

    def test_include_matches_provider(self):
        header = (SCRIPTING / "include/confogl.inc").read_text()
        source = "\n".join(path.read_text() for path in SCRIPTING.rglob("*.sp"))
        natives = re.findall(r"^native \w+ (LGO_\w+)\(", header, re.M)
        forwards = re.findall(r"^forward \w+ (LGO_\w+)\(", header, re.M)
        self.assertCountEqual(natives, re.findall(r'CreateNative\("(LGO_\w+)"', source))
        self.assertCountEqual(natives, re.findall(r'MarkNativeAsOptional\("(LGO_\w+)"', header))
        self.assertCountEqual(forwards, re.findall(r'CreateGlobalForward\("(LGO_\w+)"', source))
        self.assertFalse({"LGO_GetHealthScore", "LGO_GetScoremodBonus", "LGO_IsScoremodEnabled"}.intersection(natives))
        self.assertNotIn("confoglcompmod/ScoreMod.sp", source)
        version = json.loads((PLUGIN / "metadata.json").read_text())["version"]
        self.assertRegex(source, rf'#define PLUGIN_VERSION\s+"{re.escape(version)}"')


@unittest.skipUnless(platform.system() == "Linux" and platform.machine() == "x86_64"
                     and SDK and (SDK / "source.tar.gz").exists()
                     and (ROOT / "deps/native/sourcepawn/include/sp_vm_api.h").exists(),
                     "Run make deps on Linux x86_64 for SourcePawn VM tests")
class MatchTests(unittest.TestCase):
    def setUp(self):
        directory = tempfile.TemporaryDirectory()
        self.addCleanup(directory.cleanup)
        self.out = Path(directory.name)

    def compile(self, source, *options):
        target = self.out / (source.stem + ".smx")
        subprocess.run([SDK / "spcomp64", "-E", *options, f"-i{SDK / 'include'}",
                        f"-i{SCRIPTING / 'include'}", f"-o{target}", source], check=True)
        return target

    def test_mapinfo_probe(self):
        self.compile(ROOT / "tests/mapinfo/mapcheck.sp", f"-i{ROOT / 'plugins/l4d2lib/scripting/include'}")

    def test_server_settings_probe(self):
        self.compile(FIXTURES / "servercheck.sp")

    def test_readiness_probe(self):
        self.compile(FIXTURES / "readiness.sp")

    def test_consumer(self):
        self.compile(FIXTURES / "confoglcompmod_test.sp")
        self.compile(FIXTURES / "confoglcompmod_test.sp", "OPTIONAL_PROVIDER=1")

    def test_lifecycle(self):
        manager = ROOT / "plugins/plugin_manager/scripting/include"
        self.run_fixture([FIXTURES / "engine.sp", MODULE, FIXTURES / "lifecycle.sp"], options=[f"-i{manager}"])

    def test_client_settings(self):
        checks = ROOT / "plugins/l4d2_cvar_tracking/scripting/l4d2_cvar_tracking/checks.sp"
        self.run_fixture([FIXTURES / "client_engine.sp", checks, FIXTURES / "clientsettings.sp"])

    def test_water_slowdown(self):
        water = ROOT / "plugins/l4d2_water_slowdown/scripting/l4d2_water_slowdown.sp"
        self.run_fixture([water, FIXTURES / "water.sp"], "water.cpp")

    def test_map_precache(self):
        includes = ["plugins/readyup/scripting", "plugins/MeleeInTheSafeRoom/scripting",
                    "extensions/builtinvotes/include", "libraries/colors/include",
                    "plugins/left4dhooks/scripting/include", "plugins/caster_system/scripting/include"]
        for options in ([], ["TEST_MELEE=1"]):
            with self.subTest(options=options):
                self.run_fixture([FIXTURES / "precache.sp"], "precache.cpp",
                                 [*(f"-i{i}" for i in includes), *options])

    def run_fixture(self, sources, runtime="runtime.cpp", options=()):
        vm = self.out / "sourcepawn.vm.so"
        with tarfile.open(SDK / "source.tar.gz") as archive:
            vm.write_bytes(archive.extractfile("addons/sourcemod/bin/x64/sourcepawn.vm.so").read())
        runner = self.out / "run"
        subprocess.run(["c++", "-std=c++17", "-Ideps/native/sourcepawn/include",
                        FIXTURES / runtime, "-ldl", "-o", runner], cwd=ROOT, check=True)
        source = self.out / "match.sp"
        source.write_text("\n".join(path.read_text() for path in sources))
        subprocess.run([runner, vm, self.compile(source, *options)], check=True)
