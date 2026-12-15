"""Binary checks shared by conventional builds, overrides and the ZIP verifier."""

import re
import subprocess
import sys

WINDOWS = sys.platform == "win32"


def verify(binary, kind, *, exports=()):
    if binary.is_symlink() or not binary.is_file():
        raise ValueError(f"Missing or linked build output: {binary}")
    if kind == "plugins" or binary.suffix.lower() == ".smx":
        data = binary.read_bytes()
        if binary.suffix != ".smx" or len(data) < 24 or data[:4] != b"FFPS" or int.from_bytes(data[7:11], "little") != len(data):
            raise ValueError(f"Invalid SMX: {binary}")
        return
    if binary.suffix != (".dll" if WINDOWS else ".so"):
        raise ValueError(f"Wrong platform suffix: {binary}")
    if WINDOWS:
        tool = ["dumpbin", "/headers", "/exports"]
        machine = "14C machine (x86)"
    else:
        tool = ["objdump", "-f", "-T"]
        machine = "file format elf32-i386"
    report = subprocess.check_output(tool + [binary], text=True, errors="replace")
    if machine not in report:
        raise ValueError(f"Expected an x86 library: {binary.name}")
    required = {"extensions": ["GetSMExtAPI"], "helper": []}.get(kind, ["CreateInterface"])
    for symbol in [*required, *exports]:
        if not any("*UND*" not in line and re.search(r"\b" + symbol + r"$", line.rstrip())
                   for line in report.splitlines()):
            raise ValueError(f"{binary.name} does not export {symbol}")
