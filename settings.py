import subprocess
from glass import G,Glass,action,row,label,card,scroll,read,GLib
from drift_tools import options,configure

class Settings(Glass):
    def __init__(self,app,start):
        super().__init__(app,"Settings","Your workspace    /    Appearance, apps and devices")
        self.set_default_size(740,540)
        action(self.top,"Studio",lambda:self.launch("drift-studio"))
        action(self.top,"Dock",lambda:self.launch("drift-dock"))
        frame=G.Box(spacing=12)
        self.box.pack_start(frame,True,True,0)
        sidebar=card(frame)
        stack=G.Stack()
        frame.pack_start(stack,True,True,0)
        self.status=label(self.box,"Changes apply to this account.","muted")
        def page(title):
            container=G.Box(orientation=1,spacing=8)
            holder=G.Box(orientation=1)
            scroll(holder,container)
            stack.add_named(holder,title)
            action(sidebar,title,lambda:stack.set_visible_child_name(title))
            return container
        personal=page("Appearance")
        tools=page("Apps")
        devices=page("Devices")
        privacy=page("Session")
        look=card(personal)
        label(look,"COLOR SCHEME","heading")
        r=row(look)
        action(r,"Light",lambda:self.theme("mode","prefer-light"))
        action(r,"Dark",lambda:self.theme("mode","prefer-dark"))
        label(look,"ACCENT","heading")
        r=row(look,4)
        for a in ("Wallpaper","Tide","Iris","Rose"):
            action(r,a,lambda x=a:self.theme("accent",x))
        access=card(personal)
        label(access,"READABILITY","heading")
        for name,key in [("High contrast","high"),("Larger text","large"),("Reduce motion","still"),("Dim wallpaper","dim")]:
            r=row(access)
            label(r,name,"body",True)
            action(r,"Toggle",lambda k=key:self.theme(k))
        c=card(tools)
        label(c,"DRIFT FILES","heading")
        show=G.CheckButton(label="Show hidden items on launch")
        show.set_active(options().get("hidden") is True)
        show.connect("toggled",lambda b:self.preference(hidden=b.get_active()))
        c.add(show)
        label(c,"TERMINAL TEXT SIZE","heading")
        spin=G.SpinButton.new_with_range(9,22,1)
        size=options().get("font",12)
        spin.set_value(size if type(size)==int else 12)
        spin.connect("value-changed",lambda b:self.preference(font=b.get_value_as_int()))
        c.add(spin)
        action(c,"Default applications",lambda:self.panel("defaults"))
        action(c,"Accessibility and languages",lambda:self.launch("drift-access"))
        c=card(devices)
        label(c,"DEVICE CONTROLS","heading")
        for name,key in [("Wi-Fi and Bluetooth","devices"),("Sound and media","sound"),("Displays","display"),("Keyboard","keyboard"),("Power","power")]:
            action(c,name,lambda k=key:self.panel(k))
        c=card(privacy)
        label(c,"SESSION","heading")
        action(c,"Clipboard privacy",lambda:self.panel("clipboard"))
        action(c,"Screenshots and capture",lambda:self.panel("capture"))
        action(c,"Open Pulse",lambda:self.launch("drift-pulse"))
        action(c,"Check display and panels",self.check)
        action(c,"Quick settings",lambda:self.panel("devices"))
        self.summary=label(sidebar,"","muted")
        self.monitor.connect("changed",lambda *_:self.show_state())
        self.show_state()
    def show_state(self):
        p=read(self.path/"style.json")
        self.summary.set_text(("Light" if p.get("light") else "Dark")+"  ·  "+str(p.get("choice","Wallpaper")))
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
            self.status.set_text(message if p.returncode==0 else "Action failed. Check your session.")
            return False
        GLib.timeout_add(120,finish)
