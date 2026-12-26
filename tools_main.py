import sys,os
from pathlib import Path
from glass import G,Gio

name=sys.argv[1]
from gi.repository import GLib
GLib.set_prgname("drift-"+name)
if name=="files":from files import Files as Window
elif name=="terminal":from terminal import Terminal as Window
elif name=="settings":from settings import Settings as Window
elif name=="store":from store import Store as Window
else:raise SystemExit(2)

start=Path(sys.argv[2]).absolute() if len(sys.argv)>2 else Path.home()
if not start.is_dir():start=Path.home()
def activate(app):
    if app.get_windows():app.get_windows()[0].present();return
    window=Window(app,start)
    window.show_all()
    window.present()
flags=Gio.ApplicationFlags.FLAGS_NONE if name in ("settings","store") else Gio.ApplicationFlags.NON_UNIQUE
app=G.Application(application_id="org.myos.Drift"+name.title(),flags=flags)
app.connect("activate",activate)
sys.exit(app.run(sys.argv[:1]))
