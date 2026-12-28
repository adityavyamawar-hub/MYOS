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
if __name__=='__main__':unittest.main(verbosity=2)
