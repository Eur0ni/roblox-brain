// Cut a bgclip.ps1 capture into named clips by wall-clock times, one folder of 0000.jpg... per clip, and print the
// capture's frame rate: give that to frames_to_mp4.py so each MP4 plays at real speed. A clip of one or two frames is
// a still. Check a sheet of the stills against their labels before using them (see the lesson).
//   node cut_clips.js <captureDir> <startTimeFile or "none"> <outDir> <name=HH:MM:SS.mmm-HH:MM:SS.mmm> ...
const fs = require('fs');
const path = require('path');
const [cap, startFile, out, ...segs] = process.argv.slice(2);
const ms = (s) => { const [h, m, x] = s.trim().split(':').map(Number); return ((h * 60 + m) * 60 + x) * 1000; };
// bgclip.ps1 writes start.txt (wall clock of frame 0); older captures fall back to the given file + 900 ms start-up
// (+ EXTRA_MS when the machine was busy and PowerShell started late).
const own = path.join(cap, 'start.txt');
const start = fs.existsSync(own) ? ms(fs.readFileSync(own, 'utf8')) : ms(fs.readFileSync(startFile, 'utf8')) + 900 + Number(process.env.EXTRA_MS || 0);
const times = fs.readFileSync(path.join(cap, 'times.txt'), 'utf8').trim().split(/\r?\n/).map((l) => l.split(' ').map(Number));
const fps = Math.max(1, Math.round(times.length / (times[times.length - 1][1] / 1000)));
for (const seg of segs) {
  const [name, range] = seg.split('=');
  const [a, b] = range.split('-').map((s) => ms(s) - start);
  const dir = path.join(out, name);
  fs.mkdirSync(dir, { recursive: true });
  for (const f of fs.readdirSync(dir)) if (f.endsWith('.jpg')) fs.unlinkSync(path.join(dir, f));
  let n = 0;
  for (const [i, t] of times) {
    if (t >= a && t <= b) fs.copyFileSync(path.join(cap, String(i).padStart(4, '0') + '.jpg'), path.join(dir, String(n++).padStart(4, '0') + '.jpg'));
  }
  console.log(`${name} ${n} frames ${fps} fps`);
}
console.log('FPS ' + fps);
