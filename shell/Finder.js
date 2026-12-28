// No command interpreter or history. Entries come from the desktop session.
function workspaceName(w) {
    return w ? w.name || "Workspace " + w.idx : "Window"
}

function matches(query, apps, windows, spaces, actions) {
    const input = query.trim().toLowerCase()
    const mode = input[0] === "@" || input[0] === ">" ? input[0] : ""
    const text = input.slice(mode.length).trim()
    const words = text.split(/\s+/)
    const results = []
    function offer(item, extra, priority) {
        const label = item.name.toLowerCase()
        const haystack = [label,item.detail,extra].join(" ").toLowerCase()
        if (!words.every(word => haystack.includes(word))) return
        const rank = !text || label === text ? 0 : label.startsWith(text) ? 1 :
            label.includes(text) ? 2 : words.every(word => label.includes(word)) ? 3 : 4
        item.score = rank * 10 + priority
        item.order = results.length
        results.push(item)
    }
    if (mode !== ">") {
        for (const w of windows) {
            const space = spaces.find(ws => ws.id === w.workspace_id)
            offer({kind:"Window",key:"w"+w.id,name:w.title || w.app_id || "Untitled",
                detail:workspaceName(space),target:w.id,icon:"\uf2d0"},w.app_id,1)
        }
    }
    if (!mode) {
        for (const app of apps)
            offer({kind:"App",key:"a"+app.id,name:app.name,detail:app.detail,
                entry:app.entry,icon:app.icon,source:app.source},app.keywords,0)
    }
    if (mode !== "@") {
        for (const action of actions)
            offer({kind:"Action",key:"d"+action[0],name:action[1],detail:action[2],
                target:action[0],icon:action[3]},action[4],2)
        for (const space of spaces)
            offer({kind:"Workspace",key:"s"+space.id,name:workspaceName(space),
                detail:"Switch workspace",target:space.idx,icon:"\uf009"},"go desktop",3)
    }
    return results.sort((a,b) => a.score-b.score || a.order-b.order)
}
