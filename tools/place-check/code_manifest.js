// Is a saved place the same code as a commit? Writes code_manifest.json: for every .luau file Rojo puts in the place,
// its DataModel path -> [length, sum of bytes] (\r removed). compare.luau, run in Studio, reads it over local HTTP and
// lists scripts that differ, are missing, or are extra. Lesson: lessons/check-a-saved-place-against-the-commit.md
//   node code_manifest.js <repo root> <out dir> [src/server=ServerScriptService/Server ...]
// With no mappings it uses the template layout (src/server, src/client, src/shared, tools).
const fs = require('fs');
const path = require('path');
const [root, outDir, ...pairs] = process.argv.slice(2);
const maps = pairs.length ? pairs.map((p) => p.split('=')) : [
  ['src/server', 'ServerScriptService/Server'],
  ['src/client', 'StarterPlayer/StarterPlayerScripts/Client'],
  ['src/shared', 'ReplicatedStorage/Shared'],
  ['tools', 'ServerStorage/Tools'],
];
const out = {};
function walk(dir, inst) {
  for (const e of fs.readdirSync(dir, { withFileTypes: true })) {
    const p = path.join(dir, e.name);
    if (e.isDirectory()) { walk(p, inst + '/' + e.name); continue; }
    if (!e.name.endsWith('.luau')) continue;
    // Rojo names: Name.server.luau / Name.client.luau / Name.luau -> Name; init.* -> the folder itself.
    // A name with a dot stays whole ("Rules.spec"): paths use "/" between parts, never ".".
    const base = e.name.replace(/\.luau$/, '').replace(/\.(server|client)$/, '');
    const at = base === 'init' ? inst : inst + '/' + base;
    const b = Buffer.from(fs.readFileSync(p, 'utf8').replace(/\r/g, ''), 'utf8');
    let sum = 0;
    for (const x of b) sum = (sum + x) % 2147483647;
    out[at] = [b.length, sum];
  }
}
for (const [d, inst] of maps) if (fs.existsSync(path.join(root, d))) walk(path.join(root, d), inst);
fs.writeFileSync(path.join(outDir, 'code_manifest.json'), JSON.stringify(out));
console.log(Object.keys(out).length + ' scripts -> ' + path.join(outDir, 'code_manifest.json'));
