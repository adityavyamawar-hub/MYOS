#!/usr/bin/python
import os,sys,sqlite3
from glass import G,GLib,Glass,row,label,card,scroll,action
from drift_data import database,save,toggle,sample
from pathlib import Path

class Notes(Glass):
    def __init__(self,app):
        super().__init__(app,"Notes","Auto-saved locally     ·     Ctrl + N   New    /    Ctrl + S   Save")
        self.db=database("notes")
        self.current=None
        self.pending=0
        self.dirty=False
        action(self.top,"+  New",lambda:self.open(None),True)
        split=G.Box(spacing=11)
        self.box.pack_start(split,True,True,0)
        side=card(split)
        side.set_size_request(160,-1)
        self.search=G.SearchEntry(placeholder_text="Find notes",width_chars=12)
        side.add(self.search)
        self.search.connect("search-changed",lambda *_:self.refresh())
        self.list=G.ListBox(selection_mode=G.SelectionMode.NONE)
        scroll(side,self.list)
        self.list.connect("row-activated",lambda _,item:self.open(item.key))
        main=card(split,True)
        self.view=G.TextView(wrap_mode=G.WrapMode.WORD_CHAR,pixels_below_lines=5)
        scroll(main,self.view)
        self.buf=self.view.get_buffer()
        self.buf.connect("changed",self.changed)
        r=row(main)
        self.status=label(r,"Ready","muted",True)
        action(r,"Save",self.flush)
        self.connect("delete-event",lambda *_:not self.flush())
        self.keys={"s":self.flush,"n":lambda:self.open(None),"f":self.search.grab_focus}
        self.refresh()
        last=self.db.execute("SELECT max(id) FROM items").fetchone()[0]
        self.open(last)
    def refresh(self):
        for item in self.list.get_children():item.destroy()
        for key,body in self.db.execute("SELECT id,body FROM items ORDER BY id DESC"):
            if self.search.get_text().casefold() not in body.casefold():continue
            item=G.ListBoxRow()
            item.key=key
            t=G.Label(label=(body.strip().splitlines() or ["Untitled"])[0][:60],xalign=0,max_width_chars=15,ellipsize=3)
            item.add(t)
            self.list.add(item)
        self.list.show_all()
    def open(self,key):
        if not self.flush():return
        self.current=key
        body="" if key is None else self.db.execute("SELECT body FROM items WHERE id=?",(key,)).fetchone()[0]
        self.buf.set_text(body)
        self.dirty=False
        self.status.set_text("Start typing…" if key is None else "Saved locally")
        self.view.grab_focus()
    def changed(self,*_):
        self.dirty=True
        self.status.set_text("Editing…")
        if self.pending:GLib.source_remove(self.pending)
        self.pending=GLib.timeout_add(400,self.later)
    def later(self):
        self.pending=0
        self.flush()
        return False
    def flush(self):
        if not self.dirty:return True
        body=self.buf.get_text(*self.buf.get_bounds(),True)
        try:
            if body or self.current is not None:self.current=save(self.db,self.current,body)
        except sqlite3.Error:
            self.status.set_text("Unsaved • retry")
            return False
        self.dirty=False
        self.refresh()
        self.status.set_text(f"Saved  ·  {len(body.split())} words")
        return True

class Tasks(Glass):
    def __init__(self,app):
        super().__init__(app,"Tasks","Press Enter to add a task. Check it off when finished.")
        self.db=database("tasks")
        self.hide=G.CheckButton(label="Hide done")
        self.top.add(self.hide)
        self.hide.connect("toggled",lambda *_:self.refresh())
        r=row(self.box)
        self.entry=G.Entry(placeholder_text="What do you want to finish?",max_length=300)
        r.pack_start(self.entry,True,True,0)
        self.entry.connect("activate",lambda *_:self.add_task())
        action(r,"+  Add",self.add_task,True)
        main=card(self.box,True)
        self.status=label(main,"","heading")
        self.progress=G.ProgressBar()
        main.add(self.progress)
        self.items=G.Box(orientation=1,spacing=8)
        scroll(main,self.items)
        self.entry.grab_focus()
        self.keys={"n":self.entry.grab_focus}
        self.refresh()
    def refresh(self):
        for item in self.items.get_children():item.destroy()
        data=list(self.db.execute("SELECT id,body,flag FROM items ORDER BY flag,id DESC"))
        done=sum(x[2] for x in data)
        self.status.set_text(f"{done} of {len(data)} complete" if data else "Your list is clear")
        self.progress.set_fraction(done/max(1,len(data)))
        for key,body,flag in data:
            if flag and self.hide.get_active():continue
            b=G.CheckButton()
            b.add(G.Label(label=body,wrap=True,wrap_mode=2,xalign=0,max_width_chars=46))
            b.set_active(bool(flag))
            b.connect("toggled",self.finish,key)
            self.items.add(b)
        self.items.show_all()
    def finish(self,button,key):
        try:toggle(self.db,key)
        except sqlite3.Error:
            self.refresh()
            self.status.set_text("Could not save change")
            return
        GLib.idle_add(self.refresh)
    def add_task(self):
        text=self.entry.get_text().strip()
        if not text:return
        try:save(self.db,None,text)
        except sqlite3.Error:
            self.status.set_text("Could not save task")
            return
        self.entry.set_text("")
        self.refresh()
        self.entry.grab_focus()

class Pulse(Glass):
    def __init__(self,app):
        super().__init__(app,"Pulse",f"System monitor    /    {os.cpu_count()} logical CPUs")
        self.pause=G.ToggleButton(label="Pause")
        self.top.add(self.pause)
        self.pause.connect("toggled",lambda b:b.set_label("Resume" if b.get_active() else "Pause"))
        self.cards=[]
        self.previous=None
        for name in ("Processor","Memory","Home filesystem"):
            c=card(self.box,True)
            r=row(c)
            label(r,name,"heading",True)
            number=label(r,"…","metric")
            line=G.ProgressBar()
            c.add(line)
            self.cards.append((number,line))
        self.status=label(self.box,"","muted")
        self.update()
        timer=GLib.timeout_add_seconds(2,self.update)
        self.connect("destroy",lambda *_:GLib.source_remove(timer))
    def update(self):
        if self.pause.get_active():
            self.previous=None
            return True
        try:
            ticks,mem,disk=sample()
            if self.previous:
                used=1-(ticks[1]-self.previous[1])/max(1,ticks[0]-self.previous[0])
                self.draw(0,used,f"{used:.0%}")
            self.previous=ticks
            for i,(a,b),scale in [(1,mem,2**20),(2,disk,2**30)]:
                self.draw(i,a/max(1,b),f"{a/scale:.1f} / {b/scale:.1f} GiB")
            self.status.set_text("Updates every 2 seconds   ·   Memory excludes available cache")
        except (OSError,ValueError,KeyError):self.status.set_text("Resource counters unavailable")
        return True
    def draw(self,index,value,text):
        number,line=self.cards[index]
        line.set_fraction(max(0,min(1,value)))
        number.set_text(text)

def activate(app):
    if app.get_windows():app.get_windows()[0].present();return
    win=kind(app)
    win.show_all()
    win.present()

os.umask(0o077)
kind={"notes":Notes,"tasks":Tasks,"pulse":Pulse}[sys.argv[1]]
GLib.set_prgname("drift-"+sys.argv[1])
app=G.Application(application_id="org.myos.Drift"+kind.__name__)
app.connect("activate",activate)
sys.exit(app.run(sys.argv[:1]))
