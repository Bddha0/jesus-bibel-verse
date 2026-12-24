// Jesus – Bibel & Verse · Windows
const { app, BrowserWindow, ipcMain, shell, protocol, net, screen, session, systemPreferences, Tray, Menu, nativeImage, powerSaveBlocker } = require('electron');
const { execFile } = require('child_process');
const path = require('path');
const fs = require('fs');
const { pathToFileURL } = require('url');

protocol.registerSchemesAsPrivileged([{ scheme: 'app', privileges: { standard: true, secure: true, supportFetchAPI: true, corsEnabled: true } }]);

const stateFile = () => path.join(app.getPath('userData'), 'fenster.json');
let S = { full: { width: 1180, height: 780 }, widget: null, top: false, opacity: 1, autostart: false, widgetStart: false, mode: 'full', widgets: {} };
function loadState() { try { S = { ...S, ...JSON.parse(fs.readFileSync(stateFile(), 'utf8')) }; } catch {} }
function saveState() { try { fs.writeFileSync(stateFile(), JSON.stringify(S)); } catch {} }

// Arbeitsspeicher sparen: Hauptfenster und alle Widgets teilen sich einen Prozess statt je einem eigenen
app.commandLine.appendSwitch('process-per-site');
app.commandLine.appendSwitch('autoplay-policy', 'no-user-gesture-required'); // damit der Wecker klingeln darf
app.commandLine.appendSwitch('disable-features', 'SpareRendererForSitePerProcess');

let win, tray, bibleWin, blocker = null, quitting = false;
const HIDDEN = process.argv.includes('--widgets');
const iconFile = n => path.join(__dirname, 'web', 'data', 'icons', (/^[a-z]+$/.test(n || '') ? n : 'standard') + '.png');

// ---------- Desktop-Widgets: jedes in einem eigenen kleinen Fenster ----------
const WK = { verse: [340, 210], calendar: [310, 370], tasks: [320, 210], rank: [300, 210], saying: [340, 210], fav: [340, 210], bible: [320, 300], picture: [300, 380], clock: [380, 270], day: [190, 200], weather: [320, 190], candle: [260, 300] };
const wins = {};
function openWidget(k) {
  if (!WK[k] || wins[k]) return;
  const wa = screen.getPrimaryDisplay().workArea, n = Object.keys(wins).length, [w, h] = WK[k];
  let b = S.widgets[k] || { x: wa.x + wa.width - w - 24 - 24 * (n % 3), y: wa.y + 24 + (n % 4) * 60, width: w, height: h };
  // Bildschirm abgesteckt? Dann zurück auf den sichtbaren Bereich
  const d = screen.getDisplayMatching(b).workArea;
  b = { ...b, x: Math.max(d.x, Math.min(b.x, d.x + d.width - 60)), y: Math.max(d.y, Math.min(b.y, d.y + d.height - 60)) };
  const x = wins[k] = new BrowserWindow({ x: b.x, y: b.y, width: b.width, height: b.height, minWidth: 150, minHeight: 110, frame: false, transparent: true, backgroundColor: '#00000000', hasShadow: false,
    skipTaskbar: true, maximizable: false, fullscreenable: false, minimizable: false, alwaysOnTop: !!b.top, show: false, icon: path.join(__dirname, 'web', 'icon.png'),
    webPreferences: { preload: path.join(__dirname, 'preload.js'), contextIsolation: true, nodeIntegration: false, spellcheck: false } });
  S.widgets[k] = { ...b }; saveState();
  x.loadURL('app://bundle/widget.html?k=' + k + '&id=' + k);
  if (b.top) x.setAlwaysOnTop(true, 'floating');
  x.once('ready-to-show', () => x.showInactive());
  const keep = () => { if (S.widgets[k] && !x.isDestroyed()) { S.widgets[k] = { ...S.widgets[k], ...x.getBounds() }; saveState(); } };
  x.on('moved', keep); x.on('resized', keep);
  x.on('closed', () => { delete wins[k]; });
  syncTray();
}
function closeWidget(k) { delete S.widgets[k]; saveState(); if (wins[k]) wins[k].close(); setTimeout(syncTray, 50); }
function showMain(page) {
  if (!win || win.isDestroyed()) create();
  if (S.mode === 'widget') setMode('full');
  const go = () => { win.show(); if (win.isMinimized()) win.restore(); win.focus(); if (page) win.webContents.send('open-page', page); };
  if (win.webContents.isLoading()) win.webContents.once('did-finish-load', () => setTimeout(go, 400)); else go();
}
// Symbol neben der Uhr, solange Widgets offen sind
function syncTray() {
  const need = Object.keys(S.widgets).length > 0 || !!S.alarm;
  if (need && !tray) {
    try {
      tray = new Tray(nativeImage.createFromPath(path.join(__dirname, 'web', 'icon.png')).resize({ width: 18, height: 18 }));
      const de = app.getLocale().startsWith('de'); tray.setToolTip('Jesus – Bibel & Verse');
      tray.setContextMenu(Menu.buildFromTemplate([{ label: de ? 'App öffnen' : 'Open app', click: () => showMain() }, { type: 'separator' }, { label: de ? 'Beenden' : 'Quit', click: () => { quitting = true; app.quit(); } }]));
      tray.on('click', () => showMain());
    } catch { tray = null; }
  } else if (!need && tray) { tray.destroy(); tray = null; }
}
// ---------- Fenstergröße: bleibt immer auf einem Bildschirm und behält ihre Größe ----------
let busy = 0;
const FULL = { width: 1180, height: 780 };
function fit(b, minW, minH) {
  if (!b || !(b.width > 0) || !(b.height > 0)) b = { ...FULL };
  const p = screen.getPrimaryDisplay(), a = (Number.isFinite(b.x) && Number.isFinite(b.y) ? screen.getDisplayMatching(b) : p).workArea;
  const width = Math.round(Math.min(Math.max(b.width, minW), a.width)), height = Math.round(Math.min(Math.max(b.height, minH), a.height));
  const x = Number.isFinite(b.x) ? b.x : a.x + (a.width - width) / 2, y = Number.isFinite(b.y) ? b.y : a.y + (a.height - height) / 2;
  return { width, height, x: Math.round(Math.max(a.x, Math.min(x, a.x + a.width - width))), y: Math.round(Math.max(a.y, Math.min(y, a.y + a.height - height))) };
}
// Während die App selbst das Fenster verschiebt, wird nichts gemerkt. Bei Monitoren mit verschiedener
// Skalierung rechnet Windows die Größe beim Wechsel um, deshalb wird danach noch einmal nachgesetzt.
function place(b) {
  if (!win) return; busy++; win.setBounds(b);
  const again = () => { if (!win || win.isDestroyed()) return; const c = win.getBounds(); if (['x', 'y', 'width', 'height'].some(k => Math.abs(c[k] - b[k]) > 2)) win.setBounds(b); };
  setTimeout(again, 60); setTimeout(again, 220); setTimeout(() => { busy--; }, 500);
}
function toggleMax() { if (!win) return; if (S.max) { S.max = false; place(fit(S.full, 600, 450)); } else { S.full = win.getBounds(); S.max = true; place({ ...screen.getDisplayMatching(S.full).workArea }); } saveState(); }
function widgetBounds() {
  if (S.widget && S.widget.width <= 760 && S.widget.height <= 760) return fit(S.widget, 280, 160);
  const wa = screen.getPrimaryDisplay().workArea;
  return { width: 380, height: 230, x: wa.x + wa.width - 400, y: wa.y + 20 };
}
function setMode(mode) {
  if (!win) return;
  if (mode === 'widget') {
    if (S.mode === 'full' && !S.max && !busy) S.full = win.getBounds();
    S.mode = mode; S.max = false; win.setMinimumSize(280, 160); place(widgetBounds());
  } else {
    if (S.mode === 'widget' && !busy) S.widget = win.getBounds();
    S.mode = mode; S.max = false; win.setMinimumSize(420, 520); S.full = fit(S.full, 600, 520); place(S.full);
  }
  saveState();
  win.webContents.send('mode', mode);
}

function create() {
  // Mikrofon für „Sprechen“ mit der Bibel-KI erlauben
  session.defaultSession.setPermissionRequestHandler((_wc, perm, cb) => cb(perm === 'media' || perm === 'audioCapture'));
  session.defaultSession.setPermissionCheckHandler((_wc, perm) => perm === 'media' || perm === 'audioCapture');
  if (process.platform === 'darwin' && systemPreferences.askForMediaAccess) systemPreferences.askForMediaAccess('microphone').catch(() => {});
  // Aus älteren Versionen kann eine Größe über mehrere Monitore gespeichert sein: dann neu anfangen
  const big = screen.getAllDisplays().every(d => !S.full || S.full.width > d.workArea.width + 8 || S.full.height > d.workArea.height + 8);
  if (big || S.full.width < 600 || S.full.height < 450) S.full = { ...FULL };
  S.full = fit(S.full, 600, 450); S.max = false;
  const startWidget = !!S.widgetStart; // sonst immer groß starten
  win = new BrowserWindow({
    ...(startWidget ? widgetBounds() : S.full),
    minWidth: 280, minHeight: 160, maximizable: false, frame: false, transparent: true, backgroundColor: '#00000000',
    alwaysOnTop: S.top, show: false, icon: path.join(__dirname, 'web', 'icon.png'), title: 'Jesus – Bibel & Verse',
    webPreferences: { preload: path.join(__dirname, 'preload.js'), contextIsolation: true, nodeIntegration: false, backgroundThrottling: !S.alarm }
  });
  if (S.top) win.setAlwaysOnTop(true, 'floating');
  win.setOpacity(S.opacity || 1);
  S.mode = startWidget ? 'widget' : 'full';
  win.loadURL('app://bundle/index.html');
  win.once('ready-to-show', () => { win.show(); if (S.mode === 'widget') win.webContents.send('mode', 'widget'); });
  // Fenster schließen: Widgets bleiben auf dem Desktop, das große Fenster gibt seinen Speicher ganz frei (Öffnen über das Symbol neben der Uhr)
  // Mit gestelltem Wecker bleibt die App unsichtbar im Hintergrund, sonst könnte er nicht klingeln
  win.on('close', e => { if (S.alarm && !quitting) { e.preventDefault(); win.hide(); syncTray(); } });
  win.on('closed', () => { win = null; });
  const remember = () => { if (!win || busy || S.max || win.isMinimized()) return; if (S.mode === 'widget') S.widget = win.getBounds(); else S.full = win.getBounds(); saveState(); };
  win.on('resized', remember); win.on('moved', remember);
  win.webContents.setWindowOpenHandler(({ url }) => { shell.openExternal(url); return { action: 'deny' }; });
}

if (!app.requestSingleInstanceLock()) app.quit();
app.on('second-instance', () => showMain());
app.on('activate', () => showMain());
app.on('before-quit', () => { quitting = true; });

app.whenReady().then(() => {
  loadState();
  const root = path.join(__dirname, 'web');
  protocol.handle('app', req => {
    const u = new URL(req.url);
    const file = path.normalize(path.join(root, decodeURIComponent(u.pathname)));
    if (!file.startsWith(root)) return new Response('nein', { status: 403 });
    // Videos brauchen Teilabrufe (Range), sonst können sie nicht nahtlos von vorn beginnen
    if (/\.mp4$/.test(file)) {
      return fs.promises.readFile(file).then(b => {
        const m = /bytes=(\d*)-(\d*)/.exec(req.headers.get('range') || ''), h = { 'content-type': 'video/mp4', 'accept-ranges': 'bytes' };
        if (!m) return new Response(b, { headers: { ...h, 'content-length': String(b.length) } });
        const a = m[1] ? +m[1] : Math.max(0, b.length - +m[2]), z = m[1] && m[2] ? Math.min(+m[2], b.length - 1) : b.length - 1;
        return new Response(b.subarray(a, z + 1), { status: 206, headers: { ...h, 'content-length': String(z - a + 1), 'content-range': `bytes ${a}-${z}/${b.length}` } });
      }).catch(() => new Response('', { status: 404 }));
    }
    return net.fetch(pathToFileURL(file).toString());
  });
  ipcMain.handle('state', () => ({ top: S.top, opacity: S.opacity, autostart: app.getLoginItemSettings(process.platform === 'win32' ? { args: S.autoArgs || [] } : {}).openAtLogin, widgetStart: S.widgetStart, mode: S.mode }));
  ipcMain.handle('set', (_e, k, v) => {
    if (k === 'top') { S.top = !!v; win.setAlwaysOnTop(S.top, 'floating'); }
    if (k === 'opacity') { S.opacity = Math.min(1, Math.max(0.4, +v)); win.setOpacity(S.opacity); }
    if (k === 'autostart') { const args = Object.keys(S.widgets).length ? ['--widgets'] : []; if (process.platform === 'win32') app.setLoginItemSettings({ openAtLogin: false, args: S.autoArgs || [] }); S.autoArgs = args; app.setLoginItemSettings({ openAtLogin: !!v, args }); }
    if (k === 'widgetStart') { S.widgetStart = !!v; }
    if (k === 'alarm') { S.alarm = !!v; if (win) win.webContents.setBackgroundThrottling(!S.alarm); syncTray(); }
    if (k === 'awake') { if (v && blocker === null) blocker = powerSaveBlocker.start('prevent-app-suspension'); else if (!v && blocker !== null) { powerSaveBlocker.stop(blocker); blocker = null; } return true; }
    saveState(); return true;
  });
  ipcMain.handle('wdg', (_e, a, k) => {
    if (a === 'list') return Object.keys(S.widgets);
    if (a === 'pinned') return !!(wins[k] && wins[k].isAlwaysOnTop());
    if (a === 'add') openWidget(k); else if (a === 'close') closeWidget(k); else if (a === 'open') showMain(String(k));
    else if (a === 'pin' && wins[k]) { const on = !wins[k].isAlwaysOnTop(); wins[k].setAlwaysOnTop(on, 'floating'); S.widgets[k].top = on; saveState(); return on; }
    return true;
  });
  ipcMain.handle('icon', (_e, n) => { const f = iconFile(n); if (!fs.existsSync(f)) return false; const im = nativeImage.createFromPath(f); if (process.platform === 'darwin') app.dock.setIcon(im); else if (win) win.setIcon(im); return true; });
  // Bild als Desktop-Hintergrund einstellen (nur auf Knopfdruck)
  ipcMain.handle('wallpaper', (_e, b64) => new Promise(done => {
    if (typeof b64 !== 'string' || b64.length > 6e7) return done('zu groß');
    const f = path.join(app.getPath('userData'), 'hintergrund-' + Date.now() + '.jpg');
    try { for (const o of fs.readdirSync(app.getPath('userData'))) if (/^hintergrund-\d+\.jpg$/.test(o)) fs.unlinkSync(path.join(app.getPath('userData'), o)); fs.writeFileSync(f, Buffer.from(b64, 'base64')); } catch (e) { return done(e.message); }
    const end = err => done(err ? 'Fehler' : 'ok');
    if (process.platform === 'win32') {
      const ps = "Add-Type -TypeDefinition 'using System.Runtime.InteropServices; public class W { [DllImport(\"user32.dll\", CharSet=CharSet.Unicode)] public static extern int SystemParametersInfo(int a, int b, string c, int d); }'; if ([W]::SystemParametersInfo(20, 0, $env:JBV_WP, 3) -eq 0) { exit 1 }";
      execFile('powershell.exe', ['-NoProfile', '-NonInteractive', '-EncodedCommand', Buffer.from(ps, 'utf16le').toString('base64')], { env: { ...process.env, JBV_WP: f }, windowsHide: true, timeout: 20000 }, end);
    } else if (process.platform === 'darwin') execFile('osascript', ['-e', 'on run a', '-e', 'tell application "System Events" to tell every desktop to set picture to (item 1 of a)', '-e', 'end run', f], { timeout: 20000 }, end);
    else done('nicht unterstützt');
  }));
  ipcMain.on('win', (_e, a) => {
    if (!win) return;
    if (a === 'min') win.minimize();
    else if (a === 'max') { if (S.mode === 'full') toggleMax(); }
    else if (a === 'front') { win.show(); if (win.isMinimized()) win.restore(); win.focus(); }
    else if (a === 'close') win.close();
    else if (a === 'pin') { S.top = !S.top; win.setAlwaysOnTop(S.top, 'floating'); saveState(); }
    else if (a === 'widget') setMode('widget');
    else if (a === 'full') setMode('full');
  });
  ipcMain.on('wsize', (_e, w, h) => {
    if (!win || S.mode !== 'widget') return;
    const b = win.getBounds(), wa = screen.getDisplayMatching(b).workArea;
    const nb = { width: w, height: h, x: Math.min(b.x, wa.x + wa.width - w), y: Math.min(b.y, wa.y + wa.height - h) };
    place(nb); S.widget = nb; saveState();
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
  // Luther 2017 und Schlachter 2000: eigenes kleines Lesefenster mit der offiziellen Seite
  ipcMain.on('bible', (_e, u) => {
    if (!/^https:\/\/www\.bibleserver\.com\//.test(u)) return;
    if (!bibleWin || bibleWin.isDestroyed()) {
      const a = win ? screen.getDisplayMatching(win.getBounds()).workArea : screen.getPrimaryDisplay().workArea, w = Math.min(760, a.width - 40), h = Math.min(860, a.height - 40);
      bibleWin = new BrowserWindow({ width: w, height: h, x: Math.round(a.x + (a.width - w) / 2), y: Math.round(a.y + (a.height - h) / 2), autoHideMenuBar: true, title: 'Bibel', icon: path.join(__dirname, 'web', 'icon.png'), webPreferences: { sandbox: true, contextIsolation: true, nodeIntegration: false, partition: 'persist:bibel' } });
      bibleWin.webContents.setWindowOpenHandler(({ url }) => { if (/^https?:/.test(url)) shell.openExternal(url); return { action: 'deny' }; });
      bibleWin.on('closed', () => { bibleWin = null; });
    }
    bibleWin.loadURL(u).catch(() => {}); bibleWin.show(); bibleWin.focus();
  });
  ipcMain.on('open', (_e, u) => { if (/^(https?|webcal):\/\//.test(u)) shell.openExternal(u); });
  // Autostart nur mit Widgets: das große Fenster gar nicht erst laden
  if (!(HIDDEN && Object.keys(S.widgets || {}).some(k => WK[k]))) create();
  Object.keys(S.widgets || {}).forEach(k => WK[k] ? openWidget(k) : delete S.widgets[k]);
});
app.on('window-all-closed', () => app.quit());
