from gi.repository import GObject
import shutil,time,os,subprocess,threading
from pathlib import Path
from glass import G,Glass,GLib,Gdk,Gio,Pango,row,label,action,card,scroll,tool,section
from drift_tools import child,transfer,options

class Files(Glass):
    def __init__(self,app,start):
        super().__init__(app,"Files","Browse local files")
        self.set_default_size(770,525)
        self.folder=Path.home()
        self.history=[]
        self.future=[]
        self.places={}
        self.clip=None
        self.busy=False
        self.hidden=options().get("hidden",False) is True
        tool(self.top,"utilities-terminal-symbolic","Open terminal here",lambda:subprocess.Popen(["drift-terminal",str(self.folder)]))
        tool(self.top,"document-new-symbolic","New file",self.create)
        action(self.top,"New folder",self.mkdir,True)
        nav=row(self.box,4)
        self.previous=tool(nav,"go-previous-symbolic","Back",self.back)
        self.next_button=tool(nav,"go-next-symbolic","Forward",self.forward)
        tool(nav,"go-up-symbolic","Parent folder",lambda:self.visit(self.folder.parent))
        self.location=G.Entry(width_chars=10)
        self.location.set_tooltip_text("Location  ·  Ctrl + L")
        nav.pack_start(self.location,True,True,0)
        self.location.connect("activate",lambda e:self.visit(self.folder/Path(e.get_text()).expanduser()))
        tool(nav,"view-refresh-symbolic","Reload  ·  F5",self.refresh)
        self.search=G.SearchEntry(placeholder_text="Filter files",width_chars=13)
        nav.pack_start(self.search,False,False,0)
        self.eye=tool(nav,"view-reveal-symbolic","Hidden files  ·  Ctrl + H",self.toggle_hidden)
        body=G.Box(spacing=10)
        self.box.pack_start(body,True,True,0)
        side=G.Box(orientation=1,spacing=4)
        side.set_name("rail")
        body.pack_start(side,False,False,0)
        label(side,"Places","muted")
        for name,icon in (("Home","user-home"),("Documents","folder-documents"),("Downloads","folder-download"),("Pictures","folder-pictures"),("Music","folder-music"),("Videos","folder-videos")):
            dest=Path.home() if name=="Home" else Path.home()/name
            self.places[dest]=section(side,icon+"-symbolic",name,lambda d=dest:self.visit(d))
        side.pack_start(G.Box(),True,True,0)
        self.space=label(side,"","muted")
        self.usage=G.ProgressBar()
        side.add(self.usage)
        section(side,"folder-open-symbolic","Thunar",lambda:subprocess.Popen(["thunar",str(self.folder)]))
        pane=card(body,True)
        self.trail=row(pane,3)
        self.trail.set_homogeneous(False)
        self.search.connect("search-changed",lambda *_:self.populate())
        self.model=G.ListStore(str,str,str,str,GObject.TYPE_INT64,float)
        self.tree=G.TreeView(model=self.model,headers_visible=True)
        self.tree.set_search_column(1)
        self.tree.append_column(G.TreeViewColumn("",G.CellRendererPixbuf(),icon_name=0))
        for title,column,sort in (("Name",1,1),("Size",2,4),("Modified",3,5)):
            renderer=G.CellRendererText(height=33)
            if column==1:renderer.set_property("ellipsize",Pango.EllipsizeMode.MIDDLE)
            col=G.TreeViewColumn(title,renderer,text=column)
            col.set_expand(column==1)
            col.set_sort_column_id(sort)
            self.tree.append_column(col)
        scroll(pane,self.tree)
        self.tree.connect("row-activated",lambda *_:self.open_item())
        self.tree.connect("key-press-event",self.shortcuts)
        self.tree.connect("button-press-event",self.context)
        bar=row(self.box,5)
        self.actions=[("Rename",self.rename),("Copy",lambda:self.mark(False)),("Cut",lambda:self.mark(True)),("Paste",self.paste),("Trash",self.trash)]
        self.status=label(bar,"","muted",True)
        for title,fn in self.actions:action(bar,title,fn)
        self.keys={"l":self.focus_path,"f":self.search.grab_focus,"h":self.toggle_hidden,"n":self.mkdir}
        self.visit(start,False)
        self.tree.grab_focus()
    def context(self,view,event):
        if event.button!=3:return False
        hit=view.get_path_at_pos(int(event.x),int(event.y))
        if hit:view.set_cursor(hit[0])
        menu=G.Menu()
        items=[("Open",self.open_item),*self.actions] if hit else [("New folder",self.mkdir),("New file",self.create),("Paste",self.paste)]
        for title,fn in items:
            item=G.MenuItem(label=title)
            item.connect("activate",lambda _,call=fn:call())
            menu.append(item)
        self.menu=menu
        menu.show_all()
        menu.popup_at_pointer(event)
        return True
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
        self.navigate(self.history,self.future)
    def forward(self):
        self.navigate(self.future,self.history)
    def navigate(self,source,target):
        if not source:return
        current=self.folder
        if self.visit(source[-1],False):
            source.pop()
            target.append(current)
            self.update_nav()
    def update_nav(self):
        self.previous.set_sensitive(bool(self.history))
        self.next_button.set_sensitive(bool(self.future))
        for dest,button in self.places.items():button.set_name("active" if dest==self.folder else "nav")
        self.eye.set_name("active" if self.hidden else "tool")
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
                        info=item.stat(follow_symlinks=False)
                        size="" if directory else GLib.format_size(info.st_size)
                        icon="folder" if directory else Gio.content_type_get_generic_icon_name(Gio.content_type_guess(item.name,None)[0]) or "text-x-generic"
                        if item.is_symlink():icon="emblem-symbolic-link"
                        modified=time.strftime("%d %b %Y",time.localtime(info.st_mtime))
                        rows.append((not directory,item.name,icon,size,modified,-1 if directory else info.st_size,info.st_mtime))
                    except (OSError,UnicodeError,OverflowError):continue
            rows.sort(key=lambda x:(x[0],x[1].casefold()))
        except (OSError,ValueError,RuntimeError) as exc:
            self.status.set_text(str(exc));return
        if remember and self.folder!=dest:
            self.history.append(self.folder)
            self.future.clear()
        if dest!=self.folder:self.search.set_text("")
        # Build the folder once, away from the visible tree. Search can then
        # reuse its metadata and icons without keeping a second Python list.
        self._rows=G.ListStore(str,str,str,str,GObject.TYPE_INT64,float)
        for _,name,icon,*details in rows:
            self._rows.append([icon,name,*details])
        self.folder=dest
        self.location.set_text(str(dest))
        self.heading.set_text("Files   /   "+("Home" if dest==Path.home() else dest.name or "/"))
        for button in self.trail.get_children():button.destroy()
        chain=list(reversed(dest.parents))+[dest]
        if Path.home() in chain:chain=chain[chain.index(Path.home()):]
        if len(chain)>3:chain=[chain[0],*chain[-2:]]
        for path in chain:
            if path!=chain[0]:label(self.trail,"…" if path.parent not in chain else "›","muted")
            btn=action(self.trail,"Home" if path==Path.home() else path.name or "/",lambda p=path:self.visit(p))
            btn.set_name("active" if path==dest else "nav")
            btn.get_child().set_ellipsize(Pango.EllipsizeMode.END)
            btn.get_child().set_max_width_chars(12)
            btn.set_tooltip_text(str(path))
        self.trail.show_all()
        try:
            stat=shutil.disk_usage(dest)
            self.space.set_text(GLib.format_size(stat.free)+" free")
            self.usage.set_fraction(stat.used/max(stat.total,1))
        except OSError:
            self.space.set_text("Space unknown")
            self.usage.set_fraction(0)
        self.update_nav()
        self.populate()
        self.tree.grab_focus()
        return True
    def populate(self):
        term=self.search.get_text().casefold()
        sort,order=self.model.get_sort_column_id()
        if term:
            # Replace the filter instead of emitting row changes for every
            # item in a live view. GTK handles header sorting on the result.
            matches=self._rows.filter_new()
            matches.set_visible_func(lambda model,it,*_:term in model.get_value(it,1).casefold())
            self.model=G.TreeModelSort(model=matches)
        else:
            self.model=self._rows
        if sort is not None:
            self.model.set_sort_column_id(sort,order)
        self.tree.set_model(self.model)
        self.tree.set_search_column(1)
        if len(self.model):self.tree.set_cursor(G.TreePath.new_first())
        self.status.set_text(("No matches" if term else "Empty folder") if not len(self.model) else f"{len(self.model)} items"+("  ·  Hidden shown" if self.hidden else ""))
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
