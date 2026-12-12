// Extends omp's hardcoded 2s clipboard-helper timeout. The broker may keep a
// wl-paste request open while the user answers a Vicinae approval popup.
const realSpawn = Bun.spawn;
const realSetTimeout = globalThis.setTimeout;
let pendingClipboard = false;

Bun.spawn = function (cmd, ...rest) {
  if (Array.isArray(cmd) && cmd[0] === "wl-paste") {
    pendingClipboard = true;
    const reset = () => {
      pendingClipboard = false;
    };
    if (typeof queueMicrotask === "function") queueMicrotask(reset);
    else Promise.resolve().then(reset);
  }
  return realSpawn.call(Bun, cmd, ...rest);
};

globalThis.setTimeout = function (fn, ms, ...args) {
  if (pendingClipboard) {
    pendingClipboard = false;
    if (typeof ms === "number") ms = Math.max(ms, 150000);
  }
  return realSetTimeout(fn, ms, ...args);
};
