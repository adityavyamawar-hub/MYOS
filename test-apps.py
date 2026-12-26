"""Offline checks. No user data is opened."""
import os, tempfile, sqlite3
from drift_data import database, save, toggle, sample
with tempfile.TemporaryDirectory() as tmp:
    os.environ["XDG_DATA_HOME"]=tmp
    c=database("notes")
    key=save(c,None,"MyOS — नमस्ते")
    assert save(c,key,"MyOS — नमस्ते\nSecond line")==key
    c.close()
    c=database("notes")
    assert c.execute("SELECT body FROM items").fetchall()==[("MyOS — नमस्ते\nSecond line",)]
    t=database("tasks")
    assert not t.execute("SELECT id FROM items").fetchall()
    n=save(t,None,"Compile")
    toggle(t,n)
    assert t.execute("SELECT flag FROM items").fetchone()==(1,)
    toggle(t,n)
    assert t.execute("SELECT flag FROM items").fetchone()==(0,)
    try: save(c,999,"Never silently lose edits")
    except sqlite3.DatabaseError:pass
    else:raise AssertionError("Missing row not detected")
    for conn in (c,t):
        assert conn.execute("PRAGMA integrity_check").fetchone()==("ok",)
        conn.close()
    ticks,mem,disk=sample()
    assert ticks[0]>=ticks[1] and 0<=mem[0]<=mem[1] and 0<=disk[0]<=disk[1]
print("Storage, Unicode, persistence, toggle, error and counter checks passed")
