"""Exercise component overrides in disposable directories without compilers or SDKs."""

import json
import os
from pathlib import Path
import tempfile
import unittest
from unittest.mock import patch

from scripts.components import Component, MAP, components
from scripts.deps import sourcemod
from scripts.package import runtime
from scripts.package.artifact import check_runtime

CONTEXT = """import json, sys, shutil
from pathlib import Path
ctx = json.load(sys.stdin)
assert Path(ctx["component"]) == Path.cwd()
assert ctx["platform"] in ("win", "linux") and ctx["architecture"] == "x86"
assert ctx["metadata"]["name"] == "Demo"
for key in ("component", "deps", "build", "output", "stage"):
    assert Path(ctx[key]).is_absolute()
out = Path(ctx["output"])
stage = Path(ctx["stage"])
"""
BUILD = CONTEXT + """
assert ctx["operation"] == "build"
shutil.copyfile("fixture.smx", out)
(out.parent / "extra.txt").write_text("custom resource")
"""
PACKAGE = CONTEXT + """
assert ctx["operation"] == "package"
dest = stage / ctx["target"]
dest.parent.mkdir(parents=True)
shutil.copyfile(out, dest)
(stage / "cfg").mkdir()
(stage / "cfg/demo.cfg").write_text("// custom")
"""


class OverrideTests(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.addCleanup(os.chdir, Path.cwd())
        os.chdir(tmp.name)
        self.root = Path("plugins/demo")
        (self.root / "scripts").mkdir(parents=True)
        (self.root / "scripting").mkdir()
        (self.root / "scripting/demo.sp").touch()
        self.meta = {"name": "Demo", "version": "1", "tags": ["test"], "install": "optional"}
        self.spec = {"licenses": ["LICENSE"]}
        self.item = Component(self.root, self.spec, self.meta)
        # Minimal header fixture for the packager's magic and file size checks.
        self.smx = b"FFPS" + bytes(3) + (24).to_bytes(4, "little") + bytes(13)
        (self.root / "fixture.smx").write_bytes(self.smx)
        self.item.script("build").write_text(BUILD)
        self.item.script("package").write_text(PACKAGE)

    def collect(self):
        files = {}
        runtime.package(self.item, lambda src, dest: files.update({str(dest): src.read_bytes() if src else b""}))
        check_runtime(files)
        return files

    def standard_binary(self):
        self.item.output.parent.mkdir(parents=True, exist_ok=True)
        self.item.output.write_bytes(self.smx)

    def test_undeclared_scripts_are_inert(self):
        self.standard_binary()
        self.item.validate()
        with patch.object(self.item, "run", side_effect=AssertionError):
            self.assertEqual(self.collect(), {"addons/sourcemod/plugins/optional/demo.smx": self.smx})

    def test_sourcepawn_context_resolves_relative_compiler_and_headers(self):
        self.meta.update(overrides=["build"], optional_dependencies=["api", "missing"])
        provider = Component(Path("libraries/api"), {}, {})
        (provider.root / "include").mkdir(parents=True)
        compiler = Path("tools/spcomp")
        compiler.parent.mkdir()
        compiler.touch(mode=0o755)
        self.item.script("build").write_text(BUILD + """
assert Path(ctx["compiler"]) == Path.cwd().parents[1] / "tools/spcomp"
assert Path(ctx["includes"][0]) == Path.cwd() / "scripting"
assert Path(ctx["includes"][1]) == Path.cwd().parents[1] / "libraries/api/include"
""")
        with patch.object(sourcemod, "settings", return_value={"SPCOMP": str(compiler)}), \
             patch.object(sourcemod, "release") as release, \
             patch.object(sourcemod, "components", return_value={"demo": self.item, "api": provider}):
            release.return_value.archive = Path("tools/source.tar.gz")
            sourcemod.main("linux", "build")
        self.assertEqual(self.item.output.read_bytes(), self.smx)

    def test_build_only(self):
        self.meta["overrides"] = ["build"]
        (self.root / "scripting/demo.sp").unlink()
        self.item.validate()
        self.item.custom_build()
        self.assertEqual(self.collect(), {str(self.item.target): self.smx})

    def test_package_only_replaces_resources(self):
        self.standard_binary()
        self.meta["overrides"] = ["package"]
        self.spec["gamedata"] = ["not-shipped.txt"]
        self.item.validate()
        self.assertEqual(self.collect(), {"cfg/demo.cfg": b"// custom", str(self.item.target): self.smx})

    def test_both_operations_and_revalidation(self):
        self.meta["overrides"] = ["build", "package"]
        self.item.script("package").write_text(PACKAGE + '\nshutil.move(out.parent / "extra.txt", stage / "cfg")')
        self.item.custom_build()
        files = self.collect()
        self.assertEqual(files["cfg/extra.txt"], b"custom resource")
        self.assertEqual(files, self.collect())

    def test_failed_build_cannot_reuse_stale_output(self):
        self.meta["overrides"] = ["build"]
        self.item.custom_build()
        for code in ("pass", "sys.exit(3)", 'out.write_bytes(b"bad")'):
            self.item.script("build").write_text(CONTEXT + code)
            with self.subTest(code=code), self.assertRaises(ValueError):
                self.item.custom_build()
            self.assertEqual(self.item.output.read_bytes(), self.smx)

    def test_invalid_staging(self):
        self.meta["overrides"] = ["package"]
        self.standard_binary()
        for code in ("pass", "sys.exit(2)", 'dest.write_bytes(b"changed")',
                     '(stage / "cfg/test.sp").touch()', '(stage / "cfg/server.cfg").touch()',
                     '(stage / "cfg/demo.autoload").touch()', '(stage / "cfg/extra.smx").touch()'):
            prefix = CONTEXT if code in ("pass", "sys.exit(2)") else PACKAGE
            self.item.script("package").write_text(prefix + code)
            with self.subTest(code=code), self.assertRaises(ValueError):
                self.collect()

    def test_metadata_and_dependency_validation(self):
        for value in ("build", ["unknown"], ["build", "build"], [None], False):
            self.meta["overrides"] = value
            with self.subTest(value=value), self.assertRaises(ValueError):
                self.item.validate()
        self.meta["overrides"] = ["build"]
        self.item.script("build").unlink()
        with self.assertRaisesRegex(ValueError, "missing or linked"):
            self.item.validate()
        self.meta.pop("overrides")
        self.meta["dependencies"] = ["missing"]
        MAP.parent.mkdir(parents=True)
        MAP.write_text(json.dumps({"plugins/demo": self.spec}))
        (self.root / "metadata.json").write_text(json.dumps(self.meta))
        with self.assertRaisesRegex(ValueError, "Missing dependencies"):
            components()
        self.meta["optional_dependencies"] = self.meta.pop("dependencies")
        (self.root / "metadata.json").write_text(json.dumps(self.meta))
        self.assertIn("demo", components())

    def test_platform_selection(self):
        MAP.parent.mkdir(parents=True)
        MAP.write_text(json.dumps({"plugins/demo": self.spec}))
        self.meta["platforms"] = ["linux"]
        (self.root / "metadata.json").write_text(json.dumps(self.meta))
        with patch("scripts.components.PLATFORM", "linux"):
            self.assertIn("demo", components())
        with patch("scripts.components.PLATFORM", "win"):
            self.assertNotIn("demo", components())
        for value in ([], ["linux", "linux"], ["mac"], "linux"):
            self.meta["platforms"] = value
            with self.subTest(value=value), self.assertRaises(ValueError):
                self.item.validate()

    def test_native_package_requires_matching_descriptor(self):
        self.meta.pop("install")
        self.meta["overrides"] = ["package"]
        self.item.root = Path("metamod/demo")
        self.item.script("package").parent.mkdir(parents=True)
        self.spec["binary"] = "addons/demo/bin/demo_mm"
        self.standard_binary()
        with patch("scripts.package.runtime.verify"):
            self.item.script("package").write_text(PACKAGE)
            with self.assertRaisesRegex(ValueError, "missing VDF"):
                self.collect()
            for value in ("addons/other", "addons/demo/bin/demo_mm"):
                descriptor = f'"Metamod Plugin" {{ "file" "{value}" }}'
                self.item.script("package").write_text(PACKAGE +
                    '(stage / "addons/metamod").mkdir()\n' +
                    f'(stage / "addons/metamod/demo.vdf").write_text({descriptor!r})')
                if value == self.spec["binary"]:
                    self.assertIn("addons/metamod/demo.vdf", self.collect())
                else:
                    with self.assertRaisesRegex(ValueError, "does not match"):
                        self.collect()

    def test_autoload(self):
        self.meta["autoload"] = True
        with self.assertRaisesRegex(ValueError, "autoload"):
            self.item.validate()
        self.meta.pop("install")
        self.item.root = Path("extensions/demo")
        self.spec["binary"] = "addons/sourcemod/extensions/demo.ext.2.l4d2"
        self.item.validate()
        self.standard_binary()
        marker = "addons/sourcemod/extensions/demo.autoload"
        with patch("scripts.package.runtime.verify"):
            self.assertEqual(self.collect()[marker], b"")
            self.meta["autoload"] = False
            self.assertNotIn(marker, self.collect())
        self.meta["autoload"] = "true"
        with self.assertRaisesRegex(ValueError, "boolean"):
            self.item.validate()
