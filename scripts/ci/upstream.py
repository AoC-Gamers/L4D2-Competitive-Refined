"""Compare upstream revisions without checking out or running upstream code."""

import argparse
from collections import defaultdict
import json
import os
from pathlib import Path
import re
import subprocess
from urllib.parse import quote


CONFIG = Path(__file__).resolve().parents[2] / "upstream.json"
SHA = r"[0-9a-f]{40}"
MARKER = re.compile(rf"<!-- refined-upstream:({SHA}):({SHA}) -->")
END = "<!-- end-refined-upstream -->"
TITLE = "Review upstream changes from SirPlease"
CHECKLIST = """## Review checklist

- [ ] Review the commits and identify local changes to preserve.
- [ ] Check providers, consumers, gamedata and platform-specific binaries.
- [ ] Integrate selected changes on `develop` and document any exclusions.
- [ ] Bump each modified plugin or extension version and update its CHANGELOG.md.
- [ ] Validate the build and packages and record any pending server tests.
- [ ] Advance `reviewed_commit` in `upstream.json` through the last reviewed commit."""


def api(path, method="GET", **fields):
    command = ["gh", "api", "--method", method, path]
    if fields:
        command.extend(["--input", "-"])
    result = subprocess.run(command, input=json.dumps(fields) if fields else None,
                            stdout=subprocess.PIPE, text=True, check=True)
    return json.loads(result.stdout)


def classify(filename):
    path = filename.lower()
    if path.startswith("cfg/stripper/"):
        return "Medium", "Stripper filters"
    if path.startswith("cfg/cfgogl/"):
        return "Medium", "Competitive profiles"
    if path.startswith("scripts/vscripts/"):
        return "Medium", "VScripts"
    if path.startswith("addons/sourcemod/translations/"):
        return "Low", "Translations"
    if path.startswith("addons/sourcemod/gamedata/"):
        return "High", "Gamedata"
    if path.endswith(".smx"):
        return "High", "Compiled plugins (check matching sources)"
    if path.endswith((".dll", ".so")):
        return "High", "Native binaries (check sources and both platforms)"
    if path.startswith("addons/sourcemod/scripting/"):
        if "/include/" in path:
            return "High", "Libraries and public APIs"
        if path.endswith((".sp", ".inc")):
            return "High", "Plugin sources"
    if path.startswith(("cfg/", "addons/sourcemod/configs/", "addons/sourcemod/data/")):
        return "Medium", "Shared settings and data"
    return "Manual", "Other files"


def display(path):
    # Keep arbitrary upstream names out of Markdown links, mentions and HTML.
    escaped = quote(path, safe="/ ._-")
    return "`" + (escaped if len(escaped) <= 180 else escaped[:177] + "...") + "`"


def report(repo, base, head, comparison):
    url = f"https://github.com/{repo}"
    total = comparison["total_commits"]
    files = comparison["files"]
    commit_word = "commit" if total == 1 else "commits"
    lines = [f"<!-- refined-upstream:{base}:{head} -->",
             f"[Compare `{base[:8]}` to `{head[:8]}`]({url}/compare/{base}...{head})",
             f"**{total} {commit_word}** · **Changed files returned by GitHub: {len(files)}**"]
    if comparison["status"] != "ahead":
        lines.append("**History changed.** Check the common ancestor and both revisions manually "
                     "before moving the review baseline.")
    if len(files) >= 300:
        lines.append("**GitHub's file list may be incomplete.** Review the full range locally.")
    groups = defaultdict(list)
    for file in files:
        name = display(file["filename"])
        if "previous_filename" in file:
            name = display(file["previous_filename"]) + " → " + name
        groups[classify(file["filename"])].append(f"{file['status']} {name}")
    for priority in ("High", "Medium", "Low", "Manual"):
        for (level, category), changes in sorted(groups.items()):
            if level == priority:
                lines.append(f"### {level} · {category} ({len(changes)})")
                shown = changes[:10]
                lines.append("\n".join(f"- {item}" for item in shown))
                if len(changes) > len(shown):
                    lines.append(f"See the comparison for {len(changes) - len(shown)} more.")
    return "\n\n".join([*lines, END])


def latest_review(issues):
    page = 1
    while True:
        batch = api(f"{issues}?state=all&labels=upstream&sort=created&direction=desc&per_page=100&page={page}")
        for issue in batch:
            if ("pull_request" not in issue and issue["user"]["login"] == "github-actions[bot]"
                    and MARKER.match(issue["body"] or "")):
                return issue
        if len(batch) < 100:
            return None
        page += 1


def monitor(config, target=None):
    repo, branch, base = (config[k] for k in ("repository", "branch", "reviewed_commit"))
    if not re.fullmatch(r"[\w.-]+/[\w.-]+", repo) or not re.fullmatch(SHA, base):
        raise ValueError("Expected an owner/repository and a full reviewed commit SHA.")
    head = api(f"repos/{repo}/git/ref/heads/{quote(branch, safe='/')}")["object"]["sha"]
    if not re.fullmatch(SHA, head):
        raise ValueError("Invalid upstream branch SHA.")
    print(f"{repo} {branch}: reviewed {base}, current {head}")
    issues = f"repos/{target}/issues"
    issue = latest_review(issues) if target else None
    if issue:
        path = f"{issues}/{issue['number']}"
        old_base, old_head = MARKER.match(issue["body"]).groups()
    if head == base:
        if issue and issue["state"] == "open":
            api(path, "PATCH", state="closed", state_reason="completed")
        print("No pending changes.")
        return
    if issue and (old_base, old_head) == (base, head):
        print("This revision has already been reported.")
        return

    comparison = api(f"repos/{repo}/compare/{base}...{head}")
    summary = report(repo, base, head, comparison)
    if not target:
        print(summary + "\n\n" + CHECKLIST)
    elif not issue or issue["state"] == "closed":
        created = api(issues, "POST", title=TITLE, labels=["upstream"],
                      body=summary + "\n\n" + CHECKLIST)
        print(f"Opened review #{created['number']}.")
    else:
        _, marker, notes = issue["body"].partition(END)
        if not marker:
            raise ValueError("Review marker missing. Preserve the issue notes and repair the marker.")
        if old_head != head:
            link = f"https://github.com/{repo}/compare/{old_head}...{head}"
            message = f"New upstream revision `{head[:8]}`. [Changes since the previous alert]({link})."
            # A retry after a failed issue edit may already have sent this comment.
            comments = path + "/comments"
            latest = api(f"{comments}?per_page=1&page={issue['comments']}") if issue["comments"] else []
            if not any(c["user"]["login"] == "github-actions[bot]" and c["body"] == message for c in latest):
                api(comments, "POST", body=message)
        api(path, "PATCH", body=summary + notes)
        print(f"Updated review #{issue['number']}.")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--publish", action="store_true", help="Maintain the GitHub review issue.")
    args = parser.parse_args()
    monitor(json.loads(CONFIG.read_text(encoding="utf-8")),
            os.environ["GITHUB_REPOSITORY"] if args.publish else None)
