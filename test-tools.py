"""Use an isolated VM account with a graphical display. No personal files touched."""
import tempfile,sys
from pathlib import Path
from glass import G,GLib
import drift_tools as data
from files import Files
from terminal import Terminal
from settings import Settings
from store import Store

def test(app):
    root=Path(folder)
    data.prefs=root/"prefs.json"
    data.configure(hidden=True)
    data.configure(font=15)
    assert data.options()=={"hidden":True,"font":15}
    for value in ("","..",".","a/b","/tmp"):
        try:data.child(root,value)
        except ValueError:pass
        else:raise AssertionError(value)
    f=Files(app,root)
    f.show_all()
    f.ask=lambda *_:"demo"
    f.mkdir()
    f.open_item()
    assert f.folder==root/"demo"
    f.ask=lambda *_:"Résumé.txt"
    f.create()
    src=f.folder/"Résumé.txt"
    src.write_text("Drift")
    f.ask=lambda *_:"Renamed.txt"
    f.rename()
    src=f.folder/"Renamed.txt"
    assert src.read_text()=="Drift"
    data.transfer(src,root/src.name)
    src.write_text("New content")
    try:data.transfer(src,root/src.name,True)
    except FileExistsError:pass
    else:raise AssertionError("Overwrote an existing file")
    assert (root/src.name).read_text()=="Drift" and src.read_text()=="New content"
    f.back()
    assert f.folder==root
    f.forward()
    assert f.folder==root/"demo"
    f.back()
    f.search.set_text("Renamed")
    f.populate()
    assert len(f.model)==1 and f.selected()==root/"Renamed.txt"
    f.search.set_text("")
    f.populate()
    f.toggle_hidden()
    assert not f.hidden
    print("Files and preferences passed",flush=True)
    assert f.trail.get_children() and f.space.get_text()
    store=Store(app,root)
    store.show_all()
    store.select("Drift")
    store.find.set_text("drift-files")
    assert store.listing.get_selected_row().info.get_id()=="drift-files.desktop"
    store.find.set_text("nonexistent-test-9876")
    assert store.listing.get_selected_row() is None
    print("Store category, matching and empty results passed",flush=True)
    s=Settings(app,root)
    s.show_all()
    for query,expected in [("battery","Devices"),("missing-query","empty"),("contrast","Appearance")]:
        s.find.set_text(query)
        s.filter_pages()
        assert s.stack.get_visible_child_name()==expected
    s.preference(font=14)
    assert data.options()["font"]==14
    t=Terminal(app,root)
    t.show_all()
    t.add_tab()
    assert t.tabs.get_n_pages()==2
    def send():
        for tab in t.tabs.get_children():
            tab.feed_child(b"pwd > test-output; printf OK > marker\n")
        return False
    def check():
        assert (root/"test-output").read_text().strip()==str(root)
        assert (root/"marker").read_text()=="OK"
        t.find_text()
        t.query.set_text("printf OK")
        assert t.search(True)
        t.hide_search()
        print("Terminal scrollback search passed",flush=True)
        t.zoom(.1)
        assert t.active().get_font_scale()>1
        print("Settings, tab creation, PTY input, shell output, working directory and zoom passed",flush=True)
        checked.append(True)
        for tab in t.tabs.get_children():tab.feed_child(b"exit\n")
        return False
    def finish():
        assert t.tabs.get_n_pages()==0 and checked
        print("Shell exit passed",flush=True)
        success.append(True)
        app.quit()
        return False
    GLib.timeout_add(800,send)
    GLib.timeout_add(1600,check)
    GLib.timeout_add(2500,finish)
checked=[]
success=[]
with tempfile.TemporaryDirectory() as folder:
    app=G.Application(application_id="org.myos.TestTools")
    app.connect("activate",test)
    GLib.timeout_add(6000,lambda:app.quit())
    app.run([])
sys.exit(0 if success else 1)
