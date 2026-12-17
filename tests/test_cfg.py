"""Check manual CFGs before fetching SDKs and exercise failure cases."""

from pathlib import Path
import tempfile
import unittest

from scripts.package import cfg
from scripts.components import components, safe
from scripts.package.artifact import GAME, check_configs


class ManualConfigTests(unittest.TestCase):
    def repository_files(self):
        files = {}
        seen = set()

        def add(target, data):
            key = safe(target).as_posix()
            self.assertNotIn(key.casefold(), seen, f"Duplicate destination: {key}")
            seen.add(key.casefold())
            files[key] = data

        # No frameworks are downloaded in the preflight job. Packaging checks the real archives.
        for name in ("admin-flatfile", "adminhelp", "adminmenu", "basebans", "basecomm",
                     "basecommands", "funcommands", "playercommands"):
            add(Path("base/addons/sourcemod/plugins") / (name + ".smx"), None)
        for source, relative in cfg.inputs():
            add(GAME / "cfg" / relative, source.read_bytes())
        for item in components().values():
            if item.kind == "plugins":
                add(GAME / item.target, None)
            if item.root == Path("metamod/stripper"):
                for folder, base in (("filters", "cfg/stripper"), ("defaults", "addons/stripper")):
                    root = item.root / folder
                    for path in root.rglob("global_filters.cfg"):
                        add(GAME / base / path.relative_to(root).as_posix(), path.read_bytes())
            if not item.overrides("package"):
                for name in item.spec.get("cfg", []):
                    add(GAME / "cfg/sourcemod" / name, (item.root / "cfg" / name).read_bytes())
            if item.name == "match_vote":
                self.assertIn("matchmodes.txt", item.spec["configs"])
                add(GAME / "addons/sourcemod/configs/matchmodes.txt",
                    (item.root / "configs/matchmodes.txt").read_bytes())
        return files

    def test_repository(self):
        files = self.repository_files()
        check_configs(files)
        modes = cfg.match_modes(files["competitive/addons/sourcemod/configs/matchmodes.txt"])
        profiles = {p.name for p in Path("cfg/cfgogl").iterdir() if p.is_dir()}
        self.assertEqual(modes, profiles - {"refined"})
        self.assertEqual(len(modes), 25)

    def test_server_templates(self):
        root = Path("templates/cfg")
        templates = {
            name: [args for _, args in cfg.commands(name, (root / name).read_bytes())]
            for name in cfg.SERVER_TEMPLATES
        }
        self.assertTrue(templates["autoexec.cfg"])
        self.assertFalse(any(args[0] in ("sm_cvar", "exec") for args in templates["autoexec.cfg"]))
        self.assertEqual([args for args in templates["server.cfg"] if args[0] == "exec"],
                         [["exec", "server_rate/T100.cfg"]])
        nextbot = {"nb_update_frequency", "nb_update_maxslide", "nb_update_framelimit"}
        preset_only = nextbot | {"tick_door_speed"}
        for name in ("autoexec.cfg", "server.cfg"):
            for args in templates[name]:
                key = args[1] if args[0] == "sm_cvar" else args[0]
                self.assertNotIn(key.lower(), preset_only, f"Set {key} in the rate preset only")
        for tick, budget, door_speed in ((30, 15, "1.0"), (60, 8, "1.0"),
                                         (100, 5, "1.67"), (120, 4, "2.0")):
            with self.subTest(tick=tick):
                values = {}
                for args in templates[f"server_rate/T{tick}.cfg"]:
                    name, value = args[1:] if args[0] == "sm_cvar" else args
                    name = name.lower()
                    self.assertNotIn(name, values)
                    if name in nextbot:
                        self.assertEqual(args[0], "sm_cvar")
                    values[name] = value
                self.assertAlmostEqual(float(values["nb_update_frequency"]), 1 / tick, places=6)
                self.assertEqual(values["nb_update_maxslide"], "1")
                self.assertEqual(values["nb_update_framelimit"], str(budget))
                self.assertEqual(values["tick_door_speed"], door_speed)
                for name in ("sv_minrate", "sv_maxrate", "net_splitpacket_maxrate"):
                    self.assertEqual(values[name], str(tick * 1000))
                for name in ("sv_minupdaterate", "sv_maxupdaterate", "sv_mincmdrate", "sv_maxcmdrate"):
                    self.assertEqual(values[name], str(tick))

    def test_server_templates_leave_gravity_to_the_server(self):
        for name in cfg.SERVER_TEMPLATES:
            data = (Path("templates/cfg") / name).read_bytes()
            for where, args in cfg.commands(name, data):
                key = args[1] if args[0].lower() == "sm_cvar" else args[0]
                self.assertNotEqual(key.lower(), "sv_gravity", where)

    def test_match_vote_menu(self):
        entry = '"demo" { "name" "Demo" }'
        menu = '"MatchModes" { "Group" { %s } }'
        self.assertEqual(cfg.match_modes((menu % entry).encode()), {"demo"})
        for invalid in ("", entry + entry, entry.replace("demo", "../demo"),
                        entry.replace("Demo", ""), entry[:-1], entry.replace("name", "title")):
            with self.subTest(entry=invalid), self.assertRaisesRegex(ValueError, "matchmodes.txt"):
                cfg.match_modes((menu % invalid).encode())

    def test_missing_profile_dependencies(self):
        files = self.repository_files()
        for target in ("base/addons/sourcemod/plugins/adminhelp.smx",
                       "competitive/addons/sourcemod/configs/matchmodes.txt",
                       "competitive/cfg/cfgogl/eq/shared_plugins.cfg",
                       "competitive/cfg/cfgogl/zm2v2/mapcvars.txt",
                       "competitive/cfg/cfgogl/pmelite/holdoutmapinfo.txt",
                       "competitive/cfg/cfgogl/nextmod/mapinfo.txt",
                       "competitive/cfg/cfgogl/zh2v2/confogl_off.cfg",
                       "competitive/cfg/confogl_personalize.cfg",
                       "competitive/cfg/confogl_rates.cfg"):
            data = files.pop(target)
            with self.subTest(target=target), self.assertRaisesRegex(ValueError, Path(target).name):
                check_configs(files)
            files[target] = data

    def test_profile_load_and_reset(self):
        files = self.repository_files()
        for name, extra, error in (
            ("zonemod/confogl_plugins.cfg", "sm plugins load optional/l4d2_scoremod.smx", "scoring"),
            ("neomod/confogl_plugins.cfg", "sm plugins unload fixes/unknown.smx", "missing SMX"),
            ("zonemod/confogl_plugins.cfg", "sm plugins unload optional/readyup.smx", "missing load"),
            ("eq/confogl_off.cfg", "echo late", "refresh on exit"),
            ("zm1v1/confogl_plugins.cfg", "sm plugins unload optional/autopause.smx", "missing load"),
        ):
            key = "competitive/cfg/cfgogl/" + name
            with self.subTest(name=name), self.assertRaisesRegex(ValueError, error):
                check_configs({**files, key: files[key] + b"\n" + extra.encode()})

    def test_inherited_pause_order(self):
        files = self.repository_files()
        shared = "competitive/cfg/cfgogl/nextmod/shared_plugins.cfg"
        pause = b"sm plugins load optional/pause.smx"
        auto = b"sm plugins load optional/autopause.smx"
        files[shared] = files[shared].replace(pause, b"").replace(auto, auto + b"\n" + pause)
        with self.assertRaisesRegex(ValueError, "load Pause before AutoPause"):
            check_configs(files)

    def test_scoring_configuration(self):
        files = self.repository_files()
        shared = "competitive/cfg/cfgogl/zonemod/shared_settings.cfg"
        mode = b"confogl_addcvar smplus_mode 2"
        self.assertIn(mode, files[shared])
        for replacement, error in (
            (b"", "smplus_mode"),
            (mode + b"\n" + mode, "smplus_mode"),
            (b"confogl_addcvar smplus_mode 3", "smplus_mode"),
            (mode + b"\nconfogl_addcvar sm2_pills_hp_factor 4.0", "obsolete scoring"),
            (mode + b"\nconfogl_addcvar SM_enable 1", "obsolete scoring"),
        ):
            with self.subTest(replacement=replacement), self.assertRaisesRegex(ValueError, error):
                check_configs({**files, shared: files[shared].replace(mode, replacement)})

    def test_refined_match_cycle(self):
        def commands(path):
            source = Path("cfg") / path
            return [words for _, words in cfg.commands(path, source.read_bytes())]

        protected = commands("protectedplugins.cfg")
        fixes = commands("cfgogl/refined/generalfixes.cfg")
        for name in ("left4dhooks.smx", "fixes/command_buffer.smx"):
            self.assertIn(["pm_protect", name], protected)
            self.assertIn(["sm", "plugins", "load", name], fixes)
        profile = "cfgogl/refined/"
        for name in ("l4d_pause_message.smx", "anticheat/l4d2_noghostcheat.smx"):
            self.assertIn(["sm", "plugins", "load", name], fixes)
        loads = commands(profile + "confogl_plugins.cfg")
        self.assertLess(loads.index(["sm", "plugins", "load", "confoglcompmod.smx"]),
                        loads.index(["sm", "plugins", "load", "match_vote.smx"]))
        self.assertIn(["exec", "cvar_tracking.cfg"], commands(profile + "confogl.cfg"))
        self.assertEqual(commands(profile + "confogl_off.cfg")[-1], ["pm_unload_plugins", "refresh"])

    def setUp(self):
        self.plugins = {"fixes/example.smx"}
        self.cfg = {key: b"// empty" for key in cfg.REQUIRED}
        self.cfg["cvar_tracking.cfg"] = b"confogl_trackclientcvar test 1 0 1 2\nconfogl_startclientchecking"

    def test_commands(self):
        self.cfg["generalfixes.cfg"] = b'echo "https://example.org/a;b"; sm plugins load "fixes/example" // ok'
        self.cfg["protectedplugins.cfg"] = b'pm_protect fixes/example.smx'
        cfg.validate(self.cfg, self.plugins)

    def test_stripper_filters_are_not_console_commands(self):
        self.cfg["generalfixes.cfg"] = b"confogl_addcvar stripper_cfg_path cfg/stripper/demo"
        files = {f"competitive/cfg/{name}": data for name, data in self.cfg.items()}
        files["competitive/cfg/stripper/demo/global_filters.cfg"] = b'; ignored "quote'
        files["competitive/cfg/stripper/demo/maps/test.cfg"] = b"exec missing.cfg"
        check_configs(files)
        for command in (b"stripper_cfg_path cfg/stripper/missing",
                        b"confogl_addcvar stripper_cfg_path cfg/stripper/Demo",
                        b"exec stripper/demo/maps/test.cfg"):
            files["competitive/cfg/generalfixes.cfg"] = command
            with self.subTest(command=command), self.assertRaises(ValueError):
                check_configs(files)

    def test_invalid_references(self):
        for command in [b"exec missing.cfg", b"exec ../other.cfg", b"exec generalfixes.cfg",
                        b"pm_protect unknown.smx", b"sm plugins load fixes/Example.smx",
                        b"sm plugins load", b'exec "missing']:
            with self.subTest(command=command), self.assertRaises(ValueError):
                cfg.validate({**self.cfg, "generalfixes.cfg": command}, self.plugins)

    def test_profile_chain(self):
        self.cfg["generalfixes.cfg"] = b"sm plugins load fixes/example.smx"
        self.cfg["cfgogl/demo/confogl_plugins.cfg"] = b"exec cfgogl/base/shared_plugins.cfg"
        self.cfg["cfgogl/base/shared_plugins.cfg"] = b"sm plugins load fixes/example.smx"
        with self.assertRaisesRegex(ValueError, "duplicate load"):
            cfg.validate(self.cfg, self.plugins)
        self.cfg["cfgogl/demo/generalfixes.cfg"] = b"// local override"
        cfg.validate(self.cfg, self.plugins)
        self.cfg["cfgogl/base/shared_plugins.cfg"] = b"exec cfgogl/demo/confogl_plugins.cfg"
        with self.assertRaisesRegex(ValueError, "Circular exec"):
            cfg.validate(self.cfg, self.plugins)

    def test_global_chain(self):
        self.cfg["generalfixes.cfg"] = b"sm plugins load fixes/example"
        self.cfg["confogl_plugins.cfg"] = b"sm plugins load fixes/example.smx"
        with self.assertRaisesRegex(ValueError, "duplicate load"):
            cfg.validate(self.cfg, self.plugins)

    def test_invalid_tracking(self):
        for rule in ["foo 1 10 1 0", "foo 2 1", "foo 1 nan", "foo 1 0 1", "foo 1 0 1 2 9",
                     "foo 1 0; confogl_trackclientcvar FOO 1 0"]:
            with self.subTest(rule=rule), self.assertRaises(ValueError):
                self.cfg["cvar_tracking.cfg"] = f"confogl_trackclientcvar {rule}; confogl_startclientchecking".encode()
                cfg.validate(self.cfg, self.plugins)
        for data in [b"// no start", b"confogl_startclientchecking; confogl_trackclientcvar foo 1 0",
                     b"confogl_startclientchecking; confogl_startclientchecking"]:
            with self.assertRaises(ValueError):
                cfg.validate({**self.cfg, "cvar_tracking.cfg": data}, self.plugins)

    def test_resource_selection(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            (root / "cfgogl/demo").mkdir(parents=True)
            for name in ["test.cfg", "cfgogl/demo/mapinfo.txt", "cfgogl/demo/demo.cfg", ".env", "test.cfg.bak"]:
                (root / name).touch()
            self.assertEqual({p for _, p in cfg.inputs(root)},
                             {"test.cfg", "cfgogl/demo/mapinfo.txt", "cfgogl/demo/demo.cfg"})
            (root / "server.cfg").touch()
            with self.assertRaisesRegex(ValueError, "server-specific"):
                list(cfg.inputs(root))
