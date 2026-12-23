// Jesus – Bibel & Verse · Windows
const { app, BrowserWindow, ipcMain, shell, protocol, net, screen, session, systemPreferences } = require('electron');
const path = require('path');
const fs = require('fs');
const { pathToFileURL } = require('url');

protocol.registerSchemesAsPrivileged([{ scheme: 'app', privileges: { standard: true, secure: true, supportFetchAPI: true, corsEnabled: true } }]);

const stateFile = () => path.join(app.getPath('userData'), 'fenster.json');
let S = { full: { width: 1180, height: 780 }, widget: null, top: false, opacity: 1, autostart: false, widgetStart: false, mode: 'full' };
function loadState() { try { S = { ...S, ...JSON.parse(fs.readFileSync(stateFile(), 'utf8')) }; } catch {} }
function saveState() { try { fs.writeFileSync(stateFile(), JSON.stringify(S)); } catch {} }

let win;
function widgetBounds() {
  if (S.widget) return S.widget;
  const wa = screen.getPrimaryDisplay().workArea;
  return { width: 380, height: 230, x: wa.x + wa.width - 400, y: wa.y + 20 };
}
function setMode(mode) {
  if (!win) return;
  if (mode === 'widget') {
    if (S.mode === 'full' && !win.isMaximized()) S.full = win.getBounds();
    if (win.isMaximized()) win.unmaximize();
    win.setMinimumSize(280, 160);
    win.setBounds(widgetBounds());
  } else {
    if (S.mode === 'widget') S.widget = win.getBounds();
    win.setMinimumSize(420, 520);
    win.setBounds(S.full);
  }
  S.mode = mode; saveState();
  win.webContents.send('mode', mode);
}

function create() {
  // Mikrofon für „Sprechen“ mit der Bibel-KI erlauben
  session.defaultSession.setPermissionRequestHandler((_wc, perm, cb) => cb(perm === 'media' || perm === 'audioCapture'));
  session.defaultSession.setPermissionCheckHandler((_wc, perm) => perm === 'media' || perm === 'audioCapture');
  if (process.platform === 'darwin' && systemPreferences.askForMediaAccess) systemPreferences.askForMediaAccess('microphone').catch(() => {});
  loadState();
  if (!S.full || S.full.width < 600 || S.full.height < 450) S.full = { width: 1180, height: 780 };
  const startWidget = !!S.widgetStart; // sonst immer groß starten
  win = new BrowserWindow({
    ...(startWidget ? widgetBounds() : S.full),
    minWidth: 280, minHeight: 160, frame: false, transparent: true, backgroundColor: '#00000000',
    alwaysOnTop: S.top, show: false, icon: path.join(__dirname, 'web', 'icon.png'), title: 'Jesus – Bibel & Verse',
    webPreferences: { preload: path.join(__dirname, 'preload.js'), contextIsolation: true, nodeIntegration: false }
  });
  if (S.top) win.setAlwaysOnTop(true, 'floating');
  win.setOpacity(S.opacity || 1);
  S.mode = startWidget ? 'widget' : 'full';
  win.loadURL('app://bundle/index.html');
  win.once('ready-to-show', () => { win.show(); if (S.mode === 'widget') win.webContents.send('mode', 'widget'); });
  const remember = () => { if (!win || win.isMaximized() || win.isMinimized()) return; if (S.mode === 'widget') S.widget = win.getBounds(); else S.full = win.getBounds(); saveState(); };
  win.on('resized', remember); win.on('moved', remember);
  win.webContents.setWindowOpenHandler(({ url }) => { shell.openExternal(url); return { action: 'deny' }; });
}

if (!app.requestSingleInstanceLock()) app.quit();
app.on('second-instance', () => { if (win) { if (win.isMinimized()) win.restore(); win.focus(); } });

app.whenReady().then(() => {
  const root = path.join(__dirname, 'web');
  protocol.handle('app', req => {
    const u = new URL(req.url);
    const file = path.normalize(path.join(root, decodeURIComponent(u.pathname)));
    if (!file.startsWith(root)) return new Response('nein', { status: 403 });
    return net.fetch(pathToFileURL(file).toString());
  });
  ipcMain.handle('state', () => ({ top: S.top, opacity: S.opacity, autostart: app.getLoginItemSettings().openAtLogin, widgetStart: S.widgetStart, mode: S.mode }));
  ipcMain.handle('set', (_e, k, v) => {
    if (k === 'top') { S.top = !!v; win.setAlwaysOnTop(S.top, 'floating'); }
    if (k === 'opacity') { S.opacity = Math.min(1, Math.max(0.4, +v)); win.setOpacity(S.opacity); }
    if (k === 'autostart') { app.setLoginItemSettings({ openAtLogin: !!v }); }
    if (k === 'widgetStart') { S.widgetStart = !!v; }
    saveState(); return true;
  });
  ipcMain.on('win', (_e, a) => {
    if (!win) return;
    if (a === 'min') win.minimize();
    else if (a === 'max') { if (win.isMaximized()) win.unmaximize(); else win.maximize(); }
    else if (a === 'close') win.close();
    else if (a === 'pin') { S.top = !S.top; win.setAlwaysOnTop(S.top, 'floating'); saveState(); }
    else if (a === 'widget') setMode('widget');
    else if (a === 'full') setMode('full');
  });
  ipcMain.on('wsize', (_e, w, h) => {
    if (!win || S.mode !== 'widget') return;
    const b = win.getBounds(), wa = screen.getDisplayMatching(b).workArea;
    const nb = { width: w, height: h, x: Math.min(b.x, wa.x + wa.width - w), y: Math.min(b.y, wa.y + wa.height - h) };
    win.setBounds(nb); S.widget = nb; saveState();
  });
  ipcMain.handle('update', async (_e, url) => {
    if (!/^https:\/\/(github\.com|objects\.githubusercontent\.com|release-assets\.githubusercontent\.com)\//.test(url)) return 'nein';
    const name = decodeURIComponent(url.split('/').pop()).replace(/[^\w.\- ]/g, '_');
    const file = path.join(app.getPath('downloads'), name);
    const res = await net.fetch(url);
    if (!res.ok) return 'Fehler ' + res.status;
    const total = +res.headers.get('content-length') || 0; let got = 0; const chunks = [];
    const reader = res.body.getReader();
    for (;;) { const { done, value } = await reader.read(); if (done) break; chunks.push(Buffer.from(value)); got += value.length;
      if (total && win) win.webContents.send('upd-progress', Math.round(got / total * 100)); }
    fs.writeFileSync(file, Buffer.concat(chunks));
    const err = await shell.openPath(file);
    if (err) return err;
    if (process.platform === 'win32') setTimeout(() => app.quit(), 1500);
    return 'ok';
  });
  ipcMain.on('open', (_e, u) => { if (/^https?:\/\//.test(u)) shell.openExternal(u); });
  create();
});
app.on('window-all-closed', () => app.quit());
