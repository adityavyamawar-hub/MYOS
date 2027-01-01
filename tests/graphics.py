"""Run with python tests/graphics.py. No seat or graphics device needed."""
from pathlib import Path
import os
import runpy
import unittest
import tempfile
from unittest.mock import Mock, patch

src = Path(__file__).resolve().parents[1]
with patch.dict(os.environ, XDG_RUNTIME_DIR="/nonexistent", NOTIFY_SOCKET="@test"):
    module = runpy.run_path(str(src / "live-graphics"))
main = module["main"]
start = module["start"]
mode = module["requested_mode"]


class Graphics(unittest.TestCase):
    def test_policy(self):
        self.assertEqual(mode("myos.login=1 myos.graphics=auto".split(), "software"), "auto")
        self.assertEqual(mode("myos.login=1 myos.graphics=software".split(), "auto"), "software")
        self.assertEqual(mode("myos.graphics=software nomodeset".split(), "software"), "software")
        self.assertEqual(mode([], None), "software")
        self.assertEqual(mode([], "auto"), "auto")

    def test_adapter(self):
        check = module["virtual_display_without_renderer"]
        with tempfile.TemporaryDirectory() as folder:
            drm = Path(folder)
            self.assertFalse(check(drm))
            driver = drm / "card0/device/driver"
            driver.parent.mkdir(parents=True)
            self.assertFalse(check(drm))
            for name in ("vmwgfx", "i915", "amdgpu", "vboxvideo", "bochs", "bochs-drm"):
                (drm / name).mkdir()
                driver.unlink(missing_ok=True)
                driver.symlink_to(drm / name)
                self.assertEqual(check(drm), name in {"vboxvideo", "bochs", "bochs-drm"})
            (drm / "renderD128").mkdir()
            self.assertFalse(check(drm))
            (drm / "renderD128").rmdir()
            (drm / "card1").mkdir()
            self.assertFalse(check(drm))

    def test_vmsvga(self):
        check = module["virtual_display_without_renderer"]
        with tempfile.TemporaryDirectory() as folder:
            drm = Path(folder)
            model = drm / "product_name"
            model.write_text("VirtualBox\n")
            device = drm / "card0/device"
            device.mkdir(parents=True)
            (drm / "vmwgfx").mkdir()
            (device / "driver").symlink_to(drm / "vmwgfx")
            render = drm / "renderD128"
            render.mkdir()
            (render / "device").symlink_to(device)
            for support in (None, True, False):
                query = Mock(return_value=support)
                with patch.dict(check.__globals__, vmw_3d=query):
                    self.assertEqual(check(drm, model), support is False)
                    query.assert_called_once_with(Path("/dev/dri/renderD128"))
            with patch.dict(check.__globals__, vmw_3d=Mock(return_value=False)):
                model.write_text("Different hypervisor")
                self.assertFalse(check(drm, model))
                model.write_text("VirtualBox")
                (render / "device").unlink()
                self.assertFalse(check(drm, model))

    def test_login(self):
        for path, vbox, results, expected in [
            ("auto", False, [True], [False]),
            ("auto", False, [False, True], [False, True]),
            ("auto", False, [False, False], [False, True]),
            ("software", False, [True], [True]),
            ("auto", True, [True], [True]),
        ]:
            launch = Mock(side_effect=results)
            child = Mock()
            child.wait.return_value = 0
            with patch.dict(main.__globals__, start=launch, session=child, log=Mock(),
                            virtual_display_without_renderer=lambda: vbox), \
                    patch("os.geteuid", return_value=1000), \
                    patch("subprocess.run", return_value=Mock(returncode=0)), \
                    patch.object(Path, "read_text", return_value="myos.login=1 myos.graphics="+path):
                self.assertEqual(main(), 0 if results[-1] else 1)
                self.assertEqual([c.args[0] for c in launch.call_args_list], expected)

    def test_no_output(self):
        child = Mock()
        child.poll.return_value = None
        with patch.dict(start.__globals__, log=Mock()), \
                patch.dict(os.environ, QT_QUICK_BACKEND="software", LIBGL_ALWAYS_SOFTWARE="1"), \
                patch("subprocess.Popen", return_value=child) as spawn, \
                patch("time.monotonic", side_effect=[0, 21]):
            self.assertFalse(start(False))
            child.terminate.assert_called_once()
            child.wait.assert_called_once()
            env = spawn.call_args.kwargs["env"]
            self.assertEqual(env["MYOS_GRAPHICS"], "native")
            self.assertNotIn("LIBGL_ALWAYS_SOFTWARE", env)
            self.assertNotIn("QT_QUICK_BACKEND", env)

    def test_boot_entries(self):
        self.assertIn('flags="myos.graphics=auto myos.login=1 systemd.unit=graphical.target',
                      (src/"make-profile").read_text())
        self.assertIn('flags="myos.graphics=software nomodeset"', (src/"make-profile").read_text())
        self.assertIn("drift-snapshot init", (src/"vm-install").read_text())
        boot = (src/"drift-snapshot").read_text()
        self.assertIn("rw myos.graphics={mode} myos.login=1 quiet", boot)
        self.assertIn('mode = "software" if software else "auto"', boot)


if __name__ == "__main__":
    unittest.main(verbosity=2)
