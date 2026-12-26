import os,subprocess,threading
from pathlib import Path
from glass import G,Glass,GLib,Gdk,Gio,Pango,row,label,action,card,scroll
from drift_tools import child,transfer,options

class Files(Glass):
    def __init__(self,app,start):
        super().__init__(app,"Files","Local folders    /    Ctrl + L   Location    ·    Ctrl + H   Hidden")
        self.set_default_size(770,525)
        self.folder=Path.home()
        self.history=[]
        self.clip=None
        self.busy=False
        self.hidden=options().get("hidden",False) is True
        action(self.top,"Terminal",lambda:subprocess.Popen(["drift-terminal",str(self.folder)]))
        action(self.top,"+ Folder",self.mkdir,True)
        nav=row(self.box)
        action(nav,"Back",self.back)
        action(nav,"Up",lambda:self.visit(self.folder.parent))
        self.location=G.Entry()
        nav.pack_start(self.location,True,True,0)
        self.location.connect("activate",lambda e:self.visit(self.folder/Path(e.get_text()).expanduser()))
        action(nav,"Reload",self.refresh)
        body=G.Box(spacing=10)
        self.box.pack_start(body,True,True,0)
        side=card(body)
        label(side,"PLACES","heading")
        for name in ("Home","Documents","Downloads","Pictures","Music","Videos"):
            dest=Path.home() if name=="Home" else Path.home()/name
            action(side,name,lambda d=dest:self.visit(d))
        action(side,"Thunar",lambda:subprocess.Popen(["thunar",str(self.folder)]))
        pane=card(body,True)
        self.search=G.SearchEntry(placeholder_text="Filter this folder")
        pane.add(self.search)
        self.search.connect("search-changed",lambda *_:self.populate())
        self.model=G.ListStore(str,str,str)
        self.tree=G.TreeView(model=self.model,headers_visible=False)
        self.tree.append_column(G.TreeViewColumn("Type",G.CellRendererPixbuf(),icon_name=0))
        col=G.TreeViewColumn("Name",G.CellRendererText(ellipsize=Pango.EllipsizeMode.MIDDLE,height=32),text=1)
        col.set_expand(True)
        self.tree.append_column(col)
        self.tree.append_column(G.TreeViewColumn("Size",G.CellRendererText(),text=2))
        scroll(pane,self.tree)
        self.tree.connect("row-activated",lambda *_:self.open_item())
        self.tree.connect("key-press-event",self.shortcuts)
        bar=row(self.box,6)
        for title,fn in [("New file",self.create),("Rename",self.rename),("Copy",lambda:self.mark(False)),("Cut",lambda:self.mark(True)),("Paste",self.paste),("Trash",self.trash)]:
            action(bar,title,fn)
        self.status=label(self.box,"","muted")
        self.keys={"l":self.focus_path,"f":self.search.grab_focus,"h":self.toggle_hidden,"n":self.mkdir}
        self.entries=[]
        self.visit(start,False)
        self.tree.grab_focus()
    def focus_path(self):
        self.location.grab_focus()
        self.location.select_region(0,-1)
    def shortcuts(self,_,event):
        key=Gdk.keyval_name(event.keyval)
        if event.state & Gdk.ModifierType.CONTROL_MASK:
            fn={"c":lambda:self.mark(False),"x":lambda:self.mark(True),"v":self.paste}.get(key)
        else:fn={"F2":self.rename,"F5":self.refresh,"Delete":self.trash,"BackSpace":lambda:self.visit(self.folder.parent)}.get(key)
        if fn:fn();return True
        return False
    def back(self):
        if self.history:self.visit(self.history.pop(),False)
    def toggle_hidden(self):
        self.hidden=not self.hidden
        self.refresh()
    def refresh(self):self.visit(self.folder,False)
    def visit(self,dest,remember=True):
        try:
            dest=dest.resolve(strict=True)
            rows=[]
            with os.scandir(dest) as listing:
                for item in listing:
                    if not self.hidden and item.name.startswith("."):continue
                    try:
                        item.name.encode("utf8")
                        directory=item.is_dir()
                        size="" if directory else GLib.format_size(item.stat(follow_symlinks=False).st_size)
                        icon="folder" if directory else "text-x-generic"
                        if item.is_symlink():icon="emblem-symbolic-link"
                        rows.append((not directory,item.name,icon,size))
                    except (OSError,UnicodeError):continue
            rows.sort(key=lambda x:(x[0],x[1].casefold()))
        except (OSError,ValueError,RuntimeError) as exc:
            self.status.set_text(str(exc));return
        if remember and self.folder!=dest:self.history.append(self.folder)
        if dest!=self.folder:self.search.set_text("")
        self.entries=rows
        self.folder=dest
        self.location.set_text(str(dest))
        self.populate()
        self.tree.grab_focus()
    def populate(self):
        term=self.search.get_text().casefold()
        self.model.clear()
        for _,name,icon,size in self.entries:
            if term in name.casefold():self.model.append([icon,name,size])
        if len(self.model):self.tree.set_cursor(G.TreePath.new_first())
        self.status.set_text(f"{len(self.model)} items   ·   "+("Including hidden" if self.hidden else "Hidden files off"))
    def selected(self):
        model,it=self.tree.get_selection().get_selected()
        if it is None:
            self.status.set_text("Select an item first.")
            return None
        return self.folder/model[it][1]
    def open_item(self):
        path=self.selected()
        if not path:return
        try:
            if path.is_dir():self.visit(path)
            else:Gio.AppInfo.launch_default_for_uri(path.as_uri(),None)
        except (OSError,GLib.Error) as exc:self.status.set_text(str(exc))
    def ask(self,title,default=None):
        dialog=G.Dialog(title=title,transient_for=self,modal=True)
        dialog.add_buttons("Cancel",G.ResponseType.CANCEL,"Move to Trash" if default is None else "Save",G.ResponseType.OK)
        area=dialog.get_content_area()
        area.set_margin_start(15);area.set_margin_end(15);area.set_spacing(10)
        area.add(G.Label(label=title,wrap=True,max_width_chars=38))
        if default is not None:
            e=G.Entry(text=default,activates_default=True,width_chars=32)
            area.add(e)
            dialog.set_default_response(G.ResponseType.OK)
            e.select_region(0,-1)
        else:dialog.set_default_response(G.ResponseType.CANCEL)
        dialog.show_all()
        ok=dialog.run()==G.ResponseType.OK
        value=(True if default is None else e.get_text()) if ok else None
        dialog.destroy()
        return value
    def change(self,fn):
        if self.busy:return
        try:fn();self.refresh()
        except (OSError,ValueError,GLib.Error) as exc:self.status.set_text(str(exc))
    def mkdir(self):
        name=self.ask("New folder","")
        if name is not None:self.change(lambda:child(self.folder,name).mkdir())
    def create(self):
        name=self.ask("New file","")
        if name is not None:self.change(lambda:child(self.folder,name).touch(exist_ok=False))
    def rename(self):
        src=self.selected()
        if not src:return
        name=self.ask("Rename",src.name)
        if name is not None and name!=src.name:self.change(lambda:transfer(src,child(self.folder,name),True))
    def trash(self):
        src=self.selected()
        if src and self.ask("Move "+src.name+" to Trash?"):
            self.change(lambda:Gio.File.new_for_path(str(src)).trash(None))
    def mark(self,move):
        src=self.selected()
        if src:
            self.clip=(src,move)
            self.status.set_text(("Move" if move else "Copy")+"   ·   "+src.name+"   ·   Paste in the destination folder")
    def paste(self):
        if self.busy:return
        if not self.clip:self.status.set_text("Copy or cut an item in Files first.");return
        src,move=self.clip
        dest=self.folder/src.name
        self.busy=True
        self.status.set_text("Transferring "+src.name)
        def done(err):
            self.busy=False
            if err:self.status.set_text(err)
            else:
                if move and self.clip==(src,True):self.clip=None
                self.refresh()
        def job():
            try:transfer(src,dest,move)
            except Exception as exc:GLib.idle_add(done,str(exc))
            else:GLib.idle_add(done,None)
        threading.Thread(target=job,daemon=False).start()
    def do_delete_event(self,event):
        if self.busy:self.status.set_text("Wait for the file transfer to finish.")
        return self.busy
