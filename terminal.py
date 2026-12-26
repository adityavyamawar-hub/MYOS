import os,pwd
import gi
gi.require_version("Vte","2.91")
from gi.repository import Vte
from glass import Glass,G,Gdk,GLib,Pango,action,label,row,read
from drift_tools import options

def rgba(value,fallback):
    c=Gdk.RGBA()
    if not isinstance(value,str) or not c.parse(value):c.parse(fallback)
    return c

class Terminal(Glass):
    def __init__(self,app,start):
        super().__init__(app,"Terminal","Ctrl + Shift     T  Tab    /    C  Copy    /    V  Paste    /    W  Close")
        self.set_default_size(790,500)
        self.start=str(start)
        self.tabs=G.Notebook(scrollable=True)
        self.tabs.set_show_border(False)
        self.box.pack_start(self.tabs,True,True,0)
        action(self.top,"+ Tab",self.add_tab,True)
        bar=row(self.box)
        self.status=label(bar,"Local shell","muted",True)
        for name,fn in [("−",lambda:self.zoom(-.1)),("+",lambda:self.zoom(.1)),("Copy",self.copy),("Paste",self.paste),("Close tab",self.drop)]:
            action(bar,name,fn)
        self.connect("delete-event",self.guard)
        self.tabs.connect("switch-page",lambda _,t,i:GLib.idle_add(self.focus_term,t))
        self.add_tab()
    def focus_term(self,t):
        t.grab_focus()
        return False
    def active(self):return self.tabs.get_nth_page(self.tabs.get_current_page())
    def zoom(self,n):
        t=self.active()
        t.set_font_scale(max(.6,min(2,t.get_font_scale()+n)))
    def copy(self):self.active().copy_clipboard_format(Vte.Format.TEXT)
    def paste(self):self.active().paste_clipboard()
    def key(self,_,event):
        mask=Gdk.ModifierType.CONTROL_MASK|Gdk.ModifierType.SHIFT_MASK
        if event.state & mask==mask:
            fn={"t":self.add_tab,"c":self.copy,"v":self.paste,"w":self.drop}.get((Gdk.keyval_name(event.keyval) or "").lower())
            if fn:fn();return True
        return False
    def update_style(self):
        super().update_style()
        if hasattr(self,"tabs"):
            for t in self.tabs.get_children():self.paint(t)
    def paint(self,t):
        style=read(self.path/"style.json")
        fg=rgba(style.get("ink"),"#ecf5ff")
        bg=rgba(style.get("base"),"#102230")
        t.set_colors(fg,bg,[])
        t.set_color_cursor(rgba(style.get("accent"),"#91dedf"))
        size=options().get("font",12)
        if type(size)!=int or not 9<=size<=22:size=12
        t.set_font(Pango.FontDescription(f"Monospace {size}"))
    def add_tab(self):
        t=Vte.Terminal()
        t.set_scrollback_lines(10000)
        t.set_scroll_on_keystroke(True)
        self.paint(t)
        name=G.Label(label="Shell",ellipsize=Pango.EllipsizeMode.END,max_width_chars=22)
        t.connect("window-title-changed",lambda term:name.set_text(term.get_window_title() or "Shell"))
        t.connect("child-exited",self.exited)
        t.live=True
        n=self.tabs.append_page(t,name)
        self.tabs.set_tab_reorderable(t,True)
        t.show()
        self.tabs.set_current_page(n)
        t.grab_focus()
        shell=pwd.getpwuid(os.getuid()).pw_shell or "/usr/bin/bash"
        def started(term,pid,error,*_):
            if term is None:return
            if error:
                term.live=False
                self.status.set_text(str(error))
            else:self.status.set_text(os.path.basename(shell)+"   ·   "+self.start)
        t.spawn_async(Vte.PtyFlags.DEFAULT,self.start,[shell],None,GLib.SpawnFlags.DEFAULT,None,None,-1,None,started,None)
    def exited(self,t,_status):
        t.live=False
        n=self.tabs.page_num(t)
        if n>=0:self.tabs.remove_page(n)
        if self.tabs.get_n_pages()==0:self.close()
    def confirm(self):
        dialog=G.MessageDialog(transient_for=self,modal=True,message_type=G.MessageType.QUESTION,buttons=G.ButtonsType.NONE,text="Close running shell sessions?")
        dialog.format_secondary_text("Closing can interrupt commands and discard unsaved work.")
        dialog.add_buttons("Cancel",G.ResponseType.CANCEL,"Close",G.ResponseType.OK)
        dialog.set_default_response(G.ResponseType.CANCEL)
        ok=dialog.run()==G.ResponseType.OK
        dialog.destroy()
        return ok
    def guard(self,*_):
        return any(t.live for t in self.tabs.get_children()) and not self.confirm()
    def drop(self):
        t=self.active()
        if t and (not t.live or self.confirm()):
            n=self.tabs.page_num(t)
            if n>=0:self.tabs.remove_page(n)
            if self.tabs.get_n_pages()==0:self.close()
