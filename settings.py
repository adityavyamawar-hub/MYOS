import subprocess,re
from gi.repository import GdkPixbuf
from glass import G,Glass,action,row,label,card,scroll,read,GLib,section
from drift_tools import options,configure

class Settings(Glass):
    def __init__(self,app,start):
        super().__init__(app,"Settings","Customize your workspace")
        self.set_default_size(816,568)
        action(self.top,"Studio",lambda:self.launch("drift-studio"))
        action(self.top,"Dock",lambda:self.launch("drift-dock"))
        frame=G.Box(spacing=12)
        self.box.pack_start(frame,True,True,0)
        sidebar=G.Box(orientation=1,spacing=5)
        sidebar.set_name("rail")
        frame.pack_start(sidebar,False,False,0)
        stack=G.Stack()
        frame.pack_start(stack,True,True,0)
        self.status=label(self.box,"Changes apply to this account.","muted")
        self.pages={}
        self.stack=stack
        self.find=G.SearchEntry(placeholder_text="Find settings",width_chars=13)
        self.keys["f"]=self.find.grab_focus
        sidebar.add(self.find)
        def page(title,icon,terms):
            container=G.Box(orientation=1,spacing=9)
            holder=G.Box(orientation=1)
            scroll(holder,container)
            stack.add_named(holder,title)
            button=section(sidebar,icon+"-symbolic",title,lambda:self.select(title))
            self.pages[title]=(button,(title+" "+terms).casefold())
            return container
        personal=page("Appearance","preferences-desktop-theme","color accent light dark wallpaper dim contrast larger text motion theme iris rose tide")
        desktop=page("Desktop","preferences-desktop","bar taskbar buttons tray clock dock glass layout code customization")
        bar=page("Bar","preferences-desktop-display","tray modules clock time taskbar shortcuts indicators")
        widgets=page("Widgets","view-grid","cards move position lock time session quick launch")
        dock=page("Dock","view-list-icons","icons pins compact alignment zoom labels")
        niri=page("Niri","preferences-system-windows","windows floating tiling layout gaps focus ring corners radius kdl config compositor overview blur workspace")
        from desktop import Editor
        self.desktop=Editor(self,desktop,niri,bar,widgets,dock)
        tools=page("Apps","view-app-grid","store software default applications files hidden terminal font size accessibility language")
        devices=page("Devices","audio-speakers","wi-fi wifi network bluetooth sound audio volume media displays monitor keyboard power battery")
        privacy=page("Session","system-lock-screen","clipboard privacy screenshot capture pulse check quick settings")
        stack.add_named(G.Label(label="No matching settings"),"empty")
        self.find.connect("search-changed",lambda *_:self.filter_pages())
        self.select("Appearance")
        self.modes={}
        self.swatches={}
        self.switches={}
        self.syncing=False
        look=card(personal)
        preview=row(look)
        sample=G.Image()
        try:
            sample.set_from_pixbuf(GdkPixbuf.Pixbuf.new_from_file_at_scale("/usr/share/myos-drift/cove.png",114,64,True))
        except GLib.Error:pass
        preview.add(sample)
        info=G.Box(orientation=1,spacing=4,valign=G.Align.CENTER)
        preview.pack_start(info,True,True,0)
        label(info,"Cove","heading")
        self.sample=label(info,"","accent")
        action(preview,"Wallpaper",lambda:self.launch("drift-studio"))
        label(look,"Color scheme","heading")
        r=row(look,6)
        r.set_homogeneous(True)
        for title,value,icon in [("Light","prefer-light","weather-clear"),("Dark","prefer-dark","weather-clear-night")]:
            self.modes[title]=section(r,icon+"-symbolic",title,lambda x=value:self.theme("mode",x))
        label(look,"Accent color","heading")
        r=row(look,4)
        r.set_homogeneous(True)
        for a in ("Wallpaper","Tide","Iris","Rose"):
            self.swatches[a]=action(r,a,lambda x=a:self.theme("accent",x))
            self.swatches[a].set_always_show_image(True)
        access=card(personal)
        label(access,"Readability","heading")
        for name,key in [("High contrast","high"),("Larger text","large"),("Reduce motion","still"),("Dim wallpaper","dim")]:
            r=row(access)
            label(r,name,"body",True)
            switch=G.Switch(valign=G.Align.CENTER)
            switch.get_accessible().set_name(name)
            switch.connect("notify::active",lambda b,_,k=key:self.change_switch(k))
            self.switches[key]=switch
            r.pack_end(switch,False,False,0)
        c=card(tools)
        label(c,"Drift Files","heading")
        show=G.CheckButton(label="Show hidden items on launch")
        show.set_active(options().get("hidden") is True)
        show.connect("toggled",lambda b:self.preference(hidden=b.get_active()))
        c.add(show)
        label(c,"Terminal text size","heading")
        spin=G.SpinButton.new_with_range(9,22,1)
        size=options().get("font",12)
        spin.set_value(size if type(size)==int else 12)
        spin.connect("value-changed",lambda b:self.preference(font=b.get_value_as_int()))
        c.add(spin)
        action(c,"App Store",lambda:self.launch("drift-store"))
        action(c,"Default applications",lambda:self.panel("defaults"))
        action(c,"Accessibility and languages",lambda:self.launch("drift-access"))
        c=card(devices)
        label(c,"Device controls","heading")
        for name,key in [("Wi-Fi and Bluetooth","devices"),("Sound and media","sound"),("Displays","display"),("Keyboard","keyboard"),("Power","power")]:
            action(c,name,lambda k=key:self.panel(k))
        c=card(privacy)
        label(c,"Session","heading")
        action(c,"Clipboard privacy",lambda:self.panel("clipboard"))
        action(c,"Screenshots and capture",lambda:self.panel("capture"))
        action(c,"Open Pulse",lambda:self.launch("drift-pulse"))
        action(c,"Check display and panels",self.check)
        action(c,"Quick settings",lambda:self.panel("devices"))
        sidebar.pack_start(G.Box(),True,True,0)
        self.summary=label(sidebar,"","muted")
        self.monitor.connect("changed",lambda *_:self.show_state())
        self.show_state()
    def select(self,title):
        if title in ("Niri","Desktop","Bar","Widgets","Dock"):
            self.desktop.enter(title)
        self.heading.set_text("Settings" if title=="empty" else "Settings   /   "+title)
        self.stack.set_visible_child_name(title)
        for key,(button,_) in self.pages.items():
            button.set_name("active" if key==title else "nav")
    def filter_pages(self):
        term=self.find.get_text().casefold().strip()
        matches=[]
        for key,(button,terms) in self.pages.items():
            button.set_visible(term in terms)
            if term in terms:matches.append(key)
        if self.stack.get_visible_child_name() not in matches:
            self.select(matches[0] if matches else "empty")
    def change_switch(self,key):
        if not self.syncing:
            if getattr(self,"busy",False):self.show_state()
            else:self.theme(key)
    def show_state(self):
        p=read(self.path/"style.json")
        self.syncing=True
        try:
            for key,switch in self.switches.items():
                switch.set_active(bool(p.get(key)))
            for title,b in self.modes.items():
                b.set_name("active" if (title=="Light")==bool(p.get("light")) else "nav")
            for title,b in self.swatches.items():
                colors=p.get("swatches",{})
                value=colors.get(title) if isinstance(colors,dict) else None
                if isinstance(value,str) and re.fullmatch("#[0-9a-fA-F]{6}",value):
                    chip=GdkPixbuf.Pixbuf.new(GdkPixbuf.Colorspace.RGB,True,8,12,12)
                    chip.fill(int(value[1:]+"ff",16))
                    b.set_image(G.Image.new_from_pixbuf(chip))
                b.set_name("active" if title==p.get("choice","Wallpaper") else "nav")
        finally:self.syncing=False
        self.summary.set_text(("Light" if p.get("light") else "Dark")+"  ·  "+str(p.get("choice","Wallpaper")))
        self.sample.set_text(self.summary.get_text())
    def preference(self,**values):
        try:
            configure(**values)
            self.status.set_text("Saved for your account.")
        except OSError as exc:self.status.set_text(str(exc))
    def launch(self,*args):
        try:subprocess.Popen(args)
        except OSError as exc:self.status.set_text(str(exc))
    def panel(self,key):
        self.launch("/opt/drift/qs/bin/quickshell","-p","/opt/drift/shell","ipc","call","drift","preferences",key)
    def check(self):self.run(["drift-display-check"],"Display and required panels are available.")
    def theme(self,*args):self.run(["drift-theme",*args],"Appearance updated.")
    def run(self,args,message):
        if getattr(self,"busy",False):return
        try:p=subprocess.Popen(args,stdout=subprocess.DEVNULL)
        except OSError as err:self.status.set_text(str(err));return
        self.busy=True
        self.status.set_text("Checking…")
        def finish():
            if p.poll() is None:return True
            self.busy=False
            self.show_state()
            self.status.set_text(message if p.returncode==0 else "Action failed. Check your session.")
            return False
        GLib.timeout_add(120,finish)
