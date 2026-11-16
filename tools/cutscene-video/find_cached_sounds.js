// Finds sound files in Roblox Studio's own download cache by their exact length, and copies them out.
// For putting sound on a video of a playtest when the computer's sound output can't be recorded (see
// animation/cutscenes.md, "Sound"). It only reads the cache.
//
// 1. In the playtest, load each sound and read `Sound.TimeLength` to 3 decimals (`string.format("%.3f", ...)`).
// 2. node find_cached_sounds.js <out folder> Bell=18.002 Boom=4.301 Tick=2.549 ...
// 3. The match closest to your number is written as <out folder>/<Name>.ogg, the others as <Name>_2.ogg and so on,
//    each with its exact length printed and "ROUNDS TO IT" when its length rounds to your number at 3 decimals.
//    Roblox's library has families of sounds a few milliseconds apart ("Whoosh 1" to "Whoosh 9"): five files
//    came back for one 1.256 s whoosh, and only one rounded to it. If two round to it, tell them apart by ear or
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
const hits = {}; // name -> [{ seconds, body }]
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
          (hits[item.name] = hits[item.name] || []).push({ seconds, body });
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
  const found = (hits[item.name] || []).sort((a, b) => Math.abs(a.seconds - item.seconds) - Math.abs(b.seconds - item.seconds));
  found.forEach((hit, index) => {
    const file = `${item.name}${index > 0 ? '_' + (index + 1) : ''}.ogg`;
    fs.writeFileSync(path.join(outDir, file), hit.body);
    const rounds = hit.seconds.toFixed(3) === item.seconds.toFixed(3) ? '  ROUNDS TO IT' : '';
    console.log(`${file}  ${hit.seconds.toFixed(6)} s  (wanted ${item.seconds})  ${hit.body.length} bytes${rounds}`);
  });
}
for (const item of want) {
  if (!hits[item.name]) console.log(`NOT FOUND: ${item.name} (${item.seconds} s). Play it once in Studio first, so it is downloaded.`);
}
