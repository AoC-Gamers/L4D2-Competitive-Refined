"""Check literal Source CFG commands against the selected game files."""

from collections import deque
import math
import re
from pathlib import Path

REQUIRED = {"generalfixes.cfg", "sharedplugins.cfg", "protectedplugins.cfg", "cvar_tracking.cfg"}
PROFILE_DATA = {"mapinfo.txt", "mapcvars.txt", "holdoutmapinfo.txt"}
PROFILE_CFGS = ("confogl.cfg", "confogl_plugins.cfg", "confogl_off.cfg")
RETIRED_PROFILE_CVARS = {
    "sm_survivor_mvp_brevity", "sm_survivor_mvp_brevity_latest", "sm_stats_autoprint_vs_round",
    "sm_skill_report_enable", "sm_skill_report_crow", "sm_skill_report_drawcrow",
    "l4d_tankdamage_enabled", "z_leap_damage_interrupt", "jockey_skeet_report",
    "confogl_match_allowvoting", "confogl_match_checkversion",
    "confogl_password", "confogl_password_reloaded", "confogl_limit_sniper",
    "confogl_remove_parachutist", "confogl_disable_ghost_hurt",
    "confogl_boss_unprohibit", "confogl_ghost_warp", "confogl_ghost_warp_reload", "hc_bridge_car_damage",
}
# These settings depend on the effective plugin list, including family CFGs.
PROFILE_CVAR_PROVIDERS = {
    "confogl_waterslowdown": "optional/l4d2_water_slowdown.smx",
    "confogl_slowdown_factor": "optional/l4d2_water_slowdown.smx",
    "l4d_obey_boss_spawn_cvars": "optional/bossspawningfix.smx",
    "l4d_obey_boss_spawn_except_static": "optional/bossspawningfix.smx",
    "l4d2_ghost_warp_flag": "optional/l4d2_ghost_warp.smx",
    "l4d2_ghost_warp_delay": "optional/l4d2_ghost_warp.smx",
    "hc_car_standing_damage": "optional/l4d2_hittable_control.smx",
    "hc_gauntlet_finale_multiplier": "optional/l4d2_hittable_control.smx",
    "l4d2_tank_bypass_extra_flow": "optional/l4d2_tank_horde_monitor.smx",
}
SERVER_TEMPLATES = (
    "autoexec.cfg", "server.cfg",
    "server_rate/T30.cfg", "server_rate/T60.cfg", "server_rate/T100.cfg", "server_rate/T120.cfg",
)


def inputs(root=Path("cfg")):
    """Preserve spelling and directory layout even on case-insensitive hosts."""
    if root.is_symlink() or not root.is_dir():
        raise ValueError(f"Expected a configuration directory at {root}")
    for path in sorted(root.rglob("*")):
        if path.is_symlink():
            raise ValueError(f"Symlink in CFG tree: {path}")
        if not path.is_file():
            continue
        relative = path.relative_to(root).as_posix()
        if relative.lower() in ("server.cfg", "autoexec.cfg"):
            raise ValueError(f"Keep server-specific settings out of the competitive tree: {path}")
        parts = relative.split("/")
        if path.suffix == ".cfg" or (len(parts) == 3 and parts[0] == "cfgogl" and path.name in PROFILE_DATA):
            yield path, relative


def commands(name, data):
    # Split at semicolons and // only outside double-quoted values.
    for number, line in enumerate(data.decode("utf-8-sig").splitlines(), 1):
        where = f"cfg/{name}:{number}"
        words = []
        for token in re.findall(r'"(?:\\.|[^"\\])*"|//.*|;|(?:[^\s";/]|/(?!/))+|"', line):
            if token == '"':
                raise ValueError(f"{where}: unterminated quote")
            if token == ";" or token.startswith("//"):
                if words:
                    yield where, words
                words = []
                if token.startswith("//"):
                    break
            elif token.startswith('"'):
                words.append(token[1:-1])
            else:
                words.append(token)
        if words:
            yield where, words


def check_rule(where, args):
    if (len(args) not in (3, 5, 6) or not re.fullmatch(r"[\w.]{1,63}", args[0], re.ASCII)
            or (args[1] == "0" and (len(args) < 5 or args[3] == "0"))
            or args[1] not in ("0", "1") or (len(args) >= 5 and args[3] not in ("0", "1"))
            or (len(args) == 6 and args[5] not in ("0", "1"))):
        raise ValueError(f"{where}: invalid confogl_trackclientcvar arguments")
    try:
        bounds = [float(x) for x in args[2:5:2]]
    except ValueError as exc:
        raise ValueError(f"{where}: invalid numeric bound") from exc
    if not all(map(math.isfinite, bounds)) or (
            len(bounds) == 2 and args[1] == args[3] == "1" and bounds[0] > bounds[1]):
        raise ValueError(f"{where}: invalid bounds for {args[0]}")


def match_modes(data):
    """Read the category, profile and display name structure used by Match Vote."""
    tokens = deque(word for _, words in commands("matchmodes.txt", data) for word in words)

    def take(expected=None):
        value = tokens.popleft() if tokens else ""
        if not value.strip() or (value in ("{", "}") if expected is None else value != expected):
            raise ValueError(f"matchmodes.txt: expected {expected or 'a value'}, got {value!r}")
        return value

    take("MatchModes")
    take("{")
    modes = set()
    categories = set()
    while tokens and tokens[0] != "}":
        category = take()
        if category.casefold() in categories:
            raise ValueError(f"matchmodes.txt: duplicate category {category}")
        categories.add(category.casefold())
        take("{")
        if tokens and tokens[0] == "}":
            raise ValueError(f"matchmodes.txt: empty category {category}")
        while tokens and tokens[0] != "}":
            mode = take()
            if not re.fullmatch(r"[a-z0-9_-]{1,31}", mode) or mode in modes:
                raise ValueError(f"matchmodes.txt: invalid or duplicate profile {mode}")
            modes.add(mode)
            take("{")
            take("name")
            take()
            take("}")
        take("}")
    take("}")
    if tokens or not modes:
        raise ValueError("matchmodes.txt: expected one nonempty MatchModes menu")
    return modes


def validate(configs, plugins, filter_paths=(), resources=(), menu=None):
    required = REQUIRED.copy()
    if "confoglcompmod.smx" in plugins:
        required.update(f"cfgogl/refined/{name}" for name in PROFILE_CFGS)
    if "match_vote.smx" in plugins and not menu:
        raise ValueError("Missing matchmodes.txt for Match Vote")
    modes = match_modes(menu) if menu else set()
    for mode in modes:
        required.update(f"cfgogl/{mode}/{name}" for name in PROFILE_CFGS)
        if f"cfgogl/{mode}/mapinfo.txt" not in resources:
            raise ValueError(f"Missing cfgogl/{mode}/mapinfo.txt")
    missing = required - configs.keys()
    if missing:
        raise ValueError(f"Missing required CFGs: {sorted(missing)}")
    parsed = {name: list(commands(name, data)) for name, data in configs.items()}

    def expand(name, stack=()):
        if name in stack:
            raise ValueError("Circular exec: " + " -> ".join((*stack, name)))
        for where, words in parsed[name]:
            if words[0].lower() != "exec":
                yield where, words
                continue
            if len(words) != 2:
                raise ValueError(f"{where}: expected one exec path")
            path = words[1]
            if not path.endswith(".cfg"):
                path += ".cfg"
            if path not in parsed:
                raise ValueError(f"{where}: missing CFG or wrong case: {path}")
            yield from expand(path, (*stack, name))

    def check_chain(roots):
        seen = {}
        loaded = {}
        started = False
        for root in roots:
            for where, words in expand(root):
                cmd = words[0].lower()
                args = words[1:]
                if root == "cvar_tracking.cfg":
                    if cmd not in ("confogl_trackclientcvar", "confogl_startclientchecking"):
                        raise ValueError(f"{where}: unexpected tracking command {cmd}")
                elif cmd in ("confogl_trackclientcvar", "confogl_startclientchecking", "confogl_resetclientcvars"):
                    raise ValueError(f"{where}: client checks belong to Confogl, not {root}")
                setting = args if cmd == "confogl_addcvar" else words
                if setting and setting[0].lower() == "stripper_cfg_path":
                    if len(setting) != 2 or setting[1].rstrip("/") not in filter_paths:
                        raise ValueError(f"{where}: invalid stripper_cfg_path or missing global_filters.cfg")
                if setting and setting[0].lower() in ("l4d_mapcvars_configdir", "sm_hbonus_configpath"):
                    if len(setting) != 2:
                        raise ValueError(f"{where}: expected one map settings path")
                    if setting[0].lower() == "l4d_mapcvars_configdir":
                        path = f"cfgogl/{setting[1]}/mapcvars.txt"
                    else:
                        path = setting[1].removeprefix("../../cfg/")
                        if not setting[1].startswith("../../cfg/") or not path.endswith("/holdoutmapinfo.txt"):
                            raise ValueError(f"{where}: invalid holdout settings path")
                    if path not in resources:
                        raise ValueError(f"{where}: missing cfg/{path}")
                operation = [word.lower() for word in words[:3]]
                if operation in (["sm", "plugins", "load"], ["sm", "plugins", "unload"]) or cmd == "pm_protect":
                    paths = args if cmd == "pm_protect" else words[3:]
                    if len(paths) != 1 or not paths[0]:
                        raise ValueError(f"{where}: expected one plugin path")
                    path = paths[0] if paths[0].endswith(".smx") else paths[0] + ".smx"
                    if path not in plugins:
                        raise ValueError(f"{where}: missing SMX or wrong case: {path}")
                    action = "protect" if cmd == "pm_protect" else operation[2]
                    if action == "load":
                        loaded[path] = where
                    elif action == "unload":
                        loaded.pop(path, None)
                    key = (action, path)
                elif cmd == "confogl_setcvars":
                    raise ValueError(f"{where}: Confogl starts server tracking automatically")
                elif cmd == "confogl_addcvar":
                    if len(args) != 2 or not args[0] or any(len(arg.encode()) >= 64 for arg in args):
                        raise ValueError(f"{where}: invalid confogl_addcvar name or value")
                    key = (cmd, args[0].lower())
                elif cmd == "confogl_trackclientcvar":
                    check_rule(where, args)
                    if started:
                        raise ValueError(f"{where}: tracking rule after client checks started")
                    key = (cmd, args[0].lower())
                elif cmd == "confogl_startclientchecking":
                    if args:
                        raise ValueError(f"{where}: unexpected arguments to {cmd}")
                    if not seen:
                        raise ValueError(f"{where}: client checks require at least one rule")
                    started = True
                    key = (cmd, "")
                else:
                    continue
                if key in seen:
                    raise ValueError(f"{where}: duplicate {key[0]} {key[1]} (first at {seen[key]})")
                seen[key] = where
        if roots == ["cvar_tracking.cfg"] and not started:
            raise ValueError("cfg/cvar_tracking.cfg: missing confogl_startclientchecking")
        return list(loaded)

    for name in parsed:
        check_chain([name])
    # Confogl resolves each match plugin list in the profile before falling back to cfg/.
    profiles = {name.rsplit("/", 1)[0] for name in parsed
                if name.startswith("cfgogl/") and name.endswith("/confogl_plugins.cfg")}
    filenames = ("generalfixes.cfg", "confogl_plugins.cfg", "sharedplugins.cfg")
    check_chain([name for name in filenames if name in parsed])
    for profile in sorted(profiles):
        chain = []
        for filename in filenames:
            local = f"{profile}/{filename}"
            chain.append(local if local in parsed else filename)
        loads = check_chain(chain)
        if "confoglcompmod.smx" in loads or profile.removeprefix("cfgogl/") in modes:
            check_mapinfo(profile, loads)
            if "basecommands.smx" not in loads:
                raise ValueError(f"{profile}: missing basecommands.smx for sm_cvar in server.cfg")
        if profile.removeprefix("cfgogl/") in modes:
            settings = [words for _, words in expand(f"{profile}/confogl.cfg")]
            off = [words for _, words in expand(f"{profile}/confogl_off.cfg")]
            check_profile(profile, loads, settings, off)


def check_mapinfo(profile, loads):
    """Verify the effective plugin order, including inherited lists and unloads."""
    provider = "optional/l4d2lib.smx"
    if provider not in loads:
        raise ValueError(f"{profile}: missing load for {provider}")
    index = loads.index(provider)
    if "left4dhooks.smx" not in loads[:index]:
        raise ValueError(f"{profile}: load Left 4 DHooks before L4D2Lib")
    consumers = {"confoglcompmod.smx", "optional/l4d2_saferoom_detect.smx",
                 "optional/l4d2_hybrid_scoremod.smx", "optional/l4d2_hybrid_scoremod_zone.smx",
                 "optional/l4d2_scoremod.smx", "optional/l4d2_horde_equaliser.smx",
                 "optional/witch_and_tankifier.smx"}
    for plugin in loads[:index]:
        if plugin in consumers:
            raise ValueError(f"{profile}: load L4D2Lib before {plugin}")


def check_profile(profile, loads, settings, off):
    """Check the match cycle after resolving shared CFGs and explicit unloads."""
    for path in ("confoglcompmod.smx", "match_vote.smx", "optional/readyup.smx", "optional/l4d2_saferoom_detect.smx"):
        if path not in loads:
            raise ValueError(f"{profile}: missing load for {path}")
    for provider in ("optional/l4d2_player_skills.smx", "optional/l4d2_player_stats.smx"):
        if provider not in loads:
            raise ValueError(f"{profile}: missing shared provider {provider}")
    if profile.endswith("1v1"):
        for path in ("optional/pause.smx", "optional/autopause.smx"):
            if path not in loads:
                raise ValueError(f"{profile}: missing load for {path}")
        if loads.index("optional/pause.smx") > loads.index("optional/autopause.smx"):
            raise ValueError(f"{profile}: load Pause before AutoPause")
    if loads.index("confoglcompmod.smx") > loads.index("match_vote.smx"):
        raise ValueError(f"{profile}: load Confogl before Match Vote")
    water = "optional/l4d2_water_slowdown.smx"
    if water in loads and loads.index(water) < loads.index("confoglcompmod.smx"):
        raise ValueError(f"{profile}: load Confogl before Water Slowdown")
    if "optional/holdout_bonus.smx" in loads:
        before = loads[:loads.index("optional/holdout_bonus.smx")]
        if "optional/l4d2_penalty_bonus.smx" not in before:
            raise ValueError(f"{profile}: load Penalty Bonus before Holdout Bonus")
    scoring = {"optional/l4d2_scoremod.smx", "optional/l4d2_hybrid_scoremod.smx",
               "optional/l4d2_hybrid_scoremod_zone.smx"}
    selected = scoring.intersection(loads)
    if len(selected) != 1:
        raise ValueError(f"{profile}: expected one scoring plugin")
    for words in settings:
        name = words[0].lower()
        if name in ("confogl_addcvar", "sm_cvar") and len(words) > 1:
            name = words[1].lower()
        if name in RETIRED_PROFILE_CVARS:
            raise ValueError(f"{profile}: obsolete profile ConVar {name}")
        provider = PROFILE_CVAR_PROVIDERS.get(name)
        if provider and provider not in loads:
            raise ValueError(f"{profile}: {name} requires {provider}")
        if any(word.lower().startswith("confogl_sm_") for word in words[:2]):
            raise ValueError(f"{profile}: obsolete Confogl scoring ConVar")
    if "optional/l4d2_hybrid_scoremod.smx" in selected:
        modes = []
        for words in settings:
            if len(words) < 2 or words[0].lower() != "confogl_addcvar":
                continue
            name = words[1].lower()
            if name == "smplus_mode":
                modes.append(words[2:])
            if name.startswith("sm2_") or name in {
                "sm_enable", "sm_healthbonusratio", "sm_survivalbonusratio", "sm_mapmulti",
                "sm_custommaxdistance", "sm_first_aid_heal_percent", "sm_pain_pills_health_value",
                "sm_adrenaline_health_buffer", "sm_tempmulti_incap_0", "sm_tempmulti_incap_1",
                "sm_tempmulti_incap_2", "smplus_zone_mode",
            }:
                raise ValueError(f"{profile}: obsolete scoring ConVar {words[1]}")
        if len(modes) != 1 or modes[0] not in (["0"], ["1"], ["2"]):
            raise ValueError(f"{profile}: expected exactly one smplus_mode (0, 1 or 2)")
    if not off or off[-1] != ["pm_unload_plugins", "refresh"]:
        raise ValueError(f"{profile}: expected Plugin Manager refresh on exit")
