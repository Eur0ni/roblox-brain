// Serve .luau files from one folder to Studio on localhost, so the MCP can run them in Edit with
//   loadstring(game:GetService("HttpService"):GetAsync("http://127.0.0.1:<port>/<File>.luau"))()
// (loadstring works in Edit, not in a playtest). Plain file names only.
//   node serve_luau.js <dir> [port=8774]
const http = require('http');
const fs = require('fs');
const path = require('path');
const dir = process.argv[2];
const port = Number(process.argv[3] || 8774);
http
  .createServer((req, res) => {
    const name = decodeURIComponent(new URL(req.url, 'http://x').pathname.slice(1));
    // one level of subfolder allowed (weapons/pack_import.luau), never ".."
    if (!/^([A-Za-z0-9_-]+\/)?[A-Za-z0-9_.-]+\.(luau|lua|json)$/.test(name) || name.includes('..')) {
      res.statusCode = 400;
      return res.end('bad name');
    }
    const file = path.join(dir, name);
    if (!fs.existsSync(file)) {
      res.statusCode = 404;
      return res.end('missing');
    }
    res.end(fs.readFileSync(file));
  })
  .listen(port, '127.0.0.1', () => console.log(`serving ${dir} on ${port}`));
