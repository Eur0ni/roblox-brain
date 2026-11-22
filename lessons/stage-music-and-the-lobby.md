# Music per stage: the lobby keeps the calm track, and watch clamped distances

**What happened:** Airplanes, 2026-11-22. World 5 got a track for each stage (drums, piano, organ, jazz ...), chosen by the
stage the camera is in. Jakub: "the constant drums are mental, the lobby should be the basic lofi". The spawn counted as
stage 1, Drum Valley, so its marching band never stopped: the lane distance is `math.max(0, ...)`, so everything behind
the lane's start (the spawn, the targets, the Throw Area) was distance 0, the first stage. In the same playtest two
targets played the same hit sound, and World 4's tour had no music at all (its entry was simply missing).

**Fix:** work out the lobby from the raw, unclamped distance (behind the Throw Area's far edge = lobby) and play no world
track there, so the game's own calm lo-fi comes back. Each stage keeps its own instrument. Give every target in a world
its own sounds, and check that every world has a tour track.

**Rule:** a helper that clamps (distance >= 0, index >= 1) folds "before the start" into the first item: never pick
music, lights or events from it without checking the raw value. The place players stand around most (the lobby) gets
the quietest, least tiring sound. When adding a world, tick every per-world sound table: ambience, music, tour, targets.

## Part 2: the music must keep up with a flying camera (the same day)

**What happened:** after the lobby fix Jakub still heard "for half of it only the drums". The track switched only after
the camera had stayed 3 s in a stage, and a new Sound was made (and loaded) at that moment. The first stage switched at
once (from silence), every later one waited 3 s, and a thrown plane crosses a 300-stud stage in about 2 s: so a flight
only ever played stage 1.

**Fix:** when the player enters the world, make every stage's Sound at once, looped, playing at volume 0
(`ContentProvider:PreloadAsync` them), and only move the volumes: a stage takes over after 0.2 s with a 0.6 s fade.
Check it in a playtest by sampling, every half second, the camera's stage and the loudest track during one throw.

**Rule:** a "wait N seconds before switching" guard must be shorter than the fastest way through a zone (flights,
teleports, a camera that follows a plane). Preload everything you switch between; never create and load at the switch.
