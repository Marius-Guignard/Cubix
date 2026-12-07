const { contextBridge, ipcRenderer } = require('electron');
contextBridge.exposeInMainWorld('cubixFS', {
  dir: () => ipcRenderer.sendSync('fs-dir'),
  readAll: () => ipcRenderer.sendSync('fs-readall'),
  write: (name, data) => ipcRenderer.sendSync('fs-write', name, data),
  remove: (name) => ipcRenderer.sendSync('fs-remove', name)
});
