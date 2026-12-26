"""A local database per app, with transactional updates."""
import sqlite3,os,shutil
from pathlib import Path

def database(name):
    root=Path(os.getenv("XDG_DATA_HOME") or Path.home()/".local/share")/"myos-drift"
    root.mkdir(parents=True,mode=0o700,exist_ok=True)
    con=sqlite3.connect(root/(name+".sqlite"),timeout=2)
    con.execute("CREATE TABLE IF NOT EXISTS items(id INTEGER PRIMARY KEY, body TEXT NOT NULL, flag INTEGER DEFAULT 0)")
    return con

def save(con,key,text):
    with con:
        if key is None:
            return con.execute("INSERT INTO items(body) VALUES(?)",(text,)).lastrowid
        cur=con.execute("UPDATE items SET body=? WHERE id=?",(text,key))
        if cur.rowcount!=1:raise sqlite3.DatabaseError("Item unavailable")
        return key

def toggle(con,key):
    with con:con.execute("UPDATE items SET flag=1-flag WHERE id=?",(key,))

def sample():
    ticks=list(map(int,Path("/proc/stat").read_text().splitlines()[0].split()[1:9]))
    mem={line.split(":")[0]:int(line.split()[1]) for line in Path("/proc/meminfo").read_text().splitlines()}
    disk=shutil.disk_usage(Path.home())
    return (sum(ticks),sum(ticks[3:5])),(mem["MemTotal"]-mem["MemAvailable"],mem["MemTotal"]),(disk.used,disk.total)
