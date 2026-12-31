"""Check the Drift live session once or for a continuous 24 hours."""
import argparse
import datetime
import hashlib
import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import time


def read(*args, timeout=15):
    return subprocess.check_output(args, text=True, timeout=timeout).strip()


def timestamp():
    return datetime.datetime.now(datetime.timezone.utc).isoformat(timespec="seconds")


def require(ok, message):
    if not ok:
        raise RuntimeError(message)


def check():
    boot = Path("/proc/sys/kernel/random/boot_id").read_text().strip()
    readings = {"boot": boot}
    for scope in ([], ["--user"]):
        units = read("systemctl", *scope, "--failed", "--plain", "--no-pager", "--no-legend")
        require(not units, "Failed units " + units)
    for scope, unit in (([], "nftables"), (["--user"], "niri"),
                        (["--user"], "myos-drift-shell")):
        # systemctl is-active can return success for any one of several units.
        require(read("systemctl", *scope, "is-active", unit) == "active", unit)
        identity = read("systemctl", *scope, "show", unit, "-p", "InvocationID", "--value")
        require(len(identity) == 32, "Missing service identity for " + unit)
        readings[unit] = identity
    require(read("niri", "msg", "workspaces"), "Compositor did not respond")
    require(Path("/usr/lib/modules", os.uname().release, "modules.dep").is_file(),
            "Kernel modules missing")
    return readings


def module_digest(pipeline):
    cmd = 'tar -C /usr/lib/modules -cf - "$(uname -r)" | ' + pipeline + "sha256sum"
    return read("/usr/bin/bash", "-eo", "pipefail", "-c", cmd, timeout=240).split()[0]


def memory():
    values = {}
    for line in Path("/proc/meminfo").read_text().splitlines():
        key, rest = line.split(":", 1)
        values[key] = int(rest.split()[0])
    return (values["MemTotal"] - values["MemAvailable"]) // 1024


def run(long_test):
    require(os.geteuid() != 0, "Run as your normal desktop user")
    runtime = os.environ.get("XDG_RUNTIME_DIR")
    require(runtime and Path(runtime).is_dir(), "Start inside Drift")
    selector = Path("/usr/bin/myos-lz4")
    require(selector.is_file(), "Missing CPU selector")
    with tempfile.TemporaryDirectory(dir=runtime, prefix="drift-check-") as tools:
        # Limit command selection to this test process and its children.
        (Path(tools) / "lz4").symlink_to(selector)
        os.environ["PATH"] = tools + ":/usr/bin"
        require(Path(shutil.which("lz4")).samefile(selector), "Incorrect LZ4 route")
        initial = check()
        reference = module_digest("")
        print("Reference", reference, flush=True)
        started = timestamp()
        start = time.monotonic()
        logfile = Path(runtime) / f"drift-soak-{time.time_ns()}.jsonl"
        count = 97 if long_test else 1
        peak = 0
        loads = 0
        with logfile.open("x") as f:
            for i in range(count):
                if i:
                    time.sleep(max(0, last + 900 - time.monotonic()))
                last = time.monotonic()
                if long_test and i == count - 1:
                    time.sleep(max(0, start + 86400 - time.monotonic()))
                print(f"Checking {i+1} of {count}", timestamp(), flush=True)
                require(check() == initial, "Boot or service changed")
                activity = i < 96
                if activity:
                    for pipe in ("lz4 -1 -T2 -c | lz4 -dc | ",
                                 "zstd -q -T2 -c | zstd -q -dc | "):
                        require(module_digest(pipe) == reference, "Archive mismatch " + pipe)
                    loads += 1
                require(check() == initial, "Boot or service changed after load")
                used = memory()
                peak = max(peak, used)
                elapsed = time.monotonic() - start
                row = dict(n=i+1, utc=timestamp(), elapsed=elapsed, loads=loads,
                           reference=reference, used_mib=used, **initial)
                f.write(json.dumps(row) + "\n")
                f.flush()
                print(f"OK {i+1:03d}   loads {loads:03d}   seconds {elapsed:.1f}   MiB {used}",
                      flush=True)
        if long_test:
            require(elapsed >= 86400 and loads == 96, "Incomplete run")
        print("DRIFT SOAK COMPLETE" if long_test else "DRIFT CHECK COMPLETE")
        print("Started", started, "ended", timestamp())
        print("Boot", initial["boot"])
        print("Niri", initial["niri"])
        print("Shell", initial["myos-drift-shell"])
        print("Firewall", initial["nftables"])
        print("Digest", reference)
        print("Samples", count, "loads", loads, "elapsed seconds", int(elapsed))
        print("Highest sampled memory in MiB", peak)
        print("Log", logfile)
        print("Log SHA256", hashlib.sha256(logfile.read_bytes()).hexdigest())


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--day", action="store_true", help="97 checks and 96 loads over 24 hours")
    args = parser.parse_args()
    run(args.day)
