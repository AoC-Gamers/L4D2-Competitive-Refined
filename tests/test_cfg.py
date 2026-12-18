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

    def test_mapinfo_provider_order(self):
        files = self.repository_files()
        fixes = "competitive/cfg/generalfixes.cfg"
        minimal = "competitive/cfg/cfgogl/refined/generalfixes.cfg"
        profile = "competitive/cfg/cfgogl/zm1v1/confogl_plugins.cfg"
        load = b"sm plugins load optional/l4d2lib.smx"
        for target in (fixes, minimal):
            with self.subTest(target=target), self.assertRaisesRegex(ValueError, "missing load for optional/l4d2lib"):
                check_configs({**files, target: files[target].replace(load, b"")})
        with self.assertRaisesRegex(ValueError, "load L4D2Lib before"):
            check_configs({**files, profile: files[profile] + b"\n" + load,
                           "competitive/cfg/cfgogl/zm1v1/generalfixes.cfg": files[fixes].replace(load, b"")})
        with self.assertRaisesRegex(ValueError, "load Left 4 DHooks before"):
            check_configs({**files, fixes: load + b"\n" + files[fixes].replace(load, b"")})
        with self.assertRaisesRegex(ValueError, "missing load for optional/l4d2_saferoom_detect"):
            check_configs({**files, profile: files[profile] + b"\nsm plugins unload optional/l4d2_saferoom_detect.smx"})

    def test_inherited_pause_order(self):
        files = self.repository_files()
        shared = "competitive/cfg/cfgogl/nextmod/shared_plugins.cfg"
        pause = b"sm plugins load optional/pause.smx"
        auto = b"sm plugins load optional/autopause.smx"
        files[shared] = files[shared].replace(pause, b"").replace(auto, auto + b"\n" + pause)
        with self.assertRaisesRegex(ValueError, "load Pause before AutoPause"):
            check_configs(files)

    def test_retired_profile_cvars(self):
        files = self.repository_files()
        deadman = "competitive/cfg/cfgogl/deadman/deadman.cfg"
        for command in (b"confogl_addcvar confogl_boss_unprohibit 0", b"CONFOGL_GHOST_WARP 1",
                        b"sm_cvar confogl_ghost_warp_reload 1", b"confogl_addcvar hc_bridge_car_damage 25"):
            with self.subTest(command=command), self.assertRaisesRegex(ValueError, "obsolete profile ConVar"):
                check_configs({**files, deadman: files[deadman] + b"\n" + command})

    def test_per_map_commands_require_basecommands(self):
        files = self.repository_files()
        for profile in ("refined", "deadman"):
            path = f"competitive/cfg/cfgogl/{profile}/confogl_plugins.cfg"
            with self.subTest(profile=profile), self.assertRaisesRegex(ValueError, f"{profile}: missing basecommands"):
                check_configs({**files, path: files[path] + b"\nsm plugins unload basecommands.smx"})

    def test_deadman_inherits_match_vote_policy(self):
        for path in Path("cfg/cfgogl/deadman").glob("*.cfg"):
            for where, words in cfg.commands(path.name, path.read_bytes()):
                for word in words[:2]:
                    self.assertNotIn(word.lower(), {"sm_match_vote_enabled", "sm_match_player_limit"}, where)

    def test_retired_confogl_modules(self):
        files = self.repository_files()
        profile = "competitive/cfg/cfgogl/zonemod/shared_settings.cfg"
        for name in ("password", "password_reloaded", "limit_sniper", "remove_parachutist",
                     "disable_ghost_hurt", "boss_unprohibit", "ghost_warp", "ghost_warp_reload"):
            with self.subTest(name=name), self.assertRaisesRegex(ValueError, f"obsolete profile ConVar confogl_{name}"):
                check_configs({**files, profile: files[profile] + f"\nconfogl_addcvar confogl_{name} 1".encode()})

    def test_deadman_retired_match_commands(self):
        files = self.repository_files()
        profile = "competitive/cfg/cfgogl/deadman/confogl.cfg"
        for name, value in (("confogl_match_allowvoting", 1), ("confogl_match_checkversion", 0)):
            for prefix in ("", "sm_cvar ", "confogl_addcvar "):
                command = f'\n{prefix}{name} "{value}"'.encode()
                with self.subTest(command=command), self.assertRaisesRegex(ValueError, f"obsolete profile ConVar {name}"):
                    check_configs({**files, profile: files[profile] + command})

    def test_profile_cvar_providers(self):
        files = self.repository_files()
        # A plugin shipped in the ZIP can still be absent from a given match.
        neo = "competitive/cfg/cfgogl/neomod/shared_settings.cfg"
        extra = b"\nconfogl_addcvar l4d2_tank_bypass_extra_flow 1500"
        with self.assertRaisesRegex(ValueError, "neomod: l4d2_tank_bypass_extra_flow requires"):
            check_configs({**files, neo: files[neo] + extra})
        variants = "competitive/cfg/cfgogl/zm1v1/confogl_plugins.cfg"
        for provider in ("bossspawningfix", "l4d2_ghost_warp", "l4d2_hittable_control", "l4d2_tank_horde_monitor"):
            unload = f"\nsm plugins unload optional/{provider}.smx".encode()
            with self.subTest(provider=provider), self.assertRaisesRegex(ValueError, f"requires optional/{provider}"):
                check_configs({**files, variants: files[variants] + unload})

    def test_water_slowdown_profiles(self):
        files = self.repository_files()
        plugin = b"sm plugins load optional/l4d2_water_slowdown.smx"
        expected = {"deadman", "pmelite"}
        self.assertEqual({Path(path).parent.name for path, data in files.items()
                          if path.endswith(".cfg") and plugin in data}, expected)
        for mode in expected:
            path = f"competitive/cfg/cfgogl/{mode}/confogl_plugins.cfg"
            without = files[path].replace(plugin, b"")
            with self.subTest(mode=mode), self.assertRaisesRegex(ValueError, "confogl_waterslowdown requires"):
                check_configs({**files, path: without})
            before = without.replace(b"sm plugins load confoglcompmod.smx",
                                     plugin + b"\nsm plugins load confoglcompmod.smx")
            with self.assertRaisesRegex(ValueError, "load Confogl before Water Slowdown"):
                check_configs({**files, path: before})

        path = "competitive/cfg/cfgogl/zonemod/shared_settings.cfg"
        with self.assertRaisesRegex(ValueError, "confogl_slowdown_factor requires"):
            check_configs({**files, path: files[path] + b"\nconfogl_addcvar confogl_slowdown_factor 0.9"})

    def test_mvp_cvar_providers(self):
        files = self.repository_files()
        for mode in ("amrv2v2", "amrv3v3"):
            path = f"competitive/cfg/cfgogl/{mode}/confogl_plugins.cfg"
            unload = b"\nsm plugins unload optional/survivor_mvp.smx"
            with self.subTest(mode=mode), self.assertRaisesRegex(
                ValueError, f"{mode}: sm_survivor_mvp_brevity requires optional/survivor_mvp"
            ):
                check_configs({**files, path: files[path] + unload})

        # NextMod 1v1 inherits Survivor MVP, but does not run PlayStats.
        path = "competitive/cfg/cfgogl/nextmod1v1/nextmod1v1.cfg"
        for name in ("sm_survivor_mvp_brevity_latest", "sm_stats_autoprint_vs_round"):
            command = f"\nconfogl_addcvar {name} 1".encode()
            with self.subTest(name=name), self.assertRaisesRegex(
                ValueError, f"nextmod1v1: {name} requires optional/l4d2_playstats"
            ):
                check_configs({**files, path: files[path] + command})

    def test_scoring_configuration(self):
        files = self.repository_files()
        shared = "competitive/cfg/cfgogl/zonemod/shared_settings.cfg"
        mode = b"confogl_addcvar smplus_mode 2"
        self.assertIn(mode, files[shared])
        for replacement, error in (
            (mode + b"\nconfogl_addcvar confogl_SM_enable 0", "obsolete Confogl scoring"),
            (mode + b"\nconfogl_SM_healthbonusratio 2.0", "obsolete Confogl scoring"),
            (b"", "smplus_mode"),
            (mode + b"\n" + mode, "smplus_mode"),
            (b"confogl_addcvar smplus_mode 3", "smplus_mode"),
            (mode + b"\nconfogl_addcvar sm2_pills_hp_factor 4.0", "obsolete scoring"),
            (mode + b"\nconfogl_addcvar SM_enable 1", "obsolete scoring"),
        ):
            with self.subTest(replacement=replacement), self.assertRaisesRegex(ValueError, error):
                check_configs({**files, shared: files[shared].replace(mode, replacement)})

    def test_process_plugins_survive_match_switches(self):
        path = "protectedplugins.cfg"
        commands = [words for _, words in cfg.commands(path, (Path("cfg") / path).read_bytes())]
        for name in ("basecommands.smx", "fixes/l4d_console_spam.smx"):
            self.assertEqual(commands.count(["pm_protect", name]), 1)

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
        self.assertNotIn(["exec", "cvar_tracking.cfg"], commands(profile + "confogl.cfg"))
        self.assertEqual(commands(profile + "confogl_off.cfg")[-2:], [
            ["confogl_resetcvars"], ["pm_unload_plugins", "refresh"]])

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

    def test_server_registration_belongs_to_the_match(self):
        files = self.repository_files()
        shared = "competitive/cfg/cfgogl/zonemod/shared_settings.cfg"
        for extra, error in ((b"confogl_setcvars", "starts server tracking automatically"),
                             (b"confogl_addcvar MP_GAMEMODE versus", "duplicate confogl_addcvar mp_gamemode"),
                             (b"confogl_addcvar test " + b"x" * 64, "invalid confogl_addcvar")):
            with self.subTest(command=extra), self.assertRaisesRegex(ValueError, error):
                check_configs({**files, shared: files[shared] + b"\n" + extra})

    def test_profiles_cannot_replay_or_reset_match_checks(self):
        for command in (b"exec cvar_tracking", b"confogl_resetclientcvars",
                        b"confogl_trackclientcvar foo 1 0", b"confogl_startclientchecking"):
            with self.subTest(command=command), self.assertRaisesRegex(ValueError, "client checks belong"):
                cfg.validate({**self.cfg, "cfgogl/custom/shared_settings.cfg": command}, self.plugins)

    def test_invalid_tracking(self):
        for rule in ["foo 0 1", "foo 0 1 0 2", "foo 1 10 1 0", "foo 2 1", "foo 1 nan", "foo 1 0 1", "foo 1 0 1 2 9",
                     "foo 1 0; confogl_trackclientcvar FOO 1 0"]:
            with self.subTest(rule=rule), self.assertRaises(ValueError):
                self.cfg["cvar_tracking.cfg"] = f"confogl_trackclientcvar {rule}; confogl_startclientchecking".encode()
                cfg.validate(self.cfg, self.plugins)
        for data in [b"// no start", b"confogl_startclientchecking", b"confogl_startclientchecking; confogl_trackclientcvar foo 1 0",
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
