# A boss that stands on its platform feels stiff: make it walk and hunt

**What happened:** Airplanes, 2026-11-22. Jakub played World 5 and said of the Maestro Mantis (and the Chrono Rex before
it): "very stiff ... move from the standing at one place but animate them, make them seem intimidating, chasing the
players, really give them some life". Both bosses stood on their platform the whole fight; only an attack's own move
(a jump, a charge) shifted the model, on the clients, and it always snapped back home.

**Fix (`src/server/Boss/BossWalk.luau`, `BossRig.luau` in Airplanes-Updates):**
- **The server owns where the boss is.** Between attacks it picks a fighter (the nearest most of the time, now and then
  a random one, again every few seconds), turns towards them at a limited rate, walks the way it faces (slower while
  still turning: it looks heavy), stops a few studs short, keeps off the wall and the pillars (push out of each round
  obstacle), and tramples anyone it reaches (a hit, then a cooldown per player). Speed below a player's (16): you can
  always get away.
- **It sends its place as attributes** on the fight's folder, 10 times a second (`WalkX`, `WalkZ`, `WalkYaw`, plus the
  boss id). Every client moves the model smoothly towards it (`CFrame:Lerp` with `1 - exp(-dt * 6)`) and adds a **walk
  cycle on top of the idle**, its phase driven by the distance moved, its amount by the speed.
- **Attacks start from where it stands and face whom it hunts**: turn it to the target, then build the attack from
  `position` and `facing` (never "towards the arena's middle", which breaks once the boss can stand in the middle).
  It stands still while an attack plays; attacks that don't depend on its place (falling meteors, chasing spotlights,
  a floor pattern) free it early so it keeps stalking during them.
- **Client effects ask for the live place** (`Bosses.liveCFrame`), not the platform's CFrame; an attack's own move
  (`moveBoss`) holds the walk off while it plays and ends where the boss stands now (after a leap: where it landed).
- **Follow only while the fight is on.** The entrance cutscene and the death move the model their own way, and a place
  left over from the last fight made the next entrance jump; clear the attributes when the fight ends.

**Rule:** every boss moves round its arena between attacks. Plan the walk, its poses and "attacks from here" when the
boss is designed, not after the playtest.
