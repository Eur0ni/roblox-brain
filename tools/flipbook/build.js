// Build a self-contained flipbook page (one HTML file, frames inside as base64) from a folder of small JPEGs, as a
// "short recording" where there is no video encoder. Usage:
//   node build.js <framesDir> <out.html> "<title>" <fps> [labels.json: { "0000.jpg": "turn 1 orders", ... }]
const fs = require('fs');
const path = require('path');
const [dir, out, title, fpsArg, labelsFile] = process.argv.slice(2);
const fps = Number(fpsArg) || 4;
const labels = labelsFile ? JSON.parse(fs.readFileSync(labelsFile, 'utf8')) : {};
const files = fs.readdirSync(dir).filter((f) => f.endsWith('.jpg')).sort();
const frames = files.map((f) => 'data:image/jpeg;base64,' + fs.readFileSync(path.join(dir, f)).toString('base64'));
const caps = files.map((f) => labels[f] || '');
const esc = (s) => String(s).replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));
const html = `<!DOCTYPE html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>${esc(title)}</title>
<style>
  body { margin: 0; background: #14110e; color: #eadfc8; font: 15px/1.4 Georgia, serif; }
  main { max-width: 980px; margin: 0 auto; padding: 16px; }
  h1 { font-size: 20px; margin: 4px 0 10px; font-weight: normal; }
  img { width: 100%; display: block; border-radius: 6px; background: #000; }
  .bar { display: flex; gap: 10px; align-items: center; margin-top: 10px; flex-wrap: wrap; }
  button { background: #3a2a1d; color: #eadfc8; border: 1px solid #a07a3a; border-radius: 6px; padding: 6px 14px; font: inherit; cursor: pointer; }
  input[type=range] { flex: 1; min-width: 200px; }
  .cap { min-height: 1.4em; margin-top: 8px; color: #d2b77a; }
</style></head><body><main>
<h1>${esc(title)}</h1>
<img id="f" alt="frame">
<div class="cap" id="c"></div>
<div class="bar">
  <button id="p">Pause</button>
  <button id="s">Speed ${fps} fps</button>
  <input id="r" type="range" min="0" max="${frames.length - 1}" value="0">
  <span id="n"></span>
</div>
</main>
<script>
const F = ${JSON.stringify(frames)};
const C = ${JSON.stringify(caps)};
const speeds = [${fps}, ${fps * 2}, ${Math.max(1, fps / 2)}];
let i = 0, playing = true, si = 0, timer = null;
const img = document.getElementById('f'), cap = document.getElementById('c'), r = document.getElementById('r'), n = document.getElementById('n');
let lastCap = '';
function show() {
  img.src = F[i]; r.value = i; n.textContent = (i + 1) + ' / ' + F.length;
  if (C[i]) lastCap = C[i];
  cap.textContent = lastCap;
}
function tick() { i = (i + 1) % F.length; if (i === 0) lastCap = ''; show(); }
function run() { clearInterval(timer); if (playing) timer = setInterval(tick, 1000 / speeds[si]); }
document.getElementById('p').onclick = (e) => { playing = !playing; e.target.textContent = playing ? 'Pause' : 'Play'; run(); };
document.getElementById('s').onclick = (e) => { si = (si + 1) % speeds.length; e.target.textContent = 'Speed ' + speeds[si] + ' fps'; run(); };
r.oninput = () => { i = Number(r.value); lastCap = ''; for (let k = i; k >= 0; k--) if (C[k]) { lastCap = C[k]; break; } show(); };
show(); run();
</script></body></html>`;
fs.writeFileSync(out, html);
console.log('flipbook', out, frames.length, 'frames', (html.length / 1048576).toFixed(1), 'MB');
