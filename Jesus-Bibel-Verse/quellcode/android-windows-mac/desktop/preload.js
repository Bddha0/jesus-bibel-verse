const { contextBridge, ipcRenderer } = require('electron');
contextBridge.exposeInMainWorld('desktop', {
  state: () => ipcRenderer.invoke('state'),
  set: (k, v) => ipcRenderer.invoke('set', k, v),
  win: a => ipcRenderer.send('win', a),
  open: u => ipcRenderer.send('open', u),
  size: (w, h) => ipcRenderer.send('wsize', w, h),
  update: url => ipcRenderer.invoke('update', url),
  onUpdProgress: cb => ipcRenderer.on('upd-progress', (_e, p) => cb(p)),
  wdg: (a, k) => ipcRenderer.invoke('wdg', a, k),
  bible: u => ipcRenderer.send('bible', u),
  icon: n => ipcRenderer.invoke('icon', n),
  wallpaper: d => ipcRenderer.invoke('wallpaper', d),
  onOpen: cb => ipcRenderer.on('open-page', (_e, p) => cb(p)),
  onMode: cb => ipcRenderer.on('mode', (_e, m) => cb(m))
});
