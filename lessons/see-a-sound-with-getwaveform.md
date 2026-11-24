# Pick the part of a sound you need without hearing it: GetWaveformAsync

**What happened:** Grass game, 2026-11-24. The scissors needed four different snips, a rustle and a crunch. The
licensed Pro Sound Effects files are "various" takes: "Scissors Various Cuts Squeaky Snips 13" has a small snip at
0.08 s and the main one at 0.24-0.32 s; "Celery Break 2" is 3.4 s of rubbing with its cracks at 2.2 and 2.8 s. Played
from the start, they would have been silence, the wrong hit, or a long mess. Claude can't hear them.

**Fix:** in Edit mode through the MCP, an `AudioPlayer` with the `AssetId`, wait for `IsReady`, then
`player:GetWaveformAsync(NumberRange.new(0, player.TimeLength), 400)`. The values are signed samples: take the largest
absolute value of each group of 8 and print them as one digit 0-9 per group, with the seconds a digit stands for. The
hits stand out (`22219200000138791000...`). Then play only that part: `Sound.PlaybackRegionsEnabled = true`,
`PlaybackRegion = NumberRange.new(from, to)`, `TimePosition = from` before `Play()`. One file can give several sounds
(three rustles from one hedge recording). Keep two copies of each one-shot and play them in turn, so quick hits
don't cut each other off.

**Rule:** before using a licensed sound file, look at its waveform and write the From/To of the part you use next to
its id and name. Someone still has to listen once. Related: `finding-licensed-sounds`, `audio-too-loud`.
