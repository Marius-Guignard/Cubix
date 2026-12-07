const { app, BrowserWindow, Menu, globalShortcut, ipcMain } = require('electron');
const path = require('path');
const fs = require('fs');
const https = require('https');
const { pathToFileURL } = require('url');
const CDN = 'https://cdnjs.cloudflare.com/ajax/libs/three.js/r128/three.min.js';
const REMOTE = 'https://raw.githubusercontent.com/Marius-Guignard/Cubix/main/index.html';
// ---- Dossier "World" : à côté de l'appli installée (ex. E:\AppData\Cubix\World) ----
let worldDirCache = null;
function worldDir() {
  if (worldDirCache) return worldDirCache;
  const base = app.isPackaged ? path.dirname(app.getPath('exe')) : __dirname;
  const tries = [path.join(base, 'World'), path.join(app.getPath('userData'), 'World')];
  for (const d of tries) {
    try { fs.mkdirSync(d, { recursive: true }); fs.accessSync(d, fs.constants.W_OK); worldDirCache = d; return d; } catch (e) {}
  }
  worldDirCache = tries[1];
  return worldDirCache;
}
function safeName(n) {
  const b = path.basename(String(n || ''));
  return /^[^\\/:*?"<>|]+\.json$/i.test(b) ? b : null;
}
ipcMain.on('fs-dir', (e) => { e.returnValue = worldDir(); });
ipcMain.on('fs-readall', (e) => {
  const out = [];
  try {
    const d = worldDir();
    for (const f of fs.readdirSync(d)) {
      if (!safeName(f)) continue;
      try { out.push({ name: f, data: fs.readFileSync(path.join(d, f), 'utf8') }); } catch (er) {}
    }
  } catch (er) {}
  e.returnValue = out;
});
ipcMain.on('fs-write', (e, name, data) => {
  try {
    const n = safeName(name); if (!n || typeof data !== 'string') { e.returnValue = false; return; }
    const f = path.join(worldDir(), n), tmp = f + '.tmp';
    fs.writeFileSync(tmp, data); fs.renameSync(tmp, f);
    e.returnValue = true;
  } catch (er) { e.returnValue = false; }
});
ipcMain.on('fs-remove', (e, name) => {
  try { const n = safeName(name); if (n) fs.unlinkSync(path.join(worldDir(), n)); e.returnValue = true; }
  catch (er) { e.returnValue = false; }
});
function cacheFile() { return path.join(app.getPath('userData'), 'cubix-online.html'); }
function fetchText(url, ms) {
  return new Promise((resolve) => {
    let done = false;
    const end = (v) => { if (!done) { done = true; resolve(v); } };
    try {
      const req = https.get(url + '?t=' + Date.now(), { headers: { 'Cache-Control': 'no-cache' } }, (res) => {
        if (res.statusCode !== 200) { res.resume(); return end(null); }
        let d = ''; res.setEncoding('utf8');
        res.on('data', (c) => d += c);
        res.on('end', () => end(d));
      });
      req.on('error', () => end(null));
      req.setTimeout(ms, () => { req.destroy(); end(null); });
    } catch (e) { end(null); }
  });
}
async function updateGame() {
  const t = await fetchText(REMOTE, 4000);
  if (t && t.length > 100000 && t.indexOf('</html>') > 0 && t.indexOf('THREE') > 0) {
    const local = t.split(CDN).join(pathToFileURL(path.join(__dirname, 'three.min.js')).href);
    try { fs.writeFileSync(cacheFile(), local); } catch (e) {}
  }
}
function createWindow() {
  const win = new BrowserWindow({
    width: 1280, height: 800, minWidth: 800, minHeight: 500,
    title: 'Cubix', backgroundColor: '#0b1020', autoHideMenuBar: true,
    icon: path.join(__dirname, 'icon.png'),
    webPreferences: { contextIsolation: true, nodeIntegration: false, backgroundThrottling: false, preload: path.join(__dirname, 'preload.js') }
  });
  Menu.setApplicationMenu(null);
  let f = path.join(__dirname, 'index.html');
  try { if (fs.existsSync(cacheFile())) f = cacheFile(); } catch (e) {}
  win.loadFile(f);
  win.webContents.on('before-input-event', (e, input) => {
    if (input.type !== 'keyDown') return;
    if (input.key === 'F11') { win.setFullScreen(!win.isFullScreen()); e.preventDefault(); }
    if (input.key === 'F12' && input.control) { win.webContents.toggleDevTools(); e.preventDefault(); }
  });
}
app.whenReady().then(async () => {
  worldDir();
  await updateGame();
  createWindow();
  app.on('activate', () => { if (BrowserWindow.getAllWindows().length === 0) createWindow(); });
});
app.on('window-all-closed', () => { app.quit(); });
