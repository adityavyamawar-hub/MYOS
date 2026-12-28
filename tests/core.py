"""Run as an unprivileged user in a Drift graphical session."""
import json
from pathlib import Path
import subprocess as sp


def state(tool, page):
    output = sp.check_output([tool, "state", page], timeout=30)
    return json.loads(output)


for page in ("devices", "power", "appearance"):
    assert state("drift-core", page) == state("drift-control", page), page
    print(page, "matches")

for action in ("enable", "suspend", "undo"):
    result = sp.run(["drift-core", action], capture_output=True, timeout=5)
    assert result.returncode == 1 and not result.stdout, action

payload = Path("/usr/bin/drift-core").read_bytes()
for encoder, decoder in (("lz4", "myos-lz4"), ("myos-lz4", "lz4")):
    coded = sp.check_output([encoder, "-c"], input=payload)
    assert sp.check_output([decoder, "-dc"], input=coded) == payload
    assert sp.run([decoder, "-dc"], input=coded[:-1], capture_output=True).returncode != 0
    print(encoder, "to", decoder, "round trip and truncation OK")
