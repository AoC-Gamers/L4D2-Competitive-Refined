"""Exercise the monitor without network access or real issue writes."""

from contextlib import redirect_stdout
from io import StringIO
import unittest
from unittest.mock import patch

from scripts.ci import upstream


BASE, FIRST, SECOND = ("1" * 40, "2" * 40, "3" * 40)
BOT = {"login": "github-actions[bot]"}
TARGET = "owner/refined"
ISSUES = "repos/owner/refined/issues"


class MonitorTests(unittest.TestCase):
    def setUp(self):
        self.config = dict(repository="original/rework", branch="master", reviewed_commit=BASE)
        self.diff = dict(status="ahead", total_commits=1,
                         files=[dict(filename="cfg/cfgogl/zonemod/shared.cfg", status="modified")])
        self.head = FIRST
        self.issues = []
        self.comments = []
        self.writes = []
        self.fail_patch = False
        mock = patch.object(upstream, "api", side_effect=self.request)
        mock.start()
        self.addCleanup(mock.stop)

    def request(self, path, method="GET", **fields):
        if method == "GET":
            if path == "repos/original/rework/git/ref/heads/master":
                return {"object": {"sha": self.head}}
            if path == f"repos/original/rework/compare/{self.config['reviewed_commit']}...{self.head}":
                return self.diff
            if path.startswith(ISSUES + "?state=all&labels=upstream"):
                return self.issues
            if path.startswith(ISSUES + "/7/comments?"):
                return self.comments[-1:]
            self.fail(path)
        if self.fail_patch and method == "PATCH":
            raise RuntimeError("Edit failed")
        self.writes.append((method, path))
        if method == "POST" and path == ISSUES:
            self.assertEqual(fields["labels"], ["upstream"])
            issue = dict(number=7, user=BOT, state="open", comments=0, **fields)
            self.issues.insert(0, issue)
            return issue
        if method == "POST" and path == ISSUES + "/7/comments":
            self.comments.append(dict(user=BOT, **fields))
            self.issues[0]["comments"] += 1
        elif method == "PATCH" and path == ISSUES + "/7":
            self.issues[0].update(fields)
        else:
            self.fail((method, path))

    def check_monitor(self, target=TARGET):
        self.writes.clear()
        output = StringIO()
        with redirect_stdout(output):
            upstream.monitor(self.config, target)
        return output.getvalue()

    def test_create_repeat_update_partial_review_and_close(self):
        self.check_monitor()
        self.assertEqual(self.writes, [("POST", ISSUES)])
        issue = self.issues[0]
        issue["body"] = issue["body"].replace("[ ] Review", "[x] Review") + "\nManual notes"
        self.check_monitor()
        self.assertEqual(self.writes, [])
        self.head = SECOND
        self.check_monitor()
        self.assertEqual(len(self.issues), 1)
        self.assertIn(f"{FIRST}...{SECOND}", self.comments[0]["body"])
        self.assertIn("[x] Review", issue["body"])
        self.assertTrue(issue["body"].endswith("Manual notes"))
        self.config["reviewed_commit"] = FIRST
        self.check_monitor()
        self.assertEqual(self.writes, [("PATCH", ISSUES + "/7")])
        self.assertIn(f"{FIRST}...{SECOND}", issue["body"])
        self.config["reviewed_commit"] = SECOND
        self.check_monitor()
        self.assertEqual(issue["state"], "closed")
        self.check_monitor()
        self.assertEqual(self.writes, [])
        self.assertEqual(len(self.comments), 1)

    def test_no_change_or_preview_writes(self):
        self.assertIn("Competitive profiles", self.check_monitor(None))
        self.head = BASE
        self.assertIn("No pending changes", self.check_monitor())
        self.assertFalse(self.issues)

    def test_ignore_human_issues_and_pull_requests(self):
        body = upstream.report("original/rework", BASE, FIRST, self.diff)
        self.issues = [dict(user={"login": "user"}, body=body),
                       dict(user=BOT, body=body, pull_request={})]
        self.check_monitor()
        self.assertEqual(self.writes, [("POST", ISSUES)])
        self.issues[0]["state"] = "closed"
        self.check_monitor()
        self.assertEqual(self.writes, [])

    def test_retry_after_comment_does_not_repeat_it(self):
        self.check_monitor()
        self.head = SECOND
        self.fail_patch = True
        with self.assertRaises(RuntimeError):
            self.check_monitor()
        self.fail_patch = False
        self.check_monitor()
        self.assertEqual(len(self.comments), 1)
        self.assertIn(SECOND, self.issues[0]["body"])

    def test_divergence_limit_and_untrusted_filenames(self):
        self.diff.update(status="diverged", files=[dict(filename="@team/`<img>\nname",
                        previous_filename="old", status="renamed")] * 300)
        body = self.check_monitor(None)
        self.assertIn("History changed", body)
        self.assertIn("incomplete", body)
        self.assertIn("Other files (300)", body)
        self.assertIn("`old` →", body)
        self.assertNotIn("@team", body)
        self.assertNotIn("<img>", body)
        self.assertLess(len(body), 65536)

    def test_classification(self):
        cases = {
            "addons/sourcemod/scripting/a.sp": "Plugin sources",
            "addons/sourcemod/scripting/include/a.inc": "Libraries",
            "addons/sourcemod/gamedata/a.txt": "Gamedata",
            "addons/sourcemod/plugins/a.smx": "Compiled plugins",
            "addons/sourcemod/extensions/a.ext.so": "Native binaries",
            "addons/tickrate_enabler.dll": "Native binaries",
            "addons/sourcemod/translations/es/a.txt": "Translations",
            "cfg/stripper/maps/a.cfg": "Stripper",
            "cfg/cfgogl/a/a.cfg": "Competitive profiles",
            "scripts/vscripts/a.nut": "VScripts",
            "cfg/sharedplugins.cfg": "Shared settings",
            "unknown": "Other files",
        }
        for path, category in cases.items():
            with self.subTest(path=path):
                self.assertTrue(upstream.classify(path)[1].startswith(category))
