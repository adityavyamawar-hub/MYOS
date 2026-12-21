import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.UPower
import Quickshell.Services.SystemTray

ShellRoot {
    id: root
    property var workspaces: []
    property int current: -1
    property string link: "Checking"
    readonly property var battery: UPower.displayDevice
    readonly property string power: battery && battery.ready && battery.isPresent && battery.isLaptopBattery
        ? Math.round(battery.percentage * 100) + "%" : (UPower.onBattery ? "Battery" : "AC power")
    SystemClock { id: clock; precision: SystemClock.Minutes }
    function update(line) {
        if (!line) return
        const e = JSON.parse(line)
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
    IpcHandler {
        target: "drift"
        function toggle(): void { root.openPanel(launcher) }
        function askLogout(): void { root.openPanel(null); logout.mode="logout"; logout.visible=true }
        function history(): void { root.openPanel(alerts) }
        function clearAlerts(): void { alerts.clearAll() }
        function volume(delta: int): void { levels.setVolume(levels.volume + delta) }
        function mute(): void { levels.mute() }
        function brightness(delta: int): void { levels.setLight((levels.pending<0?levels.light:levels.pending)+delta) }
        function home(): void { root.openPanel(null); root.showWelcome=!root.showWelcome }
        function settings(): void { root.openPanel(controls) }
        function network(): void { if (!controls.visible) root.openPanel(controls); controls.page="wifi" }
        function status(): string {
            return JSON.stringify({ settings:controls.visible, protectedLogin:root.protectedLogin, volume:levels.volume, light:levels.light, osd:levels.visible, alerts:alerts.log.length, unread:alerts.unread, history:alerts.visible, workspace:root.current, link:root.link, power:root.power,
                launcher:launcher.visible, results:launcher.count, tray:SystemTray.items.values.length, time:Qt.formatDateTime(clock.date,"hh:mm") })
        }
    }
    readonly property bool protectedLogin: Quickshell.env("MYOS_PROTECTED") === "1"
    function openPanel(which) {
        if (logout.visible) return
        const panels=[launcher,alerts,controls]
        for (const panel of panels) if (panel!==which) panel.visible=false
        if (which) which.visible=!which.visible
    }
    Controls {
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
    Alerts { id: alerts }
    Logout { id: logout }
    Wallpaper {}
    property bool showWelcome: true
    Welcome {
        visible: root.showWelcome && !(root.workspaces.find(w=>w.id===root.current)?.active_window_id) && !launcher.visible
        id:welcome; onDismiss:root.showWelcome=false; stamp:clock.date; protectedLogin:root.protectedLogin
        onApps:root.openPanel(launcher)
        onCenter:root.openPanel(controls)
    }
    Dock {
        onApps:root.openPanel(launcher)
        onCenter:root.openPanel(controls)
        onPower: { root.openPanel(null); logout.mode="power"; logout.visible=true }
    }
    Launcher { id: launcher }
    Bar {
        unread: alerts.unread
        onHome: root.showWelcome=!root.showWelcome
        onHistory: root.openPanel(alerts)
        onSettings: root.openPanel(controls)
        onOpenLauncher: root.openPanel(launcher)
        model: root.workspaces.filter(w => w.name || w.id === root.current || w.active_window_id != null)
        active: root.current
        stamp: clock.date
        network: root.link
        power: root.power
    }
}
