# Finding licensed sound effects in the Creator Store

**What happened:** Airplanes needed about 15 target sounds (2026-11-11). `search_asset` for "clock ticking" or "steam
hiss" returned mostly player uploads (ripped from games and TV, licence unknown), and `verifiedCreatorsOnly` didn't
filter them out. About 30 searches found a dozen good **ProSoundEffects** ones; none for a clock tick or a foghorn.

**Fix:** search the way Pro Sound Effects names things: descriptive words plus `(SFX)`, or "... Courtesy of Pro Sound
Effects" ("Paper Rip Tear (SFX)", "Bones Skeleton Crunch Break Courtesy of Pro Sound Effects"). Keep only results by
`ProSoundEffects` (or `APMOfficial`): Roblox licensed them for every game. Reuse ids already vetted in
`assets/sounds.md` and in the game. When none fits, borrow a near sound and change its `PlaybackSpeed` (a wood knock
at 2.4x as a clock tick, breathing at 0.6x as a dragon), or make the sound with ffmpeg (`sounds-process-cc0`).

**Rule:** never use a player-uploaded sound in a game. Write every chosen id with its Creator Store name in the game's
sound list, since Claude can't hear them and someone must listen once. Keep `maxResults` small (5-6): each search
result is long.
