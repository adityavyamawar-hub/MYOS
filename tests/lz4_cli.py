"""Check the optional MyOS CLI against the installed Arch LZ4 in a test VM."""

import os
from pathlib import Path
import random
import shutil
import subprocess
import tempfile
import unittest


STOCK = "/usr/bin/lz4"
SELECTOR = "/usr/bin/myos-lz4"
BIN = "/usr/lib/myos-drift/lz4-bin"
FAST = BIN + "/lz4"


def run(exe, *flags, data=b"", **kwargs):
    return subprocess.run(
        [exe, *flags], input=data, capture_output=True, timeout=30, **kwargs
    )


def files():
    yield b""
    yield b"1"
    yield bytes(range(255))
    yield bytes(65536)
    yield b"Drift\n" * 10923
    yield random.Random(42).randbytes(131073)
    # Cross the default 4 MiB frame block boundary with mixed data.
    yield b"Drift\n" * 675000 + random.Random(7).randbytes(200000)


class Lz4Test(unittest.TestCase):
    def test_path(self):
        self.assertTrue(os.path.samefile(FAST, SELECTOR))
        self.assertFalse(os.path.samefile(FAST, STOCK))
        self.assertEqual(os.listdir(BIN), ["lz4"])
        env = dict(os.environ, PATH=BIN + ":/usr/bin")
        self.assertEqual(shutil.which("lz4", path=env["PATH"]), FAST)
        frame = run("lz4", "-c", data=b"profile", env=env, check=True).stdout
        self.assertEqual(run(STOCK, "-dc", data=frame, check=True).stdout, b"profile")
        self.assertEqual(shutil.which("lz4", path="/usr/bin"), STOCK)

    def test_frames(self):
        for data in files():
            for options in (("-1", "-T2"), ("-9",), ("-BD", "-B4", "-BX")):
                with self.subTest(size=len(data), options=options):
                    frame = run(FAST, *options, "-c", data=data, check=True).stdout
                    self.assertEqual(frame, run(STOCK, *options, "-c", data=data, check=True).stdout)
                    for decoder in (FAST, STOCK):
                        self.assertEqual(run(decoder, "-dc", data=frame, check=True).stdout, data)
                    for bad in (frame[:-1], frame[:-1] + bytes([frame[-1] ^ 1])):
                        self.assertGreater(run(FAST, "-dc", data=bad).returncode, 0)

    def test_multiple_frames(self):
        frame = run(STOCK, "-c", data=b"one", check=True).stdout
        frame += run(FAST, "-c", data=b"two", check=True).stdout
        self.assertEqual(run(FAST, "-dc", data=frame, check=True).stdout, b"onetwo")

    def test_files(self):
        with tempfile.TemporaryDirectory() as work:
            path = Path(work, "two words Δ")
            path.write_bytes(b"test" * 100000)
            frame = Path(str(path) + ".lz4")
            run(FAST, "--content-size", path, frame, check=True)
            run(STOCK, "-t", frame, check=True)
            self.assertEqual(run(FAST, "-dc", frame, check=True).stdout, path.read_bytes())
            # Refused overwrite must leave both files untouched.
            before = frame.read_bytes()
            self.assertGreater(run(FAST, path, frame).returncode, 0)
            self.assertEqual(path.read_bytes(), b"test" * 100000)
            self.assertEqual(frame.read_bytes(), before)


if __name__ == "__main__":
    unittest.main(verbosity=2)
