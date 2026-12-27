"""Check framework input handling and merged server paths without external downloads."""

import hashlib
import json
import os
import re
import tempfile
import unittest
from pathlib import Path
from unittest.mock import Mock, patch
from zipfile import ZipFile

from scripts.ci.configure import configure
from scripts.components import RESOURCES, SUFFIX, components
from scripts.deps.config import read_values
from scripts.deps.releases import Release, release
from scripts.package import base, clean_base, publication, runtime
from scripts.package.artifact import GAME, check_runtime, permissions, source_notices


TRANSLATION_LANGUAGES = (
    "ar", "bg", "chi", "cze", "da", "de", "el", "es",
    "fi", "fr", "he", "hu", "it", "jp", "ko", "las",
    "lt", "lv", "nl", "no", "pl", "pt", "pt_p", "ro",
    "ru", "sk", "sv", "th", "tr", "ua", "vi", "zho",
)


class PackageTests(unittest.TestCase):
    def test_layout(self):
        self.assertEqual(str(GAME), "competitive")
        base.check_destinations(["base/addons/metamod.vdf", "competitive/addons/example.vdf"])
        for path in ("competitive/addons/MetaMod.vdf", "competitive/addons/metamod.vdf/extra",
                     "competitive/addons"):
            with self.subTest(path=path), self.assertRaisesRegex(ValueError, "Install"):
                base.check_destinations(["base/addons/metamod.vdf", path])

    def test_release_paths(self):
        for tag, system, suffix in (("linux", "linux", "tar.gz"), ("win", "windows", "zip")):
            pin = {"MMS_VERSION": "1.12.0.1231", "MMS_SHA256_" + system.upper(): "a" * 64}
            package = release(pin, tag, "MMS")
            self.assertEqual(package.archive, Path(f"deps/metamod-1.12.0.1231-{tag}/source.{suffix}"))
            self.assertTrue(package.url.endswith(f"/1.12.0.1231/mmsource-1.12.0-git1231-{system}.{suffix}"))

    def test_invalid_frameworks(self):
        with tempfile.TemporaryDirectory() as temp:
            def fixture(key, name):
                path = Path(temp) / f"{key}.zip"
                with ZipFile(path, "w") as archive:
                    archive.writestr(name, b"sample")
                digest = hashlib.sha256(path.read_bytes()).hexdigest()
                return Release(key, "1.0.0.1", path, digest, "unused")

            sm = fixture("SM", "addons/test")
            for name, expected in (("addons/../bad", "Invalid framework path"),
                                   ("addons/test", "Duplicate framework file"),
                                   ("addons/metamod.vdf", "Missing L4D2")):
                with self.subTest(name=name), patch.object(base, "release", side_effect=[sm, fixture("MMS", name)]):
                    with self.assertRaisesRegex(ValueError, expected):
                        base.frameworks({}, "win")
            sm.archive.write_bytes(b"broken")
            with patch.object(base, "release", return_value=sm):
                with self.assertRaisesRegex(ValueError, "SHA-256 mismatch"):
                    base.frameworks({}, "win")

    def test_base_exclusions(self):
        for platform in ("linux", "win"):
            native = clean_base.binaries(platform)
            for path in (
                "addons/metamod_x64.vdf", "addons/metamod/bin/linux64/server.so",
                "addons/metamod/bin/win64/server.dll", "addons/metamod/bin/metamod.2.l4d.so",
                "addons/sourcemod/bin/sourcemod_mm.x64.dll", "addons/sourcemod/bin/sourcemod.2.tf2.so",
                "addons/sourcemod/extensions/x64/dhooks.ext.so", "addons/sourcemod/extensions/sdkhooks.ext.2.css.dll",
                "addons/sourcemod/gamedata/core.games/engine.l4d.txt", "addons/sourcemod/gamedata/sm-tf2.games.txt",
                "addons/sourcemod/scripting/spcomp64", "addons/sourcemod/scripting/include/sourcemod.inc",
                "addons/sourcemod/plugins/nextmap.smx", "addons/sourcemod/translations/fr/nextmap.phrases.txt",
            ):
                with self.subTest(platform=platform, path=path):
                    self.assertFalse(clean_base.keep(path, b"", platform, native))

    def test_shared_and_l4d2_files(self):
        for path in (
            "addons/metamod.vdf", "addons/metamod/sourcemod.vdf", "cfg/sourcemod/sourcemod.cfg",
            "addons/sourcemod/LICENSE.txt", "addons/sourcemod/plugins/basecommands.smx",
            "addons/sourcemod/gamedata/core.games/blocklist.plugins.txt",
            "addons/sourcemod/gamedata/core.games/engine.l4d2.txt",
            "addons/sourcemod/gamedata/sdkhooks.games/game.l4d2.txt",
            "addons/sourcemod/gamedata/sdktools.games/game.left4dead2.txt",
            "addons/sourcemod/gamedata/sdktools.games/common.games.txt",
            "addons/sourcemod/gamedata/sdktools.games/master.games.txt",
        ):
            with self.subTest(path=path):
                self.assertTrue(clean_base.keep(path, b"", "linux", clean_base.binaries("linux")))

    def test_native_headers(self):
        elf = b"\x7fELF\x01\x01" + bytes(12) + b"\x03\x00"
        pe = b"MZ" + bytes(58) + b"\x40\0\0\0PE\0\0\x4c\x01" + bytes(18) + b"\x0b\x01"
        for platform, suffix, valid, invalid in (
            ("linux", ".so", elf, elf[:4] + b"\x02" + elf[5:]),
            ("win", ".dll", pe, pe[:68] + b"\x64\x86" + pe[70:]),
        ):
            native = clean_base.binaries(platform)
            path = "addons/metamod/bin/metamod.2.l4d2" + suffix
            self.assertTrue(clean_base.keep(path, valid, platform, native))
            for data in (invalid, b""):
                with self.assertRaisesRegex(ValueError, "Expected an x86"):
                    clean_base.keep(path, data, platform, native)

    def test_executables(self):
        self.assertEqual(permissions("base/addons/metamod/bin/server.so"), 0o100755)
        self.assertEqual(permissions("competitive/cfg/generalfixes.cfg"), 0o100644)

class PublicationTests(unittest.TestCase):
    def test_runtime_only(self):
        check_runtime(["competitive/cfg/generalfixes.cfg", "competitive/addons/sourcemod/plugins/plugin.smx"])
        for name in ("scripting/README", "example.inc", "example.SP", "src/example.cpp", "api.h"):
            with self.subTest(name=name), self.assertRaisesRegex(ValueError, "Source file"):
                check_runtime(["competitive/addons/sourcemod/" + name])

    def test_credits_require_source_and_terms(self):
        with self.assertRaisesRegex(ValueError, "credits"):
            publication.attribution("plugins/test", b"## Credits and source code\nAuthor")
        readme = Path("plugins/left4dhooks/README.md").read_bytes()
        credits = publication.attribution("plugins/left4dhooks", readme)
        self.assertIn("SilverShot", credits)
        self.assertIn("https://github.com/", credits)
        self.assertNotIn("](LICENSE)", credits)

    def test_stripper_resources(self):
        item = components()["stripper"]
        self.assertEqual(set(item.meta["overrides"]), {"build", "package"})
        self.assertIn("pcre2", item.meta["dependencies"])
        self.assertTrue((item.root / "defaults/maps/l4d_dbd2dc_clean_up.cfg").is_file())
        filters = item.root / "filters"
        sets = {"acemodrv", "apex", "deadman", "eq", "neomod", "nextmod", "pmelite", "zonemod"}
        self.assertTrue(sets.issubset(p.name for p in filters.iterdir()))
        for folder in filters.iterdir():
            self.assertTrue((folder / "global_filters.cfg").is_file())
            if (folder / "maps").exists():
                self.assertTrue(any((folder / "maps").glob("*.cfg")))
        self.assertTrue((filters / "eq/maps/c7m3_port.cfg").is_file())
        for path in filters.rglob("*.cfg"):
            for ref in re.findall(rb"nav_fixes/[a-zA-Z0-9_-]+", path.read_bytes()):
                script = item.root / "vscripts" / (ref.decode("ascii") + ".nut")
                self.assertTrue(script.is_file(), f"{path} requires {script}")

    def test_l4d2_extension_resources(self):
        registry = components()
        for name, gamedata in [
            ("actions", "actions.games.txt"),
            ("impactfix", "impactfix.txt"),
            ("l4d2_resolve_collision_fix", "l4d2_resolve_collision.txt"),
        ]:
            with self.subTest(component=name):
                item = registry[name]
                self.assertEqual(item.target.name, name + ".ext.2.l4d2" + SUFFIX)
                self.assertTrue(item.meta["autoload"])
                self.assertIn("sm_detours", item.meta["dependencies"])
                self.assertIn(gamedata, item.spec["gamedata"])
                self.assertTrue((item.root / "gamedata" / gamedata).is_file())
        for name, suffix in [("builtinvotes", ".ext.2.l4d2"), ("sourcescramble", ".ext")]:
            self.assertEqual(registry[name].target.name, name + suffix + SUFFIX)
            self.assertFalse(registry[name].meta.get("autoload"))

    def test_linux_only_hibernation_package(self):
        name = "l4d2_hibernation"
        with patch("scripts.components.PLATFORM", "win"), patch("scripts.components.SUFFIX", ".dll"):
            self.assertNotIn(name, components())
        with patch("scripts.components.PLATFORM", "linux"), patch("scripts.components.SUFFIX", ".so"):
            registry = components()
            item = registry[name]
            entries = {}
            runtime.collect(item, runtime.standard(item), lambda source, target: entries.setdefault(str(target), source))
            prefix = "addons/sourcemod/"
            self.assertEqual(entries, {
                prefix + "extensions/l4d2_hibernation.ext.2.l4d2.so": item.output,
                prefix + "extensions/l4d2_hibernation.autoload": None,
                prefix + "gamedata/l4d2_hibernation.games.txt": item.root / "gamedata/l4d2_hibernation.games.txt",
            })
            self.assertIn(name, registry["confoglcompmod"].meta["optional_dependencies"])
            self.assertIn(item.meta["version"], (item.root / "src/smsdk_config.h").read_text())

    def test_extension_public_headers(self):
        for name, headers in [
            ("actions", ["actions", "actions_constructor", "actions_processors"]),
            ("builtinvotes", ["builtinvotes", "builtinvotes_stocks"]),
            ("sourcescramble", ["sourcescramble"]),
        ]:
            for header in headers:
                path = Path("extensions") / name / "include" / (header + ".inc")
                with self.subTest(header=header):
                    self.assertTrue(path.is_file(), str(path))

    def test_native_library_notices(self):
        text = source_notices(Path("libraries/sm_detours"), "libraries")
        self.assertIn(b"Vivek Thampi", text)
        self.assertIn(b"AlliedModders", text)
        self.assertIn(b"Redistribution and use", text)

    def test_sourcepawn_library_headers(self):
        registry = components()
        for name in ("colors", "console_table", "l4d2util", "l4d2_health_temp_bonus"):
            item = registry[name]
            self.assertEqual(item.kind, "libraries")
            header = item.root / "include" / (name + ".inc")
            self.assertTrue(header.is_file(), str(header))
            add = Mock()
            runtime.package(item, add)
            add.assert_not_called()

        root = registry["l4d2util"].root / "include"
        modules = re.findall(r"^#include <(l4d2util_\w+)>", (root / "l4d2util.inc").read_text(), re.M)
        self.assertEqual(set(modules), {"l4d2util_" + part for part in (
            "constants", "infected", "rounds", "stocks", "survivors", "tanks", "weapons")})
        for module in modules:
            self.assertTrue((root / (module + ".inc")).is_file(), module)

    def test_plugin_catalog_and_resources(self):
        plugins = {item.root for item in components().values() if item.kind == "plugins"}
        archived = {Path("plugins") / name for name in (
            "l4d2_skill_detect", "l4d2_stats", "l4d_tank_damage_announce",
            "l4d_witch_damage_announce", "l4d2_playstats", "survivor_mvp",
            "1v1_skeetstats", "l4d2_nosey_parker", "current",
            "l4d2_scoremod", "l4d2_hybrid_scoremod_zone",
        )}
        self.assertTrue(plugins.isdisjoint(archived))
        self.assertEqual(plugins | archived, {p.parent for p in Path("plugins").glob("*/metadata.json")})
        catalog = Path("docs/plugins.md").read_text(encoding="utf-8")
        active, _, historical = catalog.partition("## Historical plugins")
        for root in archived:
            with self.subTest(archived=root.name):
                link = f"(../{root.as_posix()}/README.md)"
                self.assertIn(link, historical)
                self.assertNotIn(link, active)
                self.assertTrue((root / "CHANGELOG.md").is_file())
        for item in components().values():
            if item.root not in plugins or item.overrides("package"):
                continue
            with self.subTest(plugin=item.name):
                path = item.target.relative_to("addons/sourcemod/plugins")
                self.assertIn(f"[`{path}`](../{item.root.as_posix()}/README.md)", active)
                for folder in RESOURCES:
                    root = item.root / folder
                    actual = {p.relative_to(root).as_posix() for p in root.rglob("*") if p.is_file()}
                    self.assertEqual(set(item.spec.get(folder, [])), actual, str(root))

    def test_translation_languages(self):
        for item in components().values():
            files = item.spec.get("translations", [])
            bases = [name for name in files if "/" not in name]
            expected = bases + [f"{lang}/{name}" for lang in TRANSLATION_LANGUAGES for name in bases]
            with self.subTest(component=item.root):
                self.assertCountEqual(files, expected)
            for name in files:
                path = item.root / "translations" / name
                with self.subTest(path=path):
                    self.assertIn(path.name, files)
                    language = "en" if name == path.name else path.parent.name
                    if language == "en":
                        self.assertEqual(name, path.name)
                    else:
                        self.assertEqual(name, f"{language}/{path.name}")
                    source = path.read_text(encoding="utf-8-sig")
                    codes = re.findall(r'^[ \t]*"([^"#\n]+)"[ \t]+"', source, re.M)
                    self.assertEqual(set(codes), {language})

    def test_player_message_formats(self):
        # BuiltinVotes displays its second argument verbatim, including untranslated keys.
        literal_vote = re.compile(r'\bDisplayBuiltinVotePass2?\s*\([^,()]+,\s*"[^"]+"')
        # Check format strings that already use translations but still embed prose or argument names.
        translated = re.compile(r'"((?:\\.|[^"\\\n])*?%[tT](?:\\.|[^"\\\n])*)"')
        prose = re.compile(r"\b[A-Za-z]{2,}\s+[A-Za-z]{2,}\b|<[a-zA-Z][a-zA-Z0-9_]*>")
        for item in components().values():
            if item.kind != "plugins":
                continue
            for path in (item.root / "scripting").rglob("*"):
                if path.suffix not in (".sp", ".inc"):
                    continue
                source = path.read_text(encoding="utf-8-sig")
                source = re.sub(r'"(?:\\.|[^"\\])*"|//[^\n]*|/\*.*?\*/',
                                lambda m: m[0] if m[0].startswith('"') else " ", source, flags=re.S)
                with self.subTest(path=path):
                    self.assertNotRegex(source, literal_vote)
                    for fmt in translated.findall(source):
                        self.assertNotRegex(fmt, prose)

    def test_translation_arguments(self):
        colors = Path("libraries/colors/include/colors.inc").read_text(encoding="utf-8-sig")
        color_tags = set(re.findall(r'"(\{[a-z]+\})"', colors))

        def signatures(path, language):
            source = path.read_text(encoding="utf-8-sig")
            tokens = iter(t for t in re.findall(r'//[^\n]*|"(?:\\.|[^"\\])*"|[{}]', source)
                          if not t.startswith("//"))
            self.assertEqual(next(tokens), '"Phrases"')
            self.assertEqual(next(tokens), "{")
            result = {}
            for key in tokens:
                if key == "}":
                    self.assertIsNone(next(tokens, None))
                    self.assertTrue(result)
                    return result
                self.assertNotIn(key, result)
                self.assertEqual(next(tokens), "{")
                fields = {}
                for field in tokens:
                    if field == "}":
                        break
                    self.assertNotIn(field, fields)
                    fields[field] = next(tokens)
                text = fields[f'"{language}"']
                self.assertTrue(text[1:-1].strip(), key)
                tags = set(re.findall(r"\{[^\d{}][^{}]*\}", text))
                self.assertFalse(tags - color_tags, f"{key}: unknown color tags {tags - color_tags}")
                fmt = fields.get('"#format"', "")
                declared = re.findall(r"\{(\d+):", fmt)
                used = re.findall(r"\{(\d+)(?::[^}]+)?\}", text)
                self.assertCountEqual(declared, used, key)
                indexed = sorted(re.findall(r"\{\d+(?::[^}]+)?\}", text))
                raw = re.findall(r"%(?:%|[.0-9]*[a-zA-Z])", text)
                if path.name == "pause.phrases.txt" and key == '"PanelDate"':
                    # FormatTime accepts locale-specific ordering and 12/24-hour clocks.
                    self.assertIn(sorted(raw), [sorted("%Y %m %d %H %M".split()),
                                                sorted("%Y %m %d %I %M %p".split())])
                    raw = []
                commands = sorted(re.findall(r"(?:sm_|!)[a-zA-Z0-9_]+", text))
                result[key] = fmt, indexed, raw, commands
            self.fail(f"Missing closing brace in {path}")

        for item in components().values():
            for name in item.spec.get("translations", []):
                if "/" in name:
                    continue
                path = item.root / "translations" / name
                with self.subTest(path=path):
                    english = signatures(path, "en")
                    for language in TRANSLATION_LANGUAGES:
                        translated = path.parent / language / name
                        with self.subTest(language=language):
                            localized = signatures(translated, language)
                            self.assertEqual(english.keys(), localized.keys())
                            for key in english:
                                self.assertEqual(english[key], localized[key], key)

    def test_plugin_api_owners(self):
        headers = {}
        for header in Path("plugins").glob("*/scripting/include/*.inc"):
            self.assertNotIn(header.name.casefold(), headers)
            headers[header.name.casefold()] = header
            source = header.read_text(encoding="utf-8-sig")
            for target in re.findall(r'^\s*file\s*=\s*"([^"]+\.smx)"', source, re.M):
                owner = header.parents[2]
                expected = owner.name + ".smx"
                if "/" in target:
                    install = json.loads((owner / "metadata.json").read_text())["install"]
                    expected = f"{install}/{expected}"
                self.assertEqual(target, expected, str(header))
        for name in ("godframecontrol", "l4d2_boss_percents", "readyup", "l4d2lib"):
            self.assertIn(name + ".inc", headers)

    def test_shared_plugin_gamedata(self):
        registry = components()
        for filename, owner, consumer in (
            ("lux_library.txt", "left4dhooks", "l4d2_rock_trace_unblock"),
            ("l4d2_zombiemanager.txt", "l4d2_horde", "l4d2_tank_horde_monitor"),
            ("l4d2_si_ability.txt", "playermanagement", "l4d2_uniform_spit"),
            ("boomer_horde_equalizer.txt", "boomer_horde_equalizer", "boomer_horde_equalizer_refactored"),
        ):
            providers = [i.name for i in registry.values() if filename in i.spec.get("gamedata", [])]
            self.assertEqual(providers, [owner], filename)
            self.assertIn(owner, registry[consumer].meta["dependencies"])

    def test_sourcepawn_notices(self):
        text = source_notices(Path("plugins/confoglcompmod"), "plugins")
        self.assertIn(b"COPYRIGHT PSYCHONIC", text)
        self.assertIn(b"USED WITH PERMISSION", text)
        self.assertIn(b"special exception", text)

    def test_ci_builds_linux_once_on_ubuntu_2404(self):
        with tempfile.TemporaryDirectory() as folder:
            output = Path(folder) / "matrix.txt"
            version = read_values(Path(".env.example"))["SM_VERSION"]
            env = {"GITHUB_OUTPUT": str(output), "SOURCEMOD_VERSION": version.rsplit(".", 2)[0],
                   "L4D2_EXT_WINDOWS_RUNNER": "windows-2022", "L4D2_EXT_LINUX_RUNNER": "ubuntu-latest"}
            with patch.dict(os.environ, env, clear=True), patch.object(Path, "exists", return_value=False):
                configure()
            values = dict(line.split("=", 1) for line in output.read_text().splitlines())
            jobs = json.loads(values["matrix"])["include"]
            self.assertCountEqual([(job["platform"], job["runner"]) for job in jobs],
                                  [("linux", "ubuntu-24.04"), ("win", "windows-2022")])

    def test_ci_source(self):
        sha = "a" * 40
        env = {"GITHUB_ACTIONS": "true", "GITHUB_REPOSITORY": "example/refined", "GITHUB_SHA": sha}
        with patch.dict(os.environ, env), patch.object(Path, "exists", return_value=True), \
                patch("scripts.package.publication.subprocess.run") as git:
            head = Mock(returncode=0, stdout=sha)
            git.side_effect = [head, Mock(returncode=0, stdout=""), head, Mock(returncode=0, stdout=" M file")]
            source = publication.project_source()
            self.assertEqual(source["archive"], f"https://github.com/example/refined/archive/{sha}.zip")
            with self.assertRaisesRegex(ValueError, "clean checkout"):
                publication.project_source()

    def test_local_without_git(self):
        with patch.dict(os.environ, {"GITHUB_ACTIONS": "false"}), patch.object(Path, "exists", return_value=False):
            self.assertIsNone(publication.project_source()["archive"])
