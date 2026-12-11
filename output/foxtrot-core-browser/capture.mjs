import { spawn } from 'node:child_process';
import { createServer } from 'node:http';
import { basename, join } from 'node:path';
import { readFile, writeFile } from 'node:fs/promises';

import { setTimeout as delay } from 'node:timers/promises';

const root = new URL('.', import.meta.url).pathname;
const web = join(root, 'web');
const types = { html: 'text/html', js: 'text/javascript', wasm: 'application/wasm', pck: 'application/octet-stream' };
const server = createServer(async (request, response) => {
  const file = basename(new URL(request.url, 'http://localhost').pathname) || 'index.html';
  try {
    response.writeHead(200, { 'Content-Type': types[file.split('.').pop()] || 'application/octet-stream' });
    response.end(await readFile(join(web, file)));
  } catch {
    response.writeHead(404).end();
  }
});
await new Promise(resolve => server.listen(0, '127.0.0.1', resolve));
const profile = join(root, 'profile');
const chrome = spawn('/Applications/Google Chrome.app/Contents/MacOS/Google Chrome', [
  '--headless', '--no-first-run', '--no-default-browser-check', '--disable-background-networking',
  '--use-angle=swiftshader', '--enable-unsafe-swiftshader', '--mute-audio',
  '--remote-debugging-port=0', '--user-data-dir=' + profile, 'about:blank',
]);
let socket;
try {
  let target;
  for (let attempt = 0; attempt < 48 && !target; attempt++) {
    await delay(250);
    try {
      const [port] = (await readFile(join(profile, 'DevToolsActivePort'), 'utf8')).split('\n');
      [target] = await (await fetch('http://127.0.0.1:' + port + '/json/list')).json();
    } catch {}
  }
  if (!target) throw new Error('Chrome did not start');
  socket = new WebSocket(target.webSocketDebuggerUrl);
  await new Promise((resolve, reject) => { socket.onopen = resolve; socket.onerror = reject; });
  let nextId = 0;
  const pending = new Map();
  let error;
  socket.onmessage = event => {
    const message = JSON.parse(event.data);
    if (message.id) {
      const { resolve, reject } = pending.get(message.id);
      pending.delete(message.id);
      if (message.error) reject(message.error); else resolve(message.result);
    } else if (message.method === 'Runtime.exceptionThrown') {
      error = JSON.stringify(message.params.exceptionDetails);
    } else if (message.method === 'Runtime.consoleAPICalled') {
      const line = message.params.args.map(arg => arg.value ?? arg.description ?? '').join(' ');
      console.log(line);
      if (/SCRIPT ERROR|SHADER ERROR|^ERROR:/.test(line)) error = line;
    }
  };
  const send = (method, params = {}) => new Promise((resolve, reject) => {
    pending.set(++nextId, { resolve, reject });
    socket.send(JSON.stringify({ id: nextId, method, params }));
  });
  await send('Runtime.enable');
  await send('Page.enable');
  await send('Emulation.setDeviceMetricsOverride', { width: 1106, height: 876, deviceScaleFactor: 1, mobile: false });
  await send('Page.navigate', { url: 'http://127.0.0.1:' + server.address().port + '/index.html' });
  await delay(15000);
  async function capture(name) {
    if (error) throw new Error(error);
    const frame = await send('Page.captureScreenshot', { format: 'png' });
    await writeFile(join(root, name + '.png'), Buffer.from(frame.data, 'base64'));
  }
  async function key(code, key, keyCode) {
    const props = { code, key, windowsVirtualKeyCode: keyCode, nativeVirtualKeyCode: keyCode };
    await send('Input.dispatchKeyEvent', { type: 'keyDown', ...props });
    await send('Input.dispatchKeyEvent', { type: 'keyUp', ...props });
  }
  for (let level = 1; level <= 5; level++) {
    if (level > 1) { await key('Digit' + level, String(level), 48 + level); await delay(1200); }
    await capture('greybox-' + level);
    await key('KeyG', 'g', 71); await delay(900);
    await capture('artwork-' + level);
    await key('KeyG', 'g', 71); await delay(400);
  }
  for (const [label, width, height] of [['wide', 1440, 700], ['tall', 650, 1100]]) {
    await send('Emulation.setDeviceMetricsOverride', { width, height, deviceScaleFactor: 1, mobile: false });
    await delay(900);
    for (let level = 1; level <= 5; level++) {
      await key('Digit' + level, String(level), 48 + level); await delay(900);
      await capture(label + '-greybox-' + level);
      await key('KeyG', 'g', 71); await delay(700);
      await capture(label + '-artwork-' + level);
      await key('KeyG', 'g', 71); await delay(250);
    }
  }
  await send('Emulation.setDeviceMetricsOverride', { width: 1106, height: 876, deviceScaleFactor: 1, mobile: false });
  await key('Digit3', '3', 51); await delay(1000);
  await key('ArrowRight', 'ArrowRight', 39); await delay(1600);
  await capture('portal-moving');
  if (error) throw new Error(error);
  console.log('Captured greybox, artwork and movement.');
} finally {
  socket?.close();
  chrome.kill();
  server.closeAllConnections();
  server.close();
  setTimeout(() => process.exit(process.exitCode || 0), 3000);
}
