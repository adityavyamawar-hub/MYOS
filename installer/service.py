"""One-shot live installer broker. No network, command strings or arbitrary paths."""
import json
import os
from pathlib import Path
import socket
import struct
import subprocess as sp
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
from policy import account, eligible, LANGUAGES, KEYS, ZONES, SOCKET


def disks():
    raw = sp.check_output(["lsblk", "-Jb", "-o",
        "NAME,TYPE,MODEL,TRAN,SERIAL,SIZE,RO,RM,FSTYPE,PTTYPE,MOUNTPOINTS,DISK-SEQ"])
    return [d for d in json.loads(raw)["blockdevices"] if eligible(d)]


def serve(conn):
    def send(**data):
        try:
            conn.sendall(json.dumps(data).encode() + b"\n")
        except OSError:
            pass  # Do not interrupt a confirmed install if the display closes.

    def reject(message):
        send(error=message)
        return False

    _, uid, _ = struct.unpack("3i", conn.getsockopt(socket.SOL_SOCKET, socket.SO_PEERCRED, 12))
    if uid != 1000:
        return False
    options = disks()
    send(disks=options)
    line = conn.makefile("rb").readline(8193)
    if not line or len(line) > 8192:
        return False
    request = json.loads(line)
    del line
    if not isinstance(request, dict) or not all(isinstance(v, str) for v in request.values()):
        return reject("Invalid setup data.")
    user, full, host, password, lang, zone, key, confirm = (
        request.pop(k) for k in ("user","full","host","password","lang","zone","key","confirm"))
    error = account(user, full, host, password)
    if error or lang not in LANGUAGES or zone not in ZONES or key not in KEYS:
        return reject(error or "Review the regional settings.")
    current = disks()
    matches = [d for d in options if d in current and confirm == "INSTALL " + d["name"]
               and request.get("sequence") == str(d["disk-seq"])]
    if len(matches) != 1:
        return reject("The selected disk changed. Restart the installer.")
    d = matches[0]
    cmd = ["/usr/lib/myos-drift/vm-install", "--guided", d["name"], str(d["disk-seq"]),
           user, full, host, lang, zone, key]
    with sp.Popen(cmd, stdin=sp.PIPE, stdout=sp.PIPE, stderr=sp.STDOUT) as proc:
        proc.stdin.write((user + ":" + password + "\n").encode())
        proc.stdin.close()
        del password
        last_step = "Starting setup"
        for raw in proc.stdout:
            # Never forward raw PAM messages or personal data to the journal.
            if raw.startswith(b"STEP "):
                _, value, title = raw.decode().rstrip().split(" ", 2)
                last_step = title
                send(progress=int(value), title=title)
                print("Step", value, title, flush=True)
            elif raw.startswith((b"Stopped:", b"Failed at line ")):
                print(raw.decode(errors="replace").strip(), flush=True)
        code = proc.wait()
    if code:
        send(error=f"Stopped during “{last_step}”. Do not boot a partial installation.")
    else:
        send(done=True)
    return True


if __name__ == "__main__":
    if (os.getuid() != 0 or not Path("/sys/firmware/efi").is_dir()
        or "myos.setup=1" not in Path("/proc/cmdline").read_text().split()
        or Path("/sys/class/dmi/id/product_name").read_text().strip() != "VirtualBox"
        or sp.check_output(["findmnt","-no","FSTYPE","-M","/run/archiso/airootfs"]).strip() != b"squashfs"):
        sys.exit("Requires the VirtualBox EFI installer.")
    with socket.socket(socket.AF_UNIX) as server:
        server.bind(SOCKET)
        os.chown(SOCKET, 0, 1000)
        os.chmod(SOCKET, 0o660)
        server.listen(1)
        while True:
            with server.accept()[0] as client:
                try:
                    if serve(client):
                        break
                except (KeyError, TypeError, ValueError, ConnectionError):
                    continue
