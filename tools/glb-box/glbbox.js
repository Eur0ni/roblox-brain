// node glbbox.js <file.glb> [out.json]: each mesh node's world bounding box (glTF Y-up = Roblox axes), centre and size.
const fs = require('fs');
const buf = fs.readFileSync(process.argv[2]);
const jsonLen = buf.readUInt32LE(12);
const gltf = JSON.parse(buf.slice(20, 20 + jsonLen).toString('utf8'));
const binStart = 20 + jsonLen + 8;

function mul(a, b) { // 4x4 column-major
  const o = new Array(16).fill(0);
  for (let c = 0; c < 4; c++) for (let r = 0; r < 4; r++) for (let k = 0; k < 4; k++) o[c * 4 + r] += a[k * 4 + r] * b[c * 4 + k];
  return o;
}
function trs(n) {
  if (n.matrix) return n.matrix;
  const t = n.translation || [0, 0, 0], q = n.rotation || [0, 0, 0, 1], s = n.scale || [1, 1, 1];
  const [x, y, z, w] = q;
  const r = [1 - 2 * (y * y + z * z), 2 * (x * y + z * w), 2 * (x * z - y * w), 0,
    2 * (x * y - z * w), 1 - 2 * (x * x + z * z), 2 * (y * z + x * w), 0,
    2 * (x * z + y * w), 2 * (y * z - x * w), 1 - 2 * (x * x + y * y), 0,
    0, 0, 0, 1];
  for (let i = 0; i < 3; i++) { r[i] *= s[0]; r[4 + i] *= s[1]; r[8 + i] *= s[2]; }
  r[12] = t[0]; r[13] = t[1]; r[14] = t[2];
  return r;
}
function apply(m, p) { return [0, 1, 2].map((i) => m[i] * p[0] + m[4 + i] * p[1] + m[8 + i] * p[2] + m[12 + i]); }
const out = {};
function walk(i, parent) {
  const n = gltf.nodes[i];
  const m = mul(parent, trs(n));
  if (n.mesh !== undefined) {
    let lo = [Infinity, Infinity, Infinity], hi = [-Infinity, -Infinity, -Infinity];
    for (const p of gltf.meshes[n.mesh].primitives) {
      const a = gltf.accessors[p.attributes.POSITION];
      const bv = gltf.bufferViews[a.bufferView];
      const stride = bv.byteStride || 12;
      const base = binStart + (bv.byteOffset || 0) + (a.byteOffset || 0);
      for (let k = 0; k < a.count; k++) {
        const o = base + k * stride;
        const w = apply(m, [buf.readFloatLE(o), buf.readFloatLE(o + 4), buf.readFloatLE(o + 8)]);
        for (let j = 0; j < 3; j++) { lo[j] = Math.min(lo[j], w[j]); hi[j] = Math.max(hi[j], w[j]); }
      }
    }
    out[n.name] = { centre: lo.map((v, j) => +((v + hi[j]) / 2).toFixed(3)), size: lo.map((v, j) => +(hi[j] - v).toFixed(3)) };
  }
  for (const c of n.children || []) walk(c, m);
}
const I = [1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1];
for (const r of gltf.scenes[gltf.scene || 0].nodes) walk(r, I);
const text = JSON.stringify(out, null, 1);
if (process.argv[3]) fs.writeFileSync(process.argv[3], text);
console.log(Object.keys(out).length + ' meshes');
for (const k of Object.keys(out).slice(0, 6)) console.log(k, JSON.stringify(out[k]));
