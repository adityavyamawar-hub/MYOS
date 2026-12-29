"""Drift's unprivileged, dedicated Wayland setup session."""
import json
import os
from pathlib import Path
import socket
import subprocess
import sys
import threading

import gi
gi.require_version("Gtk", "3.0")
from gi.repository import Gtk, Gdk, GLib, Pango

sys.path.insert(0, str(Path(__file__).resolve().parent))
from policy import account, LANGUAGES, KEYS, ZONES, SOCKET

CSS = b"""
window {background: #10202a url("file:///usr/share/myos-drift/north-point.png") center / cover;}
#card {background: rgba(13,33,43,.97); border: 1px solid rgba(255,255,255,.21);
       border-radius: 18px; padding: 26px;}
label {color: #f3f5ec; font: 15px "Adwaita Sans";}
#title {font-size: 29px; font-weight: bold;}
#brand {color:#ffb199; font-weight:bold; letter-spacing:2px; font-size:13px;}
#sub {color:#c0d4d8; font-size:14px;}
#error {color:#ffc0a5; font-size:14px;}
entry, button, combobox button {background:#1f3945; color:#f7f6f0; border:1px solid #41606b;
    box-shadow:none; text-shadow:none; border-radius:9px; min-height:30px; padding:3px 12px;}
entry:focus, button:focus {border-color:#ffb199;}
button:hover {background:#315361;}
button#next {background:#ffb199; color:#172934; font-weight:bold; padding:4px 23px;}
button#next label {color:#172934; font-weight:bold;}
button#next:hover {background:#ffcab8;}
button:disabled {opacity:.55;}
trough {background:#32505d; min-height:5px; border:0;}
progress {background:#ffb199; min-height:5px; border:0;}
menu, menuitem {background:#172d39; color:#f7f6f0;}
menuitem:hover {background:#355460;}
"""


def label(text, kind=""):
    w = Gtk.Label(label=text, xalign=0)
    w.set_name(kind)
    w.set_line_wrap(True)
    w.set_line_wrap_mode(Pango.WrapMode.WORD_CHAR)
    w.set_max_width_chars(60)
    return w


def selector(choices, active):
    widget = Gtk.ComboBoxText()
    for key, text in choices.items():
        widget.append(key, text)
    widget.set_active_id(active)
    return widget


class Setup(Gtk.Window):
    def __init__(self):
        super().__init__(title="Install MyOS Drift")
        self.set_decorated(False)
        self.connect("delete-event", lambda *_: True)
        provider = Gtk.CssProvider()
        provider.load_from_data(CSS)
        Gtk.StyleContext.add_provider_for_screen(Gdk.Screen.get_default(), provider, 800)
        Gtk.Settings.get_default().set_property("gtk-application-prefer-dark-theme", True)
        self.connect("key-press-event", self.shortcut)
        self.busy = False
        self.connection = None
        self.disks = {}
        self.page = 0
        scroll = Gtk.ScrolledWindow()
        scroll.set_policy(Gtk.PolicyType.NEVER, Gtk.PolicyType.AUTOMATIC)
        self.add(scroll)
        self.card = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=13)
        self.card.set_name("card")
        self.card.set_size_request(514, -1)
        self.card.set_halign(Gtk.Align.CENTER)
        self.card.set_valign(Gtk.Align.CENTER)
        self.card.set_margin_top(10)
        self.card.set_margin_bottom(10)
        scroll.add(self.card)
        self.lang = selector(LANGUAGES, "en_US.UTF-8")
        self.layout = selector(KEYS, "0")
        self.zone = Gtk.Entry(text="UTC")
        completion = Gtk.EntryCompletion()
        data = Gtk.ListStore(str)
        for z in ZONES:
            data.append([z])
        completion.set_model(data)
        completion.set_text_column(0)
        completion.set_match_func(lambda c, key, it: key in data[it][0].casefold())
        self.zone.set_completion(completion)
        self.disk = Gtk.ComboBoxText()
        self.name = Gtk.Entry(placeholder_text="Full name")
        self.user = Gtk.Entry(placeholder_text="e.g. aditya")
        self.host = Gtk.Entry(text="myos")
        self.first = Gtk.Entry(visibility=False, max_length=128)
        self.again = Gtk.Entry(visibility=False, max_length=128)
        self.confirm = Gtk.Entry()
        for w in (self.first, self.again):
            w.set_input_purpose(Gtk.InputPurpose.PASSWORD)
        for w in (self.name, self.user, self.host, self.first, self.again, self.confirm, self.zone):
            w.connect("activate", self.advance)
        self.render()

    def shortcut(self, _, event):
        if self.busy:
            return True
        if event.keyval == Gdk.KEY_Escape and 0 < self.page <= 4:
            self.previous()
            return True
        if event.state & Gdk.ModifierType.MOD1_MASK and event.keyval == Gdk.KEY_Right and self.page < 4:
            self.advance()
            return True
        return False

    def append_row(self, item):
        self.card.pack_start(item, False, False, 0)

    def form(self, fields):
        grid = Gtk.Grid(column_spacing=18, row_spacing=8)
        for i, (title, w) in enumerate(fields):
            if w.get_parent():
                w.get_parent().remove(w)
            w.set_hexpand(True)
            caption = label(title, "sub")
            caption.set_mnemonic_widget(w)
            grid.attach(caption, 0, i, 1, 1)
            grid.attach(w, 1, i, 1, 1)
        self.append_row(grid)

    def previous(self, *_):
        self.page -= 1
        self.render()

    def poweroff(self, *_):
        subprocess.Popen(["systemctl", "poweroff"])

    def discover(self):
        if self.connection:
            self.reader.close()
            self.connection.close()
        self.connection = socket.socket(socket.AF_UNIX)
        self.connection.settimeout(5)
        self.connection.connect(SOCKET)
        self.reader = self.connection.makefile("rb")
        self.disks = {d["name"]: d for d in json.loads(self.reader.readline())["disks"]}
        self.connection.settimeout(None)
        self.disk.remove_all()
        for name, d in self.disks.items():
            self.disk.append(name, f'/dev/{name}   ·   {d["size"]/2**30:g} GiB   ·   {d["serial"]}')
        if len(self.disks) == 1:
            self.disk.set_active(0)

    def render(self):
        for w in self.card.get_children():
            # GtkGrid destroys its children when its last reference is dropped.
            # Detach reusable entries first so Back and Review retain the data.
            if isinstance(w, Gtk.Grid):
                for field in w.get_children():
                    w.remove(field)
            self.card.remove(w)
        i = self.page
        self.append_row(label("MYOS    /    DRIFT     0.18" + (f"                         {i+1}  OF  5" if i < 5 else ""), "brand"))
        self.progress = Gtk.ProgressBar()
        self.progress.set_fraction(min(1, (i+1)/5) if i != 5 else 0)
        self.append_row(self.progress)
        self.append_row(label(["Welcome to Drift", "Region & keyboard", "Choose a virtual disk", "Create your account",
                        "Review installation", "Installing MyOS", "Your desktop is ready", "Setup stopped"][i], "title"))
        self.error = label("", "error")
        focus = None
        if i == 0:
            self.append_row(label("Set up MyOS in a VirtualBox virtual machine. You can go back and change your choices before installation."))
            self.append_row(label("You need a new 16–32 GiB SATA virtual disk and UEFI. No internet connection is required.", "sub"))
            self.append_row(label("On a real computer, restart and choose Safe start to try Drift from USB. No installation is available there.", "sub"))
        elif i == 1:
            self.form([("System language", self.lang), ("Time zone", self.zone), ("Desktop keyboard", self.layout)])
            self.append_row(label("Type a city and choose a match, such as Asia/Kolkata. Setup and password screens use US English. Translations vary by app.", "sub"))
            focus = self.lang
        elif i == 2:
            try:
                self.discover()
            except (OSError, ValueError):
                self.connection = None
                self.disks = {}
            if self.disks:
                self.form([("Install on", self.disk)])
                self.append_row(label("The entire selected disk will be used. The installer checks that every byte is empty before writing."))
                self.append_row(label("1 GiB EFI boot partition  ·  Remaining space for Btrfs\nPersonal files stay separate from system rollback.\nDisk encryption and dual boot are unavailable.", "sub"))
                focus = self.disk
            else:
                self.append_row(label("No eligible virtual disk found. Shut down and attach a new 16–32 GiB SATA disk to an EFI VirtualBox VM."))
                self.append_row(label("Physical drives, disks with partitions and mounted volumes are excluded. Never attach a raw host drive.", "sub"))
        elif i == 3:
            self.form([("Your name", self.name), ("Login name", self.user), ("Computer name", self.host),
                       ("Password", self.first), ("Repeat password", self.again)])
            self.append_row(label("This account can administer MyOS with its password. Use at least 10 characters. Sign-in is required.", "sub"))
            focus = self.name
        elif i == 4:
            name = self.disk.get_active_id()
            d = self.disks[name]
            self.append_row(label(f'/dev/{name}  ·  {d["size"]/2**30:g} GiB  ·  {d["serial"]}\n'
                           f'{self.user.get_text()} on {self.host.get_text()}   ·   {self.zone.get_text()}\n'
                           f'{self.lang.get_active_text()}   ·   {self.layout.get_active_text()}'))
            self.append_row(label("Use the whole blank disk for EFI and Btrfs. Once installation starts you cannot undo it.", "error"))
            self.confirm.set_text("")
            self.form([(f"Type INSTALL {name}", self.confirm)])
            focus = self.confirm
        elif i == 5:
            self.phase = label("Verifying your choices…")
            self.append_row(self.phase)
            self.append_row(label("Keep the VM running and the ISO attached. Copying files may take several minutes.", "sub"))
        elif i == 6:
            self.append_row(label("Shut down, remove the ISO from the virtual optical drive and start the VM from its disk."))
            self.append_row(label(f"Sign in as {self.user.get_text()} with your new password."))
        else:
            self.append_row(label(self.failure))
            self.append_row(label("For details, check journalctl -u drift-setup in the live VM. Start again with a blank virtual disk.", "sub"))
        if i != 5:
            self.append_row(self.error)
            row = Gtk.Box(spacing=8)
            self.append_row(row)
            if i < 5:
                cancel = Gtk.Button(label="Shut down")
                cancel.connect("clicked", self.poweroff)
                row.pack_start(cancel, False, False, 0)
            title = "Shut down" if i > 5 else "Install MyOS" if i == 4 else "Continue"
            if i == 2 and not self.disks:
                title = "Rescan"
            self.next = Gtk.Button(label=title)
            self.next.set_name("next")
            self.next.connect("clicked", self.advance)
            row.pack_end(self.next, False, False, 0)
            if 0 < i <= 4:
                back = Gtk.Button(label="Back")
                back.connect("clicked", self.previous)
                row.pack_end(back, False, False, 0)
            (focus or self.next).grab_focus()
        self.show_all()
        if i != 5:
            (focus or self.next).grab_focus()

    def advance(self, *_):
        if self.busy:
            return
        if self.page > 5:
            return self.poweroff()
        if self.page == 1 and self.zone.get_text() not in ZONES:
            return self.error.set_text("Choose a time zone from the list.")
        if self.page == 2:
            if not self.disks:
                return self.render()
            if not self.disk.get_active_id():
                return self.error.set_text("Select the disk you want to use.")
        if self.page == 3:
            if self.disk.get_active_id() not in self.disks:
                return self.error.set_text("Choose a disk again before continuing.")
            error = account(self.user.get_text(), self.name.get_text(), self.host.get_text(), self.first.get_text())
            if error:
                return self.error.set_text(error)
            if self.first.get_text() != self.again.get_text():
                return self.error.set_text("The passwords do not match.")
        if self.page == 4:
            name = self.disk.get_active_id()
            if self.confirm.get_text() != "INSTALL " + name:
                return self.error.set_text("Type the exact confirmation shown above.")
            request = dict(user=self.user.get_text(), full=self.name.get_text(), host=self.host.get_text(),
                           lang=self.lang.get_active_id(), zone=self.zone.get_text(), key=self.layout.get_active_id(),
                           sequence=str(self.disks[name]["disk-seq"]), confirm=self.confirm.get_text(),
                           password=self.first.get_text())
            self.first.set_text("")
            self.again.set_text("")
            self.busy = True
            threading.Thread(target=self.install, args=(request,), daemon=True).start()
        self.page += 1
        self.render()

    def install(self, request):
        try:
            self.connection.sendall(json.dumps(request).encode() + b"\n")
            request.clear()
            for line in self.reader:
                data = json.loads(line)
                GLib.idle_add(self.update_status, data)
                if data.get("done") or "error" in data:
                    return
        except (ValueError, OSError):
            pass
        GLib.idle_add(self.update_status, {"error": "Lost contact with the installer."})

    def update_status(self, data):
        if "progress" in data:
            self.progress.set_fraction(data["progress"]/100)
            self.phase.set_text(data["title"])
        else:
            self.busy = False
            self.failure = data.get("error", "")
            self.page = 7 if self.failure else 6
            self.render()
        return False


if __name__ == "__main__":
    if os.geteuid() != 1000:
        sys.exit("The setup window runs as the live user.")
    window = Setup()
    window.fullscreen()
    Gtk.main()
