"""Nonprivileged tests. All filesystem writes stay inside a temporary directory."""
import contextlib
import runpy
import tempfile
import unittest
from pathlib import Path
from types import SimpleNamespace
from unittest.mock import patch

SCRIPT = Path(__file__).resolve().parents[1] / "drift-snapshot"


class Policy(unittest.TestCase):
    def setUp(self):
        stack = contextlib.ExitStack()
        self.addCleanup(stack.close)
        self.top = Path(stack.enter_context(tempfile.TemporaryDirectory()))
        self.esp = self.top / "esp"
        self.hist = self.top / "@snapshots"
        self.hist.mkdir()
        (self.esp / "loader/entries").mkdir(parents=True)
        self.conf = self.esp / "loader/loader.conf"
        self.conf.write_text("timeout 5\ndefault myos.conf\neditor no\n")
        self.impl = runpy.run_path(str(SCRIPT))["installed"].__globals__
        stack.enter_context(patch.dict(self.impl, ESP=self.esp, HISTORY=self.hist,
                                        ROOT=self.top, layout=lambda: ("uuid", "@"),
                                        temporary_mount=lambda *args: contextlib.nullcontext(self.top)))
        stack.enter_context(patch("os.sync"))

    def test_failed_boot_write_keeps_prior_image_without_temp_file(self):
        path = self.esp / "initramfs-linux.img"
        path.write_bytes(b"last good")
        expected = set(self.esp.iterdir())
        for operation in ("os.fsync", "os.replace"):
            with self.subTest(operation=operation):
                with patch(operation, side_effect=OSError("simulated I/O failure")):
                    with self.assertRaisesRegex(OSError, "simulated"):
                        self.impl["atomic"](path, b"incomplete")
                self.assertEqual(path.read_bytes(), b"last good")
                self.assertEqual(set(self.esp.iterdir()), expected)

    def test_skip_unrecognized_esp_contents_but_remove_stale_slots(self):
        keep = self.esp / ("drift-" + "1" * 24)
        active = self.esp / ("drift-" + "2" * 24)
        stale = self.esp / ("drift-" + "3" * 24)
        for slot in (keep, active, stale):
            slot.mkdir()
            for file in self.impl["FILES"]:
                (slot / file).write_bytes(b"image")
        (keep / "foreign").write_text("unrelated")
        (self.esp / "loader/entries/myos.conf").write_text(
            f"linux /{active.name}/vmlinuz-linux\n")
        self.impl["cleanup"](self.top, "@")
        self.assertFalse(stale.exists())
        self.assertEqual((keep / "foreign").read_text(), "unrelated")
        for slot in (keep, active):
            for file in self.impl["FILES"]:
                self.assertEqual((slot / file).read_bytes(), b"image")

    def test_default_and_timeout(self):
        for previous in (True, False):
            self.impl["select_default"](self.esp, previous)
            name = "myos-previous" if previous else "myos"
            self.assertEqual(self.conf.read_text(), f"timeout 5\ndefault {name}.conf\neditor no\n")

    def test_ambiguous_loader_config(self):
        self.conf.write_text("default a\ndefault b\n")
        with self.assertRaisesRegex(RuntimeError, "one loader default"):
            self.impl["select_default"](self.esp, True)
        self.assertEqual(self.conf.read_text(), "default a\ndefault b\n")

    def test_incomplete_post_blocks_next_update(self):
        pending = self.hist / "pending"
        pending.write_text("1234567890123456789 @")
        self.impl["select_default"](self.esp, True)
        def mismatched():
            raise RuntimeError("bad kernel")
        self.impl["archive_current"] = mismatched
        with self.assertRaisesRegex(RuntimeError, "bad kernel"):
            self.impl["installed"]("post")
        with self.assertRaisesRegex(RuntimeError, "unfinished update"):
            self.impl["installed"]("pre")
        self.assertTrue(pending.exists())
        self.assertIn("default myos-previous.conf", self.conf.read_text())

    def boot_fixture(self):
        (self.top / "var/lib").mkdir(parents=True)
        modules = self.top / "usr/lib/modules/test-release"
        modules.mkdir(parents=True)
        (modules / "modules.dep").touch()
        (modules / "vmlinuz").write_bytes(b"test kernel")
        (self.esp / "vmlinuz-linux").write_bytes(b"test kernel")
        (self.esp / "initramfs-linux.img").write_bytes(b"initrd")
        self.impl.update(run=lambda *args: "init usr/lib/modules/test-release/driver",
                         prepare_rescue=lambda *args: None, publish=lambda *args: None)

    def test_restore_cpu_images_and_legacy_manifest(self):
        self.boot_fixture()
        self.impl["archive_current"]()
        for name in self.impl["UCODE"]:
            (self.esp / name).write_text("first " + name)
        restore = self.impl["restore"]
        restore(self.esp, self.top, "@", self.top, self.hist)
        for name in self.impl["UCODE"]:
            self.assertEqual((self.esp / name).read_text(), "first " + name)
        self.impl["archive_current"]()
        for name in self.impl["UCODE"]:
            (self.esp / name).write_text("new")
        restore(self.esp, self.top, "@", self.top, self.hist)
        for name in self.impl["UCODE"]:
            self.assertEqual((self.esp / name).read_text(), "first " + name)

    def test_bad_cpu_image_stops_before_esp_write(self):
        self.boot_fixture()
        name = self.impl["UCODE"][0]
        (self.esp / name).write_text("original")
        self.impl["archive_current"]()
        (self.top / self.impl["ARCHIVE"] / name).write_text("invalid")
        (self.esp / "vmlinuz-linux").write_text("new")
        with self.assertRaisesRegex(RuntimeError, "bad archived"):
            self.impl["restore"](self.esp, self.top, "@", self.top, self.hist)
        self.assertEqual((self.esp / "vmlinuz-linux").read_text(), "new")

    def test_space_guards(self):
        archive = self.top / self.impl["ARCHIVE"]
        archive.mkdir(parents=True)
        for item in self.impl["FILES"]:
            (archive / item).write_bytes(b"fixture")
        for esp, root, reason in [(255, 900, "ESP"), (256, 767, "Btrfs")]:
            with patch("shutil.disk_usage", side_effect=[
                    SimpleNamespace(free=n * 1024**2) for n in (esp, root)]):
                with self.assertRaisesRegex(RuntimeError, reason):
                    self.impl["space"](self.esp, self.top, 3)

    def test_prune_only_owned_and_unchanged(self):
        for i in range(6):
            path = self.hist / (str(10**18 + i) + "-pre")
            path.mkdir()
            if i:
                (self.hist / ("owned-" + path.name)).write_text("changed" if i == 1 else "ours")
        removed = []
        self.impl.update(readonly=lambda p: True, stamp=lambda p: "ours",
                         run=lambda *args: removed.append(args))
        self.impl["cleanup"](self.top, "@")
        self.assertEqual(removed, [("btrfs", "subvolume", "delete",
                                    self.hist / "1000000000000000002-pre")])


if __name__ == "__main__":
    unittest.main(verbosity=2)
