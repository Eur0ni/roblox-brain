// Lists the music in Roblox Studio's own download cache by its real title, and copies pieces out as .mp3.
// For putting music on a video of a playtest (see animation/cutscenes.md), next to find_cached_sounds.js. It only
// reads the cache.
//
// Roblox's free APM music is stored as MP3 with its tags kept: the title, the album, the library's own mood words
// ("Peaceful, Tender, Serious" or "Disturbing, Scary") and a line describing it. So a piece is found by its TITLE,
// not by its length (two different 15-second cuts were 19 ms apart). The mood words also say at once what is not
// for a kids' game. Short library sound effects are Ogg: those are find_cached_sounds.js's job.
//
// 1. Load the piece once in Studio so it is downloaded: a Sound with its id and ContentProvider:PreloadAsync is
//    enough, and works in Edit mode too (it cannot be played there).
// 2. node find_cached_music.js <out folder> [min seconds] [max seconds]
//    Prints every tagged MP3 in the cache: file, length, title, album, moods, description. Those between min and
//    max seconds (default 10 to 40) are written to the out folder as id3_NN.mp3.
// 3. Copy the one you want under a clear name. ffmpeg reads .mp3 as it is.
//
// The cache (Studio, November 2026): %LOCALAPPDATA%\Roblox\rbx-storage\<2 hex>\<hash>, each file an "RBXH" header and
// then the asset; an MP3's "ID3" tag starts 37 bytes in. Needs ffprobe. About 45 seconds for 27,000 files.
const fs = require('fs');
const path = require('path');
const { execFileSync } = require('child_process');

const [outDir, minText, maxText] = process.argv.slice(2);
if (!outDir) {
  console.error('usage: node find_cached_music.js <out folder> [min seconds] [max seconds]');
  process.exit(1);
}
const min = parseFloat(minText || '10'), max = parseFloat(maxText || '40');
const root = path.join(process.env.LOCALAPPDATA, 'Roblox', 'rbx-storage');
fs.mkdirSync(outDir, { recursive: true });
const probe = path.join(outDir, '_probe.mp3');
const head = Buffer.alloc(64);
let found = 0;

for (const dir of fs.readdirSync(root)) {
  let names;
  try { names = fs.readdirSync(path.join(root, dir)); } catch { continue; }
  for (const name of names) {
    let fd;
    try {
      fd = fs.openSync(path.join(root, dir, name), 'r');
      const read = fs.readSync(fd, head, 0, head.length, 0);
      const at = head.subarray(0, read).indexOf('ID3', 0, 'latin1');
      if (at < 0) continue;
      const size = fs.fstatSync(fd).size;
      const body = Buffer.alloc(size - at);
      fs.readSync(fd, body, 0, size - at, at);
      fs.writeFileSync(probe, body);
      const info = JSON.parse(execFileSync('ffprobe',
        ['-v', 'error', '-show_entries', 'format=duration:format_tags', '-of', 'json', probe],
        { encoding: 'utf8', stdio: ['ignore', 'pipe', 'ignore'] })).format;
      const seconds = parseFloat(info.duration);
      const tags = info.tags || {};
      found++;
      const file = `id3_${String(found).padStart(2, '0')}.mp3`;
      const saved = seconds >= min && seconds <= max;
      if (saved) fs.writeFileSync(path.join(outDir, file), body);
      console.log(`${saved ? file : '(not saved)'}  ${seconds.toFixed(3)} s | ${tags.title || '?'} | ${(tags.album || '?').trim()} | ${tags.TCAT || '?'} | ${(tags.comment || '').slice(0, 120)}`);
    } catch { /* a locked file, or not a sound ffprobe can read */ } finally {
      if (fd !== undefined) fs.closeSync(fd);
    }
  }
}
try { fs.unlinkSync(probe); } catch { /* nothing to remove */ }
console.log(`${found} tagged MP3 files in the cache`);
