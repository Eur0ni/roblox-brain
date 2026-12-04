// Local receiver for model files Studio serializes (Phase 3 autonomous import, Agent 2).
// Studio (MCP execute_luau, Edit) runs SerializationService:SerializeInstancesAsync, hex-encodes the buffer and POSTs it:
//   POST http://127.0.0.1:<port>/save?name=<File.rbxm>   body = hex text
// The file is written into <outDir>. Only plain file names are accepted (no folders, no "..").
//   node receive_rbxm.js <outDir> [port=8772]
const http = require('http');
const fs = require('fs');
const path = require('path');

const outDir = process.argv[2];
const port = Number(process.argv[3] || 8772);
if (!outDir) {
  console.error('usage: node receive_rbxm.js <outDir> [port]');
  process.exit(1);
}
fs.mkdirSync(outDir, { recursive: true });

http
  .createServer((req, res) => {
    const url = new URL(req.url, 'http://x');
    if (req.method === 'GET' && url.pathname === '/ping') return res.end('ok');
    if (req.method !== 'POST' || url.pathname !== '/save') {
      res.statusCode = 404;
      return res.end('no');
    }
    const name = url.searchParams.get('name') || '';
    if (!/^[A-Za-z0-9_.-]+\.(rbxm|rbxmx|txt|json)$/.test(name) || name.includes('..')) {
      res.statusCode = 400;
      return res.end('bad name');
    }
    const chunks = [];
    req.on('data', (c) => chunks.push(c));
    req.on('end', () => {
      const text = Buffer.concat(chunks).toString('utf8').trim();
      const bytes = /\.(rbxm)$/.test(name) ? Buffer.from(text, 'hex') : Buffer.from(text, 'utf8');
      const file = path.join(outDir, name);
      fs.writeFileSync(file, bytes);
      console.log(`saved ${file} (${bytes.length} bytes)`);
      res.end(`saved ${bytes.length}`);
    });
  })
  .listen(port, '127.0.0.1', () => console.log(`receiving into ${outDir} on ${port}`));
