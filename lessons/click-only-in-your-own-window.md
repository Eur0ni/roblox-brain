# Click only in your own window: check what is in front first

**What happened:** Odyssey 9, 2026-12-04. Two agents shared one desk, each with its own Studio. Agent 2 opened its
light import place, sent the file path to the importer, then clicked Import at a fixed screen point. Agent 1's Studio
(a playtest running) had come to the front in between, so both clicks landed in the other agent's game view. Nothing
broke (its runs were server-side), but a click there can fire a weapon, move the camera or press a UI button and
spoil a test without anyone noticing.

**Fix:** `tools/desk-click/safe-click.ps1 <title part> <x> <y>` brings your window to the front, reads the
foreground window's title and clicks only if it is yours (or a dialog it opened, like "Import Preview"); otherwise it
says `REFUSED` and exits 1. `-1 -1` only brings it forward, for the picture you check before the click.

**Rules:**
- Every desktop click goes through a foreground check. A fixed screen point is only right for the window it was
  measured in.
- Take the check picture right before the click, with your window in front. The button can sit a few points
  higher or lower between imports (Import was at y 852 for the carbine, 840 for the sidearm).
- If a click did land elsewhere, tell the other session at once: when, where, and what to rerun.
- **Typing counts too** (Odyssey 9, 6 Dec 2026): after `wait_still.ps1` a bare `Click` + `Keys` (Explorer search) ran
  while the Claude desktop app was in front, so `^a` + the name went into another session's prompt box. Nothing was
  sent (no Enter). Fix right away: Ctrl+Z a few times (it brings back any draft the `^a` replaced), then check the
  box by picture. Before any `Keys`, run `fg_max`/`safe-click` and read the foreground title, every time: Studio
  does not stay in front while you wait.
- Picture tools of a Studio that is behind another window can return an old frame: two pictures identical to the
  pixel after a change mean "stale", not "no change". Move the camera a little and shoot again.
