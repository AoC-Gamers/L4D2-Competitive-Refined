"""Pinned AlliedModders archives shared by setup and offline packaging."""

import hashlib
import subprocess
import tempfile
from dataclasses import dataclass
from pathlib import Path


@dataclass(frozen=True)
class Release:
    name: str
    version: str
    archive: Path
    digest: str
    url: str

    def verified(self, path):
        if path.is_symlink() or not path.is_file():
            return False
        checksum = hashlib.sha256()
        with path.open("rb") as stream:
            for chunk in iter(lambda: stream.read(1024 * 1024), b""):
                checksum.update(chunk)
        return checksum.hexdigest() == self.digest

    def fetch(self):
        if self.verified(self.archive):
            print(f"Using verified archive {self.archive}")
            return
        self.archive.parent.mkdir(parents=True, exist_ok=True)
        with tempfile.TemporaryDirectory(dir=self.archive.parent) as tmp:
            download = Path(tmp) / self.archive.name
            print(f"Downloading {self.url}", flush=True)
            subprocess.run([
                "curl", "--fail", "--silent", "--show-error", "--location",
                "--proto", "=https", "--retry", "3", "--connect-timeout", "15",
                "--max-time", "180", "--output", str(download), self.url
            ], check=True)
            if not self.verified(download):
                raise ValueError(f"{self.name} SHA-256 mismatch. Check the pinned release.")
            download.replace(self.archive)


def release(config, platform, key):
    name, repo, prefix = {
        "SM": ("sourcemod", "sourcemod", "sourcemod"),
        "MMS": ("metamod", "metamod-source", "mmsource"),
    }[key]
    system, extension = {"win": ("windows", "zip"), "linux": ("linux", "tar.gz")}[platform]
    version = config[key + "_VERSION"]
    series, build = version.rsplit(".", 1)
    archive = Path(f"deps/{name}-{version}-{platform}/source.{extension}")
    url = (f"https://github.com/alliedmodders/{repo}/releases/download/{version}/"
           f"{prefix}-{series}-git{build}-{system}.{extension}")
    return Release(name, version, archive, config[f"{key}_SHA256_{system.upper()}"].lower(), url)
