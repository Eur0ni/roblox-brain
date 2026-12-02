# A message that promises an action must do it in every mode of the game

**What happened:** Odyssey 9, 2026-12-02. When the companion was lost to the monster, the screen said "COMMANDER SIGNAL
LOST. RETURNING TO CHECKPOINT." and then nothing happened for over a minute. The reset lived in the deck's own run
module and only ran while the deck was not "held". The story mode held the deck in every mission except the first, so
the message promised a reset that only one part of the chapter delivered. It was seen 3 times in real play; no test
had lost him in a mission.

**Fix:**
- The story module listens for "lost" itself.
- In the missions where the companion is with you, it waits the same delay, checks the part and the state are
  unchanged, and restarts the mission: companion back, monster asleep.
- One mission keeps its own recovery.
- A new live-test stage loses him in a mission, then expects him back and the objective reset. It fails with the fix
  removed.

**Rule:** for each line that promises something ("returning to checkpoint", "respawning", "saving"), find the code that
does it and the conditions that skip it. Then test the promise in every mode the line can appear in, not only in the
mode where it was written.
