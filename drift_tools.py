"""Shared preferences and safe local file operations for Drift."""
import json, os, tempfile
from pathlib import Path
from gi.repository import Gio

prefs=Path.home()/".config/drift/tools.json"
def options():
    try:
        obj=json.loads(prefs.read_text())
        if isinstance(obj,dict):return obj
    except (OSError,ValueError):pass
    return {}

def configure(**values):
    prefs.parent.mkdir(mode=0o700,parents=True,exist_ok=True)
    data={**options(),**values}
    with tempfile.NamedTemporaryFile("w",dir=prefs.parent,delete=False) as f:
        json.dump(data,f)
    os.replace(f.name,prefs)

def child(folder,name):
    if not name.strip() or name in (".","..") or "/" in name or chr(0) in name:
        raise ValueError("Enter a single file or folder name.")
    return folder/name

def transfer(src,dst,move=False):
    if os.path.lexists(dst):raise FileExistsError("That name is already in use.")
    source=Gio.File.new_for_path(str(src))
    dest=Gio.File.new_for_path(str(dst))
    flags=Gio.FileCopyFlags.NOFOLLOW_SYMLINKS
    if move:
        source.move(dest,flags|Gio.FileCopyFlags.NO_FALLBACK_FOR_MOVE)
    else:
        if src.is_dir() and not src.is_symlink():
            raise ValueError("For folder copies use More → Thunar.")
        source.copy(dest,flags)
