"""Exercise the channel publisher offline with two tiny server ZIPs."""
import hashlib
import json
import os
from pathlib import Path
import shutil
import subprocess
from tempfile import TemporaryDirectory
import unittest
from zipfile import ZipFile


@unittest.skipUnless(all(shutil.which(x) for x in ("bash", "jq", "unzip", "sha256sum"))
                     and os.name == "posix", "Requires the Linux publishing tools")
class ReleaseTests(unittest.TestCase):
    def setUp(self):
        tmp = TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)
        self.artifacts = []
        for index, (platform, tag) in enumerate((("linux", "linux"), ("windows", "win"))):
            path = self.root / f"{index}.zip"
            with ZipFile(path, "w") as archive:
                archive.writestr("manifest.json", json.dumps({
                    "source": {"commit": "abc"}, "platform": platform, "architecture": "x86"}))
            self.artifacts.append({"id": index, "name": f"l4d2cr-{tag}-dev.zip", "expired": False,
                                   "digest": "sha256:" + hashlib.sha256(path.read_bytes()).hexdigest()})
        gh = self.root / "gh"
        gh.write_text("""#!/bin/bash
set -eu
case "$1 $2" in
  'api repos/demo/repo/actions/runs/10/artifacts') cat "$FIXTURE/list" ;;
  'api repos/demo/repo/actions/artifacts/'*/zip) cat "$FIXTURE/$(basename "$(dirname "$2")").zip" ;;
  'api repos/demo/repo/git/ref/heads/'*) echo "$TIP" ;;
  'release view') test "$EXISTS" = yes ;;
  'release create'|'release upload') sha256sum -c SHA256SUMS && echo "$*" >> "$FIXTURE/writes" ;;
  'release edit'|'api --method') echo "$*" >> "$FIXTURE/writes" ;;
  *) exit 2 ;;
esac
""")
        gh.chmod(0o755)

    def publish(self, branch, tip="abc", sha="abc", exists="no", success=True):
        (self.root / "list").write_text(json.dumps({"artifacts": self.artifacts}))
        writes = self.root / "writes"
        writes.write_text("")
        env = dict(os.environ, PATH=str(self.root) + os.pathsep + os.environ["PATH"],
                   FIXTURE=str(self.root), TIP=tip, EXISTS=exists, GITHUB_SHA=sha,
                   GITHUB_REF="refs/heads/" + branch, GITHUB_REPOSITORY="demo/repo",
                   GITHUB_RUN_ID="10", GITHUB_SERVER_URL="https://example.org")
        script = Path(__file__).resolve().parents[1] / "scripts/ci/publish.sh"
        result = subprocess.run(["bash", script], env=env, capture_output=True, text=True)
        self.assertEqual(result.returncode == 0, success, result.stderr)
        return writes.read_text()

    def test_create_and_update(self):
        for branch, tag, suffix, pre, latest in (("main", "latest", "latest", "false", "true"),
                                                  ("develop", "develop", "dev", "true", "false")):
            create = self.publish(branch)
            self.assertIn(f"release create channel/{tag}", create)
            self.assertIn(f"--prerelease={pre} --latest={latest}", create)
            self.assertIn(f"l4d2cr-linux-{suffix}.zip l4d2cr-win-{suffix}.zip SHA256SUMS", create)
            update = self.publish(branch, exists="yes")
            self.assertIn(f"release upload channel/{tag}", update)
            self.assertIn(f"git/refs/tags/channel/{tag} -f sha=abc", update)
            self.assertIn(f"release edit channel/{tag}", update)

    def test_reject_invalid_inputs_before_writes(self):
        self.assertEqual(self.publish("feature", success=False), "")
        self.assertEqual(self.publish("main", tip="newer"), "")
        self.assertEqual(self.publish("main", sha="wrong", success=False), "")
        self.artifacts[1]["digest"] = "sha256:" + "0" * 64
        self.assertEqual(self.publish("main", success=False), "")
        self.artifacts.pop()
        self.assertEqual(self.publish("main", success=False), "")
