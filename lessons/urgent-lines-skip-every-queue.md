# An urgent subtitle must jump every queue, the server's and the screen's

**What happened:** Odyssey 9, 2026-12-02. When a monster grabbed the companion, his "Help me!" line came 4.3 s late.
The server's dialogue queue paced it behind a calm line, and two more calm lines played while he was held. After that
was fixed, the line still came about 20 s late if the player had just closed a document: the client kept the lines that
waited behind the open document and played each one to its end, and the urgent line joined the end of that queue.

**Fix:**
- Server: `Dialogue.urgent(key, hold)`.
  - It skips the queue and cuts the line on screen short.
  - With `hold`, the other lines wait until `Dialogue.release()` (he's free or lost).
- Remote: the line carries a 4th value, `"urgent"` or `"hold"`.
- Client: the Subtitles module puts that line ahead of every waiting line and cuts the one showing.
  - "hold" keeps the waiting lines back, with a 30 s cap in case the server's release never comes.
  - The oldest non-urgent line is dropped first when the queue is full.
- The "signal lost" line is urgent too, or it would play after the lines the hold kept back.
- Its test uses its own test lines (`addLines` with cooldown 0) and doesn't assume an empty queue: the game had already
  queued a line.

**Rule:** find every queue a line passes through (server pacing, the client's held lines, a reader that pauses
subtitles). An urgent line needs a flag that skips each one. Test it with a real button press right after the busiest
moment, such as closing a document.
