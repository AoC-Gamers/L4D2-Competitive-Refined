"""Check the platform contract and the original extension probes."""
import os
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

from scripts.components import components
from scripts.deps.config import settings
from scripts.deps.releases import release
from scripts.package.runtime import standard, collect

NAME = "l4d2_hibernation"
FIXTURES = Path("tests/hibernation")
ROOT = Path("extensions") / NAME


class Packaging(unittest.TestCase):
    def test_linux_only(self):
        with patch("scripts.components.PLATFORM", "win"), patch("scripts.components.SUFFIX", ".dll"):
            self.assertNotIn(NAME, components())

    @unittest.skipUnless(sys.platform == "linux", "Linux extension")
    def test_server_files(self):
        item = components()[NAME]
        entries = {}
        collect(item, standard(item), lambda source, target: entries.setdefault(str(target), source))
        prefix = "addons/sourcemod/"
        self.assertEqual(entries, {
            prefix + "extensions/l4d2_hibernation.ext.2.l4d2.so": item.output,
            prefix + "extensions/l4d2_hibernation.autoload": None,
            prefix + "gamedata/l4d2_hibernation.games.txt": ROOT / "gamedata/l4d2_hibernation.games.txt",
        })
        self.assertIn(NAME, components()["confoglcompmod"].meta["optional_dependencies"])
        self.assertIn(item.meta["version"], (ROOT / "src/smsdk_config.h").read_text())


@unittest.skipUnless(sys.platform == "linux", "Linux extension")
class ExtensionTests(unittest.TestCase):
    def test_transition(self):
        self.run_native("transition")

    def test_compatibility(self):
        self.run_native("compatibility")

    def run_native(self, name):
        with tempfile.TemporaryDirectory() as tmp:
            binary = Path(tmp) / name
            subprocess.run([os.environ.get("CXX", "g++"), "-std=c++17", "-Wall", "-Wextra", "-Werror",
                            "-I", ROOT / "src", FIXTURES / (name + ".cpp"), "-o", binary], check=True)
            subprocess.run([binary], check=True)

    def test_api(self):
        config = settings()
        sdk = Path(config.get("SM_SCRIPTING") or release(config, "linux", "SM").archive.parent)
        compiler = config.get("SPCOMP") or sdk / "spcomp64"
        with tempfile.TemporaryDirectory() as tmp:
            for probe in ("api", "cycle"):
                with self.subTest(probe=probe):
                    subprocess.run([compiler, "-E", f"-i{sdk / 'include'}", f"-i{ROOT / 'include'}",
                                    FIXTURES / (probe + ".sp"), f"-o{tmp}/{probe}.smx"], check=True)
