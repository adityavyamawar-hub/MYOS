"""Drift's local app shelf and entry point to GNOME Software."""
import subprocess
from glass import Glass,G,Gio,GLib,row,action,label,card,scroll,section

class Store(Glass):
    def __init__(self,app,start):
        super().__init__(app,"App Store","")
        self.set_default_size(805,540)
        action(self.top,"Updates",lambda:self.software("--mode=updates"))
        action(self.top,"Browse online",lambda:self.software("--mode=overview"),True)
        body=G.Box(spacing=12)
        self.box.pack_start(body,True,True,0)
        rail=G.Box(orientation=1,spacing=5)
        rail.set_name("rail")
        body.pack_start(rail,False,False,0)
        label(rail,"Library","muted")
        self.groups={}
        self.group="Installed"
        for name,icon in [("Installed","view-grid"),("Drift","user-home"),("Office","accessories-text-editor"),("Internet","network-workgroup"),("Media","audio-x-generic"),("System","preferences-system")]:
            self.groups[name]=section(rail,icon+"-symbolic",name,lambda key=name:self.select(key))
        rail.pack_start(G.Box(),True,True,0)
        section(rail,"view-refresh-symbolic","Refresh",self.reload)
        panel=card(body,True)
        bar=row(panel)
        self.find=G.SearchEntry(placeholder_text="Search installed apps")
        bar.pack_start(self.find,True,True,0)
        self.keys["f"]=self.find.grab_focus
        self.online=action(bar,"Search online",self.lookup)
        self.find.connect("changed",lambda *_:self.filter_apps())
        self.find.connect("activate",lambda *_:self.open_selected())
        self.count=label(panel,"","accent")
        self.listing=G.ListBox()
        self.listing.set_activate_on_single_click(False)
        self.listing.connect("row-activated",lambda _,r:self.launch(r.info))
        scroll(panel,self.listing)
        self.status=label(self.box,"GNOME Software handles downloads and updates. Live USB changes are temporary.","muted")
        self.reload()
        self.find.grab_focus()
    def software(self,arg):
        try:subprocess.Popen(["gnome-software",arg])
        except OSError as err:self.status.set_text(str(err))
    def lookup(self):
        text=self.find.get_text().strip()
        if text:self.software("--search="+text)
    def launch(self,app):
        try:app.launch([],None)
        except GLib.Error as err:self.status.set_text(err.message)
    def select(self,key):
        self.group=key
        for name,b in self.groups.items():b.set_name("active" if name==key else "nav")
        self.filter_apps()
    def reload(self):
        for item in self.listing.get_children():item.destroy()
        for app in sorted(Gio.AppInfo.get_all(),key=lambda a:a.get_display_name().casefold()):
            aid=app.get_id() or ""
            if not app.should_show() or aid=="drift-store.desktop":continue
            item=G.ListBoxRow()
            item.info=app
            item.cats=set((app.get_categories() or "").split(";")) if hasattr(app,"get_categories") else set()
            if aid.startswith("drift-"):item.cats.add("Drift")
            name=app.get_display_name()
            desc=app.get_description() or aid.removesuffix(".desktop")
            item.words=(name+" "+desc+" "+aid).casefold()
            line=G.Box(spacing=12)
            item.add(line)
            icon=app.get_icon() or Gio.ThemedIcon.new("application-x-executable")
            line.add(G.Image.new_from_gicon(icon,G.IconSize.DND))
            copy=G.Box(orientation=1,spacing=3)
            line.pack_start(copy,True,True,0)
            label(copy,name,"heading")
            label(copy,desc,"muted")
            action(line,"Open",lambda a=app:self.launch(a))
            self.listing.add(item)
        self.listing.show_all()
        self.select(self.group)
    def open_selected(self):
        item=self.listing.get_selected_row()
        if item and item.get_child_visible():self.launch(item.info)
    def filter_apps(self):
        query=self.find.get_text().strip().casefold()
        self.online.set_sensitive(bool(query))
        cats={"Internet":{"Network"},"Media":{"Graphics","AudioVideo","Audio","Video"},"System":{"System","Settings","Utility"}}.get(self.group,{self.group})
        def accept(item):
            return query in item.words and (self.group=="Installed" or bool(cats & item.cats))
        self.listing.set_filter_func(accept)
        matches=[r for r in self.listing.get_children() if accept(r)]
        self.listing.unselect_all()
        if matches:self.listing.select_row(matches[0])
        self.count.set_text(self.group+"   ·   "+str(len(matches)) if matches else "No matches here. Try another category or search online.")
