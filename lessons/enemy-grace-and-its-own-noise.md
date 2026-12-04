# An enemy needs a grace after a respawn, and must ignore the noise it made itself

**What happened:** Odyssey 9's playthrough, 2026-12-02.
- **No grace:** the Kie grabbed the player within 1 s of a respawn.
- **Its own noise:** it opened the Storage door, heard the door shut behind it, went back and opened it again. That
  made a 6-7 s loop for minutes, on the only corridor between two halves of the deck.

**Fix:**
- A 5 s grace after a (re)spawn (`Kie.markSpawned`, `Deck.Kie.spawnGrace`).
- Noise from a door it opened itself is ignored for the door's hold plus 4 s (`Kie.rememberOwnDoor`,
  `Deck.Kie.ownDoorQuiet`).
- The specs inject the time.

**How it was found and checked:**
- Log the enemy's state and position for 60-90 s while the player stays parked somewhere safe, and count its
  investigations.
- After the fix: 0 investigations in 90 s and in 75 s. It drifted over the whole deck and used the Storage door only
  when passing through.
- On a live server later: respawned with the Kie close by, and not grabbed in the ~8 s watched. That was an
  observation, not a timed test.
- **Timed afterwards** (Studio Play on the merged build, 2026-12-02): the worst case, the player held in front of an
  awake Kie through the respawn. The next grab came **5.05 s** after the respawn, so the grace held and nothing longer
  protects the player. One run; a phone's lag wasn't tested.

**Rule (general):**
- An AI that reacts to sounds must tag the sounds it causes itself.
- Any enemy that can reach a spawn point needs a grace window.
- Log long idle runs to find behaviour loops; a short test won't show them.

Related: [respawn-must-not-strand](respawn-must-not-strand.md).
