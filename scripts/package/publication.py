"""Build the installation guide, source references and attribution for a server ZIP."""

import os
import re
import subprocess
from pathlib import Path


def project_source():
    """Only advertise a revision when it represents the checkout used for this build."""
    def git(*args):
        if not Path(".git").exists():
            return None
        result = subprocess.run(["git", *args], capture_output=True, text=True)
        return result.stdout.strip() if result.returncode == 0 else None

    actions = os.environ.get("GITHUB_ACTIONS") == "true"
    commit = git("rev-parse", "--verify", "HEAD")
    clean = bool(commit and git("status", "--porcelain", "--untracked-files=normal") == "")
    if actions:
        name = os.environ["GITHUB_REPOSITORY"]
        if not clean or commit != os.environ["GITHUB_SHA"]:
            raise ValueError("CI requires a clean checkout of GITHUB_SHA to link the matching source.")
    else:
        origin = git("remote", "get-url", "origin") or ""
        match = re.fullmatch(r"(?:https://github.com/|git@github.com:)([\w.-]+/[\w.-]+)", origin)
        name = match[1].removesuffix(".git") if match else None
        # A local-only commit does not have a GitHub archive.
        if clean and name:
            clean = bool(git("branch", "-r", "--contains", commit, "--list", "origin/*"))

    repo = f"https://github.com/{name}" if name else None
    sha = commit if clean and repo else None
    return {"repository": repo, "commit": sha, "archive": f"{repo}/archive/{sha}.zip" if sha else None}


def source_links(source, frameworks):
    lines = ["## Source code", "This ZIP contains server files only. Build tools and project sources are separate."]
    if source["repository"]:
        lines.append(f"[L4D2 Competitive Refined repository]({source['repository']})")
    if source["archive"]:
        lines.append(f"[Download the project sources for `{source['commit']}`]({source['archive']}). "
                     "The archive includes the Makefile and build instructions in `docs/development.md`.")
    else:
        lines.append("Local build with no verified project download URL. Obtain the matching Refined "
                     "source tree from the builder before redistributing this package.")

    for key, title in (("sourcemod", "SourceMod"), ("metamod", "Metamod:Source")):
        item = frameworks[key]
        lines.append(f"**{title} {item['version']}** · [Repository]({item['repository']}) · "
                     f"[Download sources]({item['archive']}) · [Original binaries]({item['url']})")
    lines.append("For framework builds, check out the linked release tags with Git submodules. "
                 "GitHub ZIP downloads omit submodule contents.")
    return "\n\n".join(lines) + "\n"


def attribution(key, readme):
    text = readme.decode("utf-8-sig").replace("\r\n", "\n")
    sections = re.split(r"^## (.+)$", text, flags=re.M)
    content = dict(zip(sections[1::2], sections[2::2]))
    credits = content.get("Credits and source code", "").strip()
    terms = content.get("Licenses and notices", "").strip()
    if not terms or "https://" not in credits:
        raise ValueError(f"{key}/README.md needs credits, a source URL and license information.")
    # Keep author links. Replace repository-relative links with their display text.
    body = (credits + "\n\n" + terms).replace("[Metadata](metadata.json)", "").strip()
    return re.sub(r"\[([^\]\n]+)\]\((?!https?://)[^)]+\)", r"\1", body)


def documents(files, inputs, components, source, frameworks):
    """Group byte-identical notices and associate each component with its own terms."""
    # Reuse copies that must remain at their official SourceMod install paths.
    licenses = {files["base/addons/sourcemod/" + name]: "base/addons/sourcemod/" + name
                for name in ("LICENSE.txt", "GPLv2.txt", "GPLv3.txt")}
    credits = ["# Credits and licenses", "Based on [SirPlease and contributors’ L4D2 Competitive Rework]"
               "(https://github.com/SirPlease/L4D2-Competitive-Rework). See [the installation guide]"
               "(README.md#source-code) for the matching sources.", "## Frameworks"]
    for key, title in (("sourcemod", "SourceMod"), ("metamod", "Metamod:Source")):
        item = frameworks[key]
        credits.append(f"**{title} {item['version']}** · AlliedModders · [Source]({item['archive']})")

    def store(name, data):
        if data not in licenses:
            target = "licenses/" + name
            if target in files:
                raise ValueError(f"Conflicting license texts: {target}")
            files[target] = data
            licenses[data] = target
        return licenses[data]

    mm = store("Metamod-Source.txt", inputs["metamod-source/LICENSE.txt"])
    credits.append(f"[Metamod:Source license]({mm}) · [SourceMod terms and exceptions]"
                   "(base/addons/sourcemod/LICENSE.txt) · [GPLv2](base/addons/sourcemod/GPLv2.txt) · "
                   "[GPLv3](base/addons/sourcemod/GPLv3.txt)")
    store("GPL-3.0.txt", inputs["cfg/LICENSE"])
    groups = [(f"{meta['type']}/{name}", f"{meta['name']} {meta['version']}") for name, meta in components.items()]
    for key, title in [*groups, ("cfg", "Manual configurations")]:
        credits.extend([f"## {title}", attribution(key, inputs[key + "/README.md"])])
        links = []
        for path, data in inputs.items():
            if not path.startswith(key + "/") or path == key + "/README.md":
                continue
            relative = path[len(key) + 1:]
            # Keep distinct upstream versions of the same license text verbatim.
            target = store(key + "/" + relative.removeprefix("licenses/"), data)
            links.append(f"[`{relative}`]({target})")
        credits.append(" · ".join(links))
    files["CREDITS.md"] = ("\n\n".join(credits) + "\n").encode()
    guide = Path("docs/installation.md").read_text(encoding="utf-8")
    guide = guide.replace("`CREDITS.md`", "[CREDITS.md](CREDITS.md)")
    files["README.md"] = (guide.rstrip() + "\n\n" + source_links(source, frameworks)).encode()
