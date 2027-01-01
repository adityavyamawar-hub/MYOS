import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.UPower
import Quickshell.Services.SystemTray

ShellRoot {
    id: root
    property var windows: []
    property var workspaces: []
    property int current: -1
    property string link: "Checking"
    readonly property var battery: UPower.displayDevice
    readonly property string power: battery && battery.ready && battery.isPresent && battery.isLaptopBattery
        ? Math.round(battery.percentage * 100) + "%" : (UPower.onBattery ? "Battery" : "AC power")
    SystemClock { id: clock; precision: Tint.layout.seconds?SystemClock.Seconds:SystemClock.Minutes }
    function update(line) {
        if (!line) return
        const e = JSON.parse(line)
        if (e.WindowsChanged) windows = e.WindowsChanged.windows
        if (e.WindowOpenedOrChanged) {
            const win = e.WindowOpenedOrChanged.window
            windows = windows.filter(w => w.id !== win.id).concat([win])
        }
        if (e.WindowFocusChanged) {
            const id=e.WindowFocusChanged.id
            windows=windows.map(w=>Object.assign({},w,{is_focused:w.id===id}))
        }
        if (e.WindowClosed) windows = windows.filter(w => w.id !== e.WindowClosed.id)
        if (e.WorkspacesChanged) {
            const all = e.WorkspacesChanged.workspaces.slice().sort((a,b) => a.idx - b.idx)
            const here = all.find(w => w.is_focused)
            if (here) current = here.id
            workspaces = all
        } else if (e.WorkspaceActivated && e.WorkspaceActivated.focused) {
            current = e.WorkspaceActivated.id
        } else if (e.WorkspaceActiveWindowChanged) {
            const change = e.WorkspaceActiveWindowChanged
            workspaces = workspaces.map(w => w.id === change.workspace_id ?
                Object.assign({}, w, {active_window_id:change.active_window_id}) : w)
        }
    }
    Socket {
        id: events
        path: Quickshell.env("NIRI_SOCKET")
        connected: true
        onConnectedChanged: {
            if (connected) { write(JSON.stringify("EventStream") + "\n"); flush() }
            else reconnect.restart()
        }
        parser: SplitParser { onRead: line => root.update(line) }
    }
    Timer { id: reconnect; interval: 1500; onTriggered: events.connected = true }
    Process {
        id: route
        command: ["ip", "-j", "route", "show", "default"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: {
                const routes = JSON.parse(text || "[]").filter(r => r.dev && !(r.flags || []).includes("linkdown"))
                const name = routes.length ? routes[0].dev : ""
                root.link = !name ? "Offline" : /^wl/.test(name) ? "Wi-Fi" : /^(en|eth)/.test(name) ? "Wired" : name
            }
        }
    }
    Process {
        id: monitor
        command: ["ip","monitor","link","address","route"]
        running: true
        stdout: SplitParser { onRead: line => debounce.restart() }
        onExited: retry.restart()
    }
    Timer { id: debounce; interval: 220; onTriggered: route.running = true }
    Timer { id: retry; interval: 5000; onTriggered: { monitor.running = true; route.running = true } }
    property bool recording: false
    Process {
        running:true
        command:["systemctl","--user","is-active","drift-record"]
        onExited: code => root.recording=code===0
    }
    function showPrefs(page) {
        if (prefs.visible && prefs.page===page) { prefs.visible=false; return }
        prefs.choose(page)
        if (!prefs.visible) openPanel(prefs)
    }
    IpcHandler {
        target: "drift"
        function context(): void { root.openPanel(null); contextMenu.showAt(14, Tint.layout.swap ? contextMenu.screen.height - 345 : 50, true) }
        function preferences(section:string): void { root.showPrefs(section) }
        function recordingChanged(active:bool): void { root.recording=active; if (prefs.visible) prefs.refresh() }
        function toggle(): void { root.openPanel(launcher) }
        function askLogout(): void { root.openPanel(null); logout.mode="logout"; logout.visible=true }
        function history(): void { root.openPanel(alerts) }
        function clearAlerts(): void { alerts.clearAll() }
        function volume(delta: int): void { levels.setVolume(levels.volume + delta) }
        function mute(): void { levels.mute() }
        function brightness(delta: int): void { levels.setLight((levels.pending<0?levels.light:levels.pending)+delta) }
        function board(): void { root.openPanel(boardPanel) }
        function home(): void { root.openPanel(welcome) }
        function settings(): void { root.openPanel(controls) }
        function network(): void { if (!controls.visible) root.openPanel(controls); controls.page="wifi" }
        function status(): string {
            return JSON.stringify({ panel:prefs.visible?prefs.page:'', recording:root.recording, settings:controls.visible, protectedLogin:root.protectedLogin, volume:levels.volume, light:levels.light, osd:levels.visible, alerts:alerts.log.length, unread:alerts.unread, quiet:alerts.quiet, history:alerts.visible, workspace:root.current, link:root.link, power:root.power,
                dashboard:welcome.visible, launcher:launcher.visible, results:launcher.count, tray:SystemTray.items.values.length, time:Qt.formatDateTime(clock.date,"hh:mm") })
        }
    }
    readonly property bool protectedLogin: Quickshell.env("MYOS_PROTECTED") === "1"
    readonly property var activeSpaces: workspaces.filter(w => w.name || w.id === current || w.active_window_id != null)
    function dispatch(key) {
        if (key==="quiet") alerts.silence()
        else if (key==="center") openPanel(controls)
        else if (key==="alerts") openPanel(alerts)
        else if (key==="desktop") Quickshell.execDetached(["drift-settings","--desktop"])
        else if (key==="niri") Quickshell.execDetached(["drift-settings","--niri"])
        else if (key==="style") Quickshell.execDetached(["drift-studio"])
        else if (key==="dock") Quickshell.execDetached(["drift-dock"])
        else if (key==="mode") Quickshell.execDetached(["drift-theme","mode","toggle"])
        else if (key==="board") openPanel(boardPanel)
        else if (key==="overview") Quickshell.execDetached(["niri","msg","action","toggle-overview"])
    }
    function openPanel(which) {
        contextMenu.visible = false
        if (logout.visible) return
        const panels=[launcher,alerts,controls,prefs,welcome,boardPanel]
        for (const panel of panels) if (panel!==which) panel.visible=false
        if (which) which.visible=!which.visible
    }
    Preferences {
        id:prefs
        controls:controls
        levels:levels
        protectedLogin:root.protectedLogin
        power:root.power
        onQuick:key=>{root.openPanel(controls);controls.page=key}
        onRecording:value=>root.recording=value
    }
    Controls {
        notifications:alerts
        onAllSettings:{root.openPanel(null);Quickshell.execDetached(["drift-settings"])}
        id:controls
        levels:levels
        power:root.power
        link:root.link
        protectedLogin:root.protectedLogin
        onSession:action=>{
            root.openPanel(null)
            if (action==="lock") Quickshell.execDetached(["/usr/bin/drift-lock"])
            else { logout.mode=action; logout.visible=true }
        }
    }
    Levels { id: levels }
    Alerts { id: alerts; link:root.link }
    Logout { id: logout }
    ContextMenu { id: contextMenu }
    Backdrop {}
    Board { id:boardPanel; spaces:root.activeSpaces; windows:root.windows; current:root.current }
    Wallpaper {
        stamp:clock.date; network:root.link; power:root.power
        workspace:root.activeSpaces.find(w=>w.id===root.current)?.name || "Desktop"
        windowCount:root.windows.filter(w=>w.workspace_id===root.current).length
        onContext: (px, py) => { root.openPanel(null); contextMenu.showAt(px, py, false) }
    }
    Welcome {
        spaces:root.activeSpaces; windows:root.windows; current:root.current
        quiet:alerts.quiet; unread:alerts.unread; link:root.link; power:root.power
        onQuietToggle:alerts.silence()
        onHistory:root.openPanel(alerts)
        id:welcome; visible:false; onDismiss:visible=false; stamp:clock.date; protectedLogin:root.protectedLogin
        onApps:root.openPanel(launcher)
        onCenter:root.openPanel(controls)
    }
    Dock {
        windows: root.windows
        visible: Tint.layout.dock!==false
        onApps:root.openPanel(launcher)
        onCenter:Quickshell.execDetached(["drift-settings"])
        onPower: { root.openPanel(null); logout.mode="power"; logout.visible=true }
    }
    Launcher {
        id: launcher
        spaces:root.activeSpaces; windows:root.windows; quiet:alerts.quiet
        onPerform:key=>root.dispatch(key)
    }
    Bar {
        focusedWindow:root.windows.find(w=>w.is_focused) || null
        levels:levels
        onBoard:root.openPanel(boardPanel)
        onContext: (px, py) => { root.openPanel(null); contextMenu.showAt(px, py, true) }
        visible: Tint.layout.bar!==false
        recording:root.recording
        onStopRecording: Quickshell.execDetached(["systemctl","--user","stop","drift-record"])
        unread: alerts.unread
        onHome: if (Tint.layout.welcome!==false) root.openPanel(welcome)
        onHistory: root.openPanel(alerts)
        onSettings: root.openPanel(controls)
        onOpenLauncher: root.openPanel(launcher)
        model:root.activeSpaces
        active: root.current
        stamp: clock.date
        network: root.link
        power: root.power
    }
}
