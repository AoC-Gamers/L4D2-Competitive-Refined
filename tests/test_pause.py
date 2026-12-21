"""Run Pause and AutoPause in the pinned Linux SourcePawn VM after make deps."""
import platform
import re
import subprocess
import tarfile
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
FIXTURES = ROOT / "tests/pause"
SDK = next((ROOT / "deps").glob("sourcemod-*-linux"), None)


@unittest.skipUnless(platform.system() == "Linux" and platform.machine() == "x86_64"
                     and SDK and (SDK / "source.tar.gz").exists()
                     and (ROOT / "deps/native/sourcepawn/include/sp_vm_api.h").exists(),
                     "Run make deps on Linux x86_64 for SourcePawn VM tests")
class PauseTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        tmp = tempfile.TemporaryDirectory()
        cls.addClassCleanup(tmp.cleanup)
        cls.out = Path(tmp.name)
        cls.vm = cls.out / "sourcepawn.vm.so"
        with tarfile.open(SDK / "source.tar.gz") as archive:
            cls.vm.write_bytes(archive.extractfile("addons/sourcemod/bin/x64/sourcepawn.vm.so").read())
        subprocess.run(["c++", "-std=c++17", "-Ideps/native/sourcepawn/include",
                        FIXTURES / "runtime.cpp", "-ldl", "-o", cls.out / "run"], cwd=ROOT, check=True)

    def compile_fixture(self, name, *options):
        includes = [SDK / "include", "extensions/builtinvotes/include", "libraries/colors/include",
                    "libraries/l4d2util/include", "plugins/left4dhooks/scripting/include",
                    "plugins/readyup/scripting/include", "plugins/pause/scripting/include",
                    "plugins/autopause/scripting/include", "plugins/pause/scripting",
                    "plugins/autopause/scripting", "plugins/callvote_core/scripting/include"]
        if name == "votes":
            includes += ["plugins/annoyance_exploit_fixes/scripting", "plugins/blocktrolls/scripting"]
        smx = self.out / f"{name}.smx"
        subprocess.run([SDK / "spcomp64", "-E", *options, *(f"-i{i}" for i in includes),
                        f"-o{smx}", FIXTURES / f"{name}.sp"], cwd=ROOT, check=True)
        return smx

    def test_vote_flags(self):
        subprocess.run([self.out / "run", self.vm, self.compile_fixture("vote_flags")], check=True)

    def test_callvote_consumers(self):
        for option in ("TEST_PAUSE", "TEST_BLOCK", "TEST_ANNOYANCE"):
            with self.subTest(plugin=option):
                smx = self.compile_fixture("votes", option + "=1")
                subprocess.run([self.out / "run", self.vm, smx], check=True)

    def test_ownership(self):
        subprocess.run([self.out / "run", self.vm, self.compile_fixture("ownership")], check=True)

    def test_panel_server_name(self):
        subprocess.run([self.out / "run", self.vm, self.compile_fixture("server_name")], check=True)

    def test_recovery(self):
        subprocess.run([self.out / "run", self.vm, self.compile_fixture("recovery")], check=True)

    def test_public_api(self):
        self.compile_fixture("consumer")
        self.compile_fixture("consumer", "OPTIONAL_PROVIDER=1")

    def test_provider_registration_matches_includes(self):
        for name in ("pause", "autopause"):
            with self.subTest(library=name):
                scripting = ROOT / "plugins" / name / "scripting"
                api = (scripting / "include" / f"{name}.inc").read_text()
                source = "\n".join(path.read_text() for path in scripting.rglob("*.sp"))
                self.assertIn(f'RegPluginLibrary("{name}")', source)
                natives = re.findall(r"^native \w+ (\w+)\(", api, re.MULTILINE)
                forwards = re.findall(r"^forward \w+ (\w+)\(", api, re.MULTILINE)
                self.assertCountEqual(natives, re.findall(r'CreateNative\("(\w+)"', source))
                self.assertCountEqual(natives, re.findall(r'MarkNativeAsOptional\("(\w+)"', api))
                self.assertCountEqual(forwards, re.findall(r'CreateGlobalForward\("(\w+)"', source))

    def test_translated_pause_phrases(self):
        for plugin, keys in {
            "pause": ["PanelPlayers", "PanelConfig", "PanelResuming", "PanelServerPause",
                      "ServerResume", "ForceUnpause"],
            "autopause": ["PanelInfected", "PanelSurvivors", "PanelTrigger", "PanelWaitingPlayer",
                          "PanelWaitingTeam", "PanelPending"],
        }.items():
            root = ROOT / "plugins" / plugin / "translations"
            expected = {}
            for lang in ("en", "es", "pt", "chi"):
                path = root / ("" if lang == "en" else lang) / f"{plugin}.phrases.txt"
                phrases = path.read_text()
                for key in keys:
                    with self.subTest(plugin=plugin, key=key, language=lang):
                        values = re.findall(rf'"{key}"\s*\{{\s*"{lang}"\s*"([^"]+)"\s*\}}', phrases)
                        self.assertEqual(len(values), 1)
                        args = re.findall(r"%[dsN]", values[0])
                        self.assertEqual(args, expected.setdefault(key, args))

                        if key == "ServerResume":
                            self.assertNotIn("%", values[0])
                            self.assertNotIn("Console", values[0])
                        if key == "ForceUnpause":
                            self.assertEqual(args, ["%N"])
                        if key == "PanelTrigger":
                            self.assertEqual(args, ["%s", "%s"])
                            self.assertEqual(values[0].count(r"\n"), 1)
                        if key == "PanelWaitingPlayer" and lang == "es":
                            self.assertEqual(values[0], "Reconexión: %s")
