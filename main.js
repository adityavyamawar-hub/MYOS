const {app,BrowserWindow,nativeTheme,session} = require("electron")
const path = require("node:path")
app.enableSandbox()
let guide
app.whenReady().then(()=>{
    nativeTheme.themeSource="system"
    session.defaultSession.setPermissionRequestHandler((_web,_perm,callback)=>callback(false))
    guide=new BrowserWindow({
        width:660,height:720,minWidth:340,minHeight:350,autoHideMenuBar:true,
        title:"Drift · Live guide",show:false,
        backgroundColor:nativeTheme.shouldUseDarkColors?"#152939":"#e9f2f6",
        webPreferences:{nodeIntegration:false,contextIsolation:true,sandbox:true}
    })
    guide.webContents.setWindowOpenHandler(()=>({action:"deny"}))
    guide.webContents.on("will-navigate",event=>event.preventDefault())
    guide.once("ready-to-show",()=>guide.show())
    guide.loadFile(path.join(__dirname,"guide.html"))
})
app.on("window-all-closed",()=>app.quit())
