import json
from pathlib import Path
import tempfile, sys, unittest
from unittest.mock import patch
ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT))
import desktop

class Preferences(unittest.TestCase):
    def setUp(self):
        temp=tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.dir=Path(temp.name)
        self.layout=self.dir/'layout.json'
        self.kdl=self.dir/'desktop.kdl'
        self.layout.write_text('{"order":["files"],"picture":"local","side":"Left"}')
    def save(self, **changes):
        return desktop.apply(self.dir,changes,ROOT/'base.kdl')
    def test_floating_mode(self):
        self.save(windowMode="Floating")
        self.assertIn("open-floating true",self.kdl.read_text())
        self.save(gaps=8)
        self.assertIn("open-floating true",self.kdl.read_text())
        with self.assertRaises(ValueError):
            self.save(windowMode="unknown")
        self.assertEqual(desktop.preferences(self.dir)["windowMode"],"Floating")
        self.save(windowMode="Tiling")
        self.assertNotIn("open-floating",self.kdl.read_text())

    def test_module_order(self):
        order = list(reversed(desktop.MODULES))
        self.save(modules=order, lockWidgets=True, overviewBlur="Soft", audio=False)
        self.save(linksWidget=False)
        self.assertEqual(desktop.preferences(self.dir)["modules"],order)
        self.assertTrue(desktop.preferences(self.dir)["lockWidgets"])
        self.assertEqual(desktop.preferences(self.dir)["overviewBlur"],"Soft")
        before = self.layout.read_bytes()
        for bad in ([], order[:-1], order[:-1]+[order[0]], order[:-1]+[{}], order[:-1]+["custom"]):
            with self.assertRaises(ValueError):
                self.save(modules=bad)
            self.assertEqual(before, self.layout.read_bytes())

    def test_real_niri(self):
        for i in (0,1):
            values={k:r[i] for k,r in desktop.RANGES.items()}
            self.save(**values)
            self.assertEqual(self.kdl.read_text(),desktop.kdl(values))
    def test_keep_other_tools(self):
        self.save(tray=False,swap=True,shortcut="Files",clock="12 hour")
        data=json.loads(self.layout.read_text())
        self.assertEqual(data['side'],'Left')
        self.assertEqual(data['order'],['files'])
        self.assertFalse(data['tray'])
        self.assertEqual(desktop.preferences(self.dir)['shortcut'],'Files')
    def test_guard(self):
        saved=self.layout.read_bytes()
        for d in [dict(gaps=999),dict(focusWidth=True),dict(seconds="yes"),dict(command="foo"),dict(shortcut="bash"),dict(curve="x")]:
            with self.assertRaises(ValueError):self.save(**d)
        self.assertEqual(saved,self.layout.read_bytes())
        self.assertFalse(self.kdl.exists())
    def test_custom_kdl(self):
        self.kdl.write_text('// user supplied')
        with self.assertRaises(ValueError):self.save(gaps=30)
        self.assertEqual(self.kdl.read_text(),'// user supplied')
    def test_validation_failure(self):
        with patch('desktop.subprocess.run') as run:
            run.return_value.returncode=1
            with self.assertRaises(ValueError):self.save(gaps=30)
        self.assertFalse(self.kdl.exists())
    def test_write_failure(self):
        self.save(gaps=20)
        original=desktop.write
        def fail(path,text):
            if path==self.layout:raise OSError("full disk")
            original(path,text)
        with patch('desktop.write',fail):
            with self.assertRaises(OSError):self.save(gaps=4)
        self.assertIn("gaps 20",self.kdl.read_text())
        self.assertEqual(desktop.preferences(self.dir)["gaps"],20)
class LiveEditor(unittest.TestCase):
    def setUp(self):
        from unittest.mock import Mock
        self.editor=object.__new__(desktop.Editor)
        self.editor.initial=desktop.DEFAULTS.copy()
        self.editor.loading=False
        self.editor.pending=0
        self.editor.commit=Mock(return_value=True)
        self.editor.code=Mock()
        self.editor.widgets={"gaps":Mock(),"swap":Mock(),"shortcut":Mock()}

    def test_no_save_during_refresh(self):
        self.editor.loading=True
        self.editor.control("swap")
        self.editor.commit.assert_not_called()

    def test_controls_save_without_apply(self):
        for key,method,value in [("gaps","get_value_as_int",24),("swap","get_active",True),
                                 ("shortcut","get_active_text","Files")]:
            getattr(self.editor.widgets[key],method).return_value=value
            self.editor.control(key)
            self.editor.commit.assert_called_with({key:value})

    def test_json_only_writes_changes(self):
        buf=self.editor.code.get_buffer.return_value
        buf.get_bounds.return_value=(0,30)
        buf.get_text.return_value='{"gaps":16,"bar":true}'
        self.editor.flush()
        self.editor.commit.assert_called_once_with({"gaps":16})

    def test_reset_scoped(self):
        self.editor.editing=False
        self.editor.reset(True)
        self.editor.commit.assert_called_once_with({"gaps":12,"focusWidth":1,"windowRadius":11,"windowMode":"Tiling"})

if __name__=='__main__':unittest.main(verbosity=2)
