// Exercise the packaged Electron launcher without overriding its storage flags.
const { app, safeStorage } = require('electron')
const { randomUUID } = require('node:crypto')
app.enableSandbox()
app.whenReady().then(() => {
  const available = safeStorage.isEncryptionAvailable()
  const backend = safeStorage.getSelectedStorageBackend()
  console.log('Electron', process.versions.electron, 'backend=' + backend, 'available=' + available)
  if (!available || backend !== 'gnome_libsecret') return app.exit(1)
  const dummy = randomUUID()
  const ok = safeStorage.decryptString(safeStorage.encryptString(dummy)) === dummy
  console.log('Electron round trip=' + ok)
  app.exit(ok ? 0 : 1)
}).catch(() => app.exit(1))
