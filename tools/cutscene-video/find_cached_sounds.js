// Finds sound files in Roblox Studio's own download cache by their exact length, and copies them out.
// For putting sound on a video of a playtest when the computer's sound output can't be recorded (see
// animation/cutscenes.md, "Sound"). It only reads the cache.
//
// 1. In the playtest, load each sound and read `Sound.TimeLength` to 3 decimals (`string.format("%.3f", ...)`).
// 2. node find_cached_sounds.js <out folder> Bell=18.002 Boom=4.301 Tick=2.549 ...
// 3. Each match is written as <out folder>/<Name>.ogg (a second match as <Name>_2.ogg, and so on) with its own
//    exact length printed. Keep the one whose length rounds to your number; if two do, tell them apart by ear or
//    by channel count, or use the team's own file (sounds the team uploaded are in the game's repo).
//
// How the cache is laid out (Studio, November 2026): %LOCALAPPDATA%\Roblox\rbx-storage\<2 hex>\<hash>, each file an
// "RBXH" header and then the asset itself. A sound is an Ogg file ("OggS") a few hundred bytes in. Needs ffprobe.
const fs = require('fs');
const path = require('path');
const { execFileSync } = require('child_process');

const [outDir, ...pairs] = process.argv.slice(2);
if (!outDir || pairs.length === 0) {
  console.error('usage: node find_cached_sounds.js <out folder> Name=seconds [Name=seconds ...]');
  process.exit(1);
}
const want = pairs.map((pair) => {
  const [name, seconds] = pair.split('=');
  return { name, seconds: parseFloat(seconds) };
});
const TOLERANCE = 0.006; // Studio's TimeLength and ffprobe's length differ by a few milliseconds
const root = path.join(process.env.LOCALAPPDATA, 'Roblox', 'rbx-storage');
fs.mkdirSync(outDir, { recursive: true });
const probe = path.join(outDir, '_probe.ogg');
const head = Buffer.alloc(1024);
const hits = {};
let files = 0, sounds = 0;

for (const dir of fs.readdirSync(root)) {
  let names;
  try { names = fs.readdirSync(path.join(root, dir)); } catch { continue; }
  for (const name of names) {
    files++;
    let fd;
    try {
      fd = fs.openSync(path.join(root, dir, name), 'r');
      const read = fs.readSync(fd, head, 0, head.length, 0);
      const at = head.subarray(0, read).indexOf('OggS', 0, 'latin1');
      if (at < 0) continue;
      sounds++;
      const size = fs.fstatSync(fd).size;
      const body = Buffer.alloc(size - at);
      fs.readSync(fd, body, 0, size - at, at);
      fs.writeFileSync(probe, body);
      const seconds = parseFloat(execFileSync('ffprobe',
        ['-v', 'error', '-show_entries', 'format=duration', '-of', 'csv=p=0', probe], { encoding: 'utf8' }));
      for (const item of want) {
        if (Math.abs(seconds - item.seconds) < TOLERANCE) {
          const count = (hits[item.name] = (hits[item.name] || 0) + 1);
          const file = `${item.name}${count > 1 ? '_' + count : ''}.ogg`;
          fs.writeFileSync(path.join(outDir, file), body);
          console.log(`${file}  ${seconds.toFixed(6)} s  (wanted ${item.seconds})  ${body.length} bytes`);
        }
      }
    } catch { /* a locked file, or not a sound ffprobe can read */ } finally {
      if (fd !== undefined) fs.closeSync(fd);
    }
  }
}
try { fs.unlinkSync(probe); } catch { /* nothing to remove */ }
console.log(`looked at ${files} files, ${sounds} of them sounds`);
for (const item of want) {
  if (!hits[item.name]) console.log(`NOT FOUND: ${item.name} (${item.seconds} s). Play it once in Studio first, so it is downloaded.`);
}
