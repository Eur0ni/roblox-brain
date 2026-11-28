# Count how often an event sound plays in a real match before calling it done

**What happened:** Tidewright, 2026-11-28. The brief asked for "a low horn for a fight in the Tide". The first rule
(any ship pushed out or sunk, or one of your moves blocked) sounded the horn in 8 of 12 Tides; any fight in the bay
still 6 of 12. Jakub's rule is "fewer sounds and real quiet", and a horn every other turn means nothing.

**How it was measured:** a Client-side listener on `SoundService.DescendantAdded` logged every new Sound (name,
volume, speed, time) into a PlayerGui attribute while `startMatch` + `autoplay` + short `timers` ran a full 12-turn
match; a second listener counted the qualifying events per Tide from the state remote. Two minutes per try.

**Fix:** the horn only for *your* fights (your ship pushed out or sunk, or your move pushed someone out): 1 in 12.
Bounces stay quiet (the report already says "Blocked"). The bell at the turn lock (12 per match) and the foghorn on
fog turns (2) were already right.

**Rule:** for any sound tied to a game event, run one full match with a sound log and write down how many times it
played; anything in more than about a quarter of turns needs a narrower trigger. Related: `audio-too-loud`.
