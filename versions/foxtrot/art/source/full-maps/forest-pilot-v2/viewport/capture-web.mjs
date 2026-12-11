import {spawn} from 'node:child_process';
import {createServer} from 'node:http';
import {mkdir, mkdtemp, readFile, writeFile} from 'node:fs/promises';
import {join, basename} from 'node:path';
import {tmpdir} from 'node:os';
import {setTimeout as delay} from 'node:timers/promises';

const [web, output, chromeBinary, pass = 'PASS: responsive camera routes',
  failure = 'Viewport review failed'] = process.argv.slice(2);
if (!web || !output || !chromeBinary) {
  throw new Error('Usage: node capture-web.mjs WEB_EXPORT FRAME_OUTPUT CHROME_BINARY');
}
await mkdir(output, {recursive: true});
const types = {html: 'text/html', js: 'text/javascript', wasm: 'application/wasm', png: 'image/png'};
const server = createServer(async (request, response) => {
  const file = basename(new URL(request.url, 'http://localhost').pathname) || 'index.html';
  try {
    const contents = await readFile(join(web, file));
    response.writeHead(200, {'Content-Type': types[file.split('.').pop()] || 'application/octet-stream'});
    response.end(contents);
  } catch {
    response.writeHead(404).end();
  }
});
await new Promise((resolve, reject) => {
  server.once('error', reject);
  server.listen(0, '127.0.0.1', resolve);
});
const profile = await mkdtemp(join(tmpdir(), 'foxtrot-review-chrome-'));
const chrome = spawn(chromeBinary, [
  '--headless', '--no-first-run', '--no-default-browser-check',
  '--disable-background-networking', '--use-angle=swiftshader', '--enable-unsafe-swiftshader',
  '--mute-audio', '--remote-debugging-port=0', '--user-data-dir=' + profile, 'about:blank',
]);
let socket;
try {
  let target;
  for (let attempt = 0; attempt < 48 && !target; attempt++) {
    await delay(250);
    try {
      const [port] = (await readFile(join(profile, 'DevToolsActivePort'), 'utf8')).split('\n');
      [target] = await (await fetch('http://127.0.0.1:' + port + '/json/list')).json();
    } catch {
      // Chrome writes the port file when its debugging server starts.
    }
  }
  if (!target) throw new Error('Chrome never made a debugging target available.');
  socket = new WebSocket(target.webSocketDebuggerUrl);
  await new Promise((resolve, reject) => {
    socket.onopen = resolve;
    socket.onerror = reject;
  });
  let nextId = 0;
  let verdict;
  const writes = [];
  const commands = new Map();
  socket.onmessage = event => {
    const message = JSON.parse(event.data);
    if (message.id) {
      const {resolve, reject} = commands.get(message.id);
      commands.delete(message.id);
      if (message.error) reject(message.error);
      else resolve(message.result);
    }
    if (message.method === 'Runtime.exceptionThrown') {
      console.error(message.params.exceptionDetails);
      verdict = false;
    }
    if (message.method !== 'Runtime.consoleAPICalled') return;
    const line = message.params.args.map(arg => arg.value ?? arg.description ?? '').join(' ');
    const payload = line.match(/^(FRAME|LAYOUT|CLIP):(\w+):(.*)$/);
    if (payload) {
      const [, kind, name, data] = payload;
      const extension = {FRAME: 'png', LAYOUT: 'json', CLIP: 'jpg'}[kind];
      writes.push(writeFile(join(output, name + '.' + extension),
        kind === 'LAYOUT' ? data : Buffer.from(data, 'base64')));
    } else {
      console.log(line);
    }
    if (line.startsWith(pass)) verdict = true;
    if (line.includes(failure) || line.includes('SCRIPT ERROR:') || line.includes('SHADER ERROR:')) verdict = false;
  };
  const send = (method, params = {}) => new Promise((resolve, reject) => {
    commands.set(++nextId, {resolve, reject});
    socket.send(JSON.stringify({id: nextId, method, params}));
  });
  await send('Runtime.enable');
  await send('Page.enable');
  await send('Page.navigate', {url: 'http://127.0.0.1:' + server.address().port + '/index.html'});
  for (let attempt = 0; attempt < 180 && verdict === undefined; attempt++) await delay(1000);
  await Promise.all(writes);
  if (verdict !== true) throw new Error('The Godot capture did not pass.');
} finally {
  socket?.close();
  chrome.kill();
  server.close();
}
