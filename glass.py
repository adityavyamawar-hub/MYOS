"""Shared Drift controls for GTK 3 apps."""
import json, re
from pathlib import Path
import gi
gi.require_version("Gtk", "3.0")
from gi.repository import Gtk as G, Gdk, GLib, Gio, Pango

def row(parent, spacing=9):
    r=G.Box(spacing=spacing)
    parent.pack_start(r,False,False,0)
    return r

def label(parent,text,role="body",expand=False):
    widget=G.Label(label=text,xalign=0,ellipsize=Pango.EllipsizeMode.END)
    widget.set_name(role)
    parent.pack_start(widget,expand,True,0)
    return widget

def action(parent,text,cb,primary=False):
    b=G.Button(label=text)
    if primary: b.set_name("primary")
    b.connect("clicked",lambda *_:cb())
    parent.pack_start(b,False,False,0)
    return b

def card(parent,expand=False):
    c=G.Box(orientation=1,spacing=10)
    c.set_name("card")
    parent.pack_start(c,expand,True,0)
    return c

def scroll(parent,child):
    s=G.ScrolledWindow()
    s.set_policy(G.PolicyType.NEVER,G.PolicyType.AUTOMATIC)
    s.add(child)
    parent.pack_start(s,True,True,0)

def read(path):
    try:
        data=json.loads(path.read_text())
        if isinstance(data,dict):return data
    except (ValueError,OSError):pass
    return {}

def tool(parent,icon,title,cb):
    b=G.Button.new_from_icon_name(icon,G.IconSize.MENU)
    b.set_tooltip_text(title)
    b.get_accessible().set_name(title)
    b.set_name("tool")
    b.connect("clicked",lambda *_:cb())
    parent.pack_start(b,False,False,0)
    return b

def section(parent,icon,title,cb):
    b=action(parent,title,cb)
    b.set_image(G.Image.new_from_icon_name(icon,G.IconSize.MENU))
    b.set_always_show_image(True)
    b.set_alignment(0,0.5)
    b.set_name("nav")
    return b

class Glass(G.ApplicationWindow):
    def __init__(self,app,title,subtitle):
        super().__init__(application=app,title="Drift "+title)
        self.set_name("drift")
        self.set_default_size(650,470)
        visual=self.get_screen().get_rgba_visual()
        if visual:self.set_visual(visual)
        self.css=G.CssProvider()
        G.StyleContext.add_provider_for_screen(self.get_screen(),self.css,820)
        self.path=Path.home()/".config/drift"
        self.path.mkdir(parents=True,exist_ok=True)
        self.update_style()
        self.monitor=Gio.File.new_for_path(str(self.path)).monitor_directory(Gio.FileMonitorFlags.NONE,None)
        self.monitor.connect("changed",lambda *_:self.update_style())
        self.connect("destroy",lambda *_:self.monitor.cancel())
        self.box=G.Box(orientation=1,spacing=10,margin=15)
        self.add(self.box)
        self.top=row(self.box)
        name=G.Box(orientation=1,spacing=4)
        self.top.pack_start(name,True,True,0)
        self.heading=label(name,title,"title")
        if title not in ("Files","Settings","Terminal","App Store"):
            label(name,subtitle,"muted")
        close_button=G.Button.new_from_icon_name("window-close-symbolic",G.IconSize.MENU)
        close_button.set_name("tool")
        close_button.set_tooltip_text("Close window")
        close_button.get_accessible().set_name("Close window")
        close_button.connect("clicked",lambda *_:self.close())
        self.top.pack_end(close_button,False,False,0)
        self.keys={}
        self.connect("key-press-event",self.key)
    def key(self,_,event):
        if event.state & Gdk.ModifierType.CONTROL_MASK:
            name=Gdk.keyval_name(event.keyval)
            if name and name.lower() in self.keys:
                self.keys[name.lower()]()
                return True
        return False
    def update_style(self):
        p=read(self.path/"style.json")
        layout=read(self.path/"layout.json")
        def color(key,fallback):
            x=p.get(key)
            return x if isinstance(x,str) and re.fullmatch("#[a-fA-F0-9]{6}",x) else fallback
        base=color("base","#112332")
        top=color("raised","#22394c")
        ink=color("ink","#edf8ff")
        accent=color("accent","#8ae4da")
        contrast=color("on","#132330")
        muted=ink if p.get("high") else color("muted","#afc8dd")
        radius={"Square":3,"Soft":10}.get(str(layout.get("curve")),11)
        opacity=1 if p.get("high") or layout.get("glass")=="Solid" else .87 if layout.get("glass")=="Clear" else .955
        self.css.load_from_data(f"""
        window#drift {{background-color:transparent;background-image:linear-gradient(145deg,alpha({top},{opacity}),alpha({base},{opacity}));}}
        #drift label,#drift entry,#drift textview text,#drift checkbutton {{color:{ink};}}
        #drift notebook,#drift notebook header,#drift notebook stack {{background:transparent;border:none;box-shadow:none;}}
        #drift notebook tab {{padding:7px 13px;margin:0 4px 5px 0;background:alpha({ink},.055);border-radius:{radius}px;box-shadow:none;}}
        #drift notebook tab:checked {{background:alpha({accent},.18);}}
        #drift notebook tab:checked label,#drift #accent {{color:{accent};font-weight:600;}}
        #drift vte-terminal {{padding:12px;}}
        #drift #title {{font-weight:700;font-size:1.28em;}}
        #drift #heading {{color:{ink};font-weight:600;font-size:1.06em;}}
        #drift #rail {{background:alpha({ink},.04);border-radius:{min(radius,13)}px;padding:8px;}}
        #drift button#nav,#drift button#active,#drift button#tool {{border:1px solid transparent;background:transparent;padding:5px 8px;color:{ink};}}
        #drift button#nav:hover,#drift button#tool:hover {{background:alpha({ink},.11);}}
        #drift button#active {{background:alpha({accent},.18);}}
        #drift button#active label,#drift button#active image {{color:{accent};font-weight:600;}}
        #drift button#nav:focus,#drift button#tool:focus,#drift button#active:focus {{border-color:{accent};}}
        #drift button:disabled {{opacity:.46;}}
        #drift button image,#drift entry image {{color:{ink};}}
        #drift treeview.view {{background:transparent;color:{ink};border:none;}}
        #drift treeview.view:selected {{background:alpha({accent},.25);color:{ink};}}
        #drift treeview.view:hover {{background:alpha({ink},.1);}}
        #drift treeview header button {{background:{top};border:0;border-radius:0;padding:4px;}}
        #drift treeview header button label {{color:{muted};}}
        #drift switch {{background:alpha({ink},.18);border:1px solid alpha({ink},.20);}}
        #drift switch slider {{background:{muted};border:none;}}
        #drift switch:checked {{background:{accent};}}
        #drift switch:checked slider {{background:{contrast};}}
        #drift #muted {{color:{muted};font-size:.93em;}}
        #drift #metric {{font-size:1.65em;font-weight:600;}}
        #drift #card {{background:alpha({ink},.034);border:1px solid alpha({ink},.09);border-radius:{min(radius,12)}px;padding:12px;}}
        #drift button,#drift entry {{background:alpha({ink},.08);border:1px solid alpha({ink},.13);border-radius:{min(radius,7)}px;padding:5px 10px;}}
        #drift button:hover,#drift row:hover {{background:alpha({accent},.2);}}
        #drift button:focus,#drift entry:focus {{border-color:{accent};}}
        #drift #primary,#drift progress {{background:{accent};}}
        #drift #primary label {{color:{contrast};font-weight:700;}}
        #drift list,#drift textview,#drift textview text,#drift viewport {{background:transparent;}}
        #drift row {{padding:7px;border-radius:9px;}}
        #drift row:selected {{background:alpha({accent},.24);}}
        #drift selection {{background:{accent};color:{contrast};}}
        #drift trough {{background:alpha({ink},.12);}}
        #drift progress,#drift trough {{min-height:7px;border-radius:7px;border:none;}}
        """.encode())
