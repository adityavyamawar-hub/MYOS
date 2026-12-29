"""Isolated tests for the live installer's input checks. No disk operations."""
from pathlib import Path
from unittest import TestCase, main
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "installer"))
import policy


class Installer(TestCase):
    def setUp(self):
        self.vdi = dict(name="sda", type="disk", tran="sata", model="VBOX HARDDISK",
                        serial="vdi", rm=False, ro=False, size=16 * 2**30, mountpoints=[None],
                        fstype=None, pttype=None)
        self.vdi["disk-seq"] = 4

    def test_candidates(self):
        for name in ("sda", "sdb"):
            self.assertTrue(policy.eligible(dict(self.vdi, name=name)))

    def test_unsafe_targets(self):
        for change in (dict(name="sda1"), dict(name="nvme0n1"), dict(model="SATA SSD"),
                       dict(rm=True), dict(ro=True), dict(tran="usb"), dict(size=15*2**30),
                       dict(size=33*2**30), dict(mountpoints=["/"]), dict(fstype="ext4"),
                       dict(pttype="gpt"), dict(serial=""), dict(children=[{}]), {"disk-seq":None}):
            with self.subTest(change=change):
                self.assertFalse(policy.eligible({**self.vdi, **change}))

    def test_fields(self):
        # Generated non-credential strings for syntax validation only.
        chars = "x" * 12
        self.assertFalse(policy.account("drift", "Example", "northpoint", chars))
        for field, bad in (("user", "root"), ("user","../user"), ("hostname","bad/host"),
                           ("hostname","localhost"), ("full","two:fields"), ("full","a\nb"),
                           ("secret",""), ("secret","x"*9), ("secret",chars+"\n")):
            inputs = dict(user="drift", full="Example", hostname="myos", secret=chars)
            inputs[field] = bad
            self.assertTrue(policy.account(**inputs))


if __name__ == "__main__":
    main()
