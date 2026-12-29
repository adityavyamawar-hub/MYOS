"""Run in a disposable Drift session with a display and default preferences."""
from pathlib import Path
import sys
import tempfile

source = Path(__file__).resolve().parents[1]
if not (source / "files.py").is_file():
    source = Path("/usr/lib/myos-drift/apps")
sys.path.insert(0, str(source))
from files import Files, G, Gio, GLib

def check(root):
    app = G.Application(application_id="org.myos.TestSearch",
                        flags=Gio.ApplicationFlags.NON_UNIQUE)
    app.register()
    for name, size in [("Report", 150), ("A", 7), ("Straße", 1),
                       ("REPORT2", 98), (".Report", 10), ("a b", 2)]:
        (root / name).write_bytes(b"x" * size)
    (root / "Sub").mkdir()
    (root / "Sub/child").touch()
    (root / "Missing").symlink_to("missing-target")
    f = Files(app, root)
    f.show_all()
    assert f.selected() == root / "Sub"

    def matches(term):
        f.search.set_text(term)
        f.populate()
        return [row[1] for row in f.model]

    assert matches("STRASSE") == ["Straße"]
    assert matches("a b") == ["a b"]
    assert matches("not-here") == []
    assert not f.tree.get_selection().get_selected()[1]
    assert matches("report") == ["Report", "REPORT2"]
    f.model.set_sort_column_id(4, G.SortType.ASCENDING)
    assert matches("report") == ["REPORT2", "Report"]
    assert f.selected() == root / "REPORT2"
    assert matches("")[-2:] == ["REPORT2", "Report"]
    f.toggle_hidden()
    assert matches("report") == [".Report", "REPORT2", "Report"]
    f.model.set_sort_column_id(4, G.SortType.DESCENDING)
    assert matches("report") == ["Report", "REPORT2", ".Report"]
    f.ask = lambda *_: "new"
    f.rename()
    assert (root / "new").stat().st_size == 150 and not (root / "Report").exists()
    assert matches("report") == ["REPORT2", ".Report"]
    assert f.visit(root / "Sub") and f.selected() == root / "Sub/child"
    f.back()
    assert f.folder == root and "Missing" in matches("miss")
    assert not f.visit(root / "no such folder")
    assert f.folder == root
    for _ in range(100):
        assert len(matches("")) == 8 and matches("STRASSE") == ["Straße"]
    # Exercise the debounced signal in a mapped GTK window with a large list.
    inbox = root / "inbox"
    inbox.mkdir()
    for i in range(4096):
        (inbox / f"report-{i:04d}.txt").touch()
    assert f.visit(inbox)
    loop = GLib.MainLoop()
    done = []
    expected = iter([("report-18", 100), ("empty", 0), ("report-180", 10), ("", 4096)])

    def step():
        query, count = next(expected)
        f.search.set_text(query)
        GLib.timeout_add(800, verify, query, count)
        return False

    def verify(query, count):
        if len(f.model) != count or any(query not in row[1] for row in f.model):
            loop.quit()
        elif not query:
            done.append(True)
            loop.quit()
        else:
            GLib.idle_add(step)
        return False

    GLib.timeout_add(500, step)
    GLib.timeout_add_seconds(15, loop.quit)
    loop.run()
    assert done, "The visible window did not update"
    f.destroy()
    print("Live search signals passed with 4096 files")
    print("Search, sort, rename, navigation and 100 cycles passed")

if __name__ == "__main__":
    with tempfile.TemporaryDirectory() as folder:
        check(Path(folder))
