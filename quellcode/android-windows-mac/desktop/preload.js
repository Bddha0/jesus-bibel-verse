const { contextBridge, ipcRenderer } = require('electron');
contextBridge.exposeInMainWorld('desktop', {
  state: () => ipcRenderer.invoke('state'),
  set: (k, v) => ipcRenderer.invoke('set', k, v),
  win: a => ipcRenderer.send('win', a),
  open: u => ipcRenderer.send('open', u),
  size: (w, h) => ipcRenderer.send('wsize', w, h),
  update: url => ipcRenderer.invoke('update', url),
  onUpdProgress: cb => ipcRenderer.on('upd-progress', (_e, p) => cb(p)),
  onMode: cb => ipcRenderer.on('mode', (_e, m) => cb(m))
});
