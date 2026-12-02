# A drag hint must come from the same numbers as the drag that finishes

**What happened:** Odyssey 9's repair minigames, 2026-12-01/02, found in a playthrough with real mouse input.
- **Panel and generator:** for the panel's burnt block and the generator's door and fuse pushes, the cue dot moved
  110 px but the drag needed 150. Following the dot exactly stopped at 0.74, and letting go dropped it back to 0.
- **Pipe:** the bleed cue ran 70 of about 130 px, the gasket 60 of about 80, and the bolt's cue started 22 px off the
  bolt.

**Fix:**
- Each rig has one helper pair that computes both the progress and the hint's path from the same threshold:
  `dragAmount`/`dragCue`, and `swipeAmount`/`swipeCue` for swipes.
- The cue starts on the grab point and runs 10% past the end.

**Tests:**
- Specs check that the cue is at least as long as the threshold and starts on the grab.
- A real-mouse test drags exactly along the dot's own recorded points and stops where the dot stops. It must finish
  the step.
  - Before the fix it stopped at 0.74.
  - After it, the generator door (about 160 px, starting 5 px from the grab) and a fuse push finished.

**The same trap again, a day later: a minimum drag.**
- What happened (real-mouse retest of the merged build, 2026-12-02): the panel's three breaker slides have a path only
  67-70 px long on screen, but a slide needs at least `DRAG_MIN` = 90 px of drag. The dot ran along the path only, so
  following it once stopped at 0.74-0.75; a second pass finished each. A phone's smaller screen makes the path shorter
  still.
- Fix: one shared module (`RepairCue`) owns the slide rule (the drag needed = the path length clamped to
  `DRAG_MIN`..`DRAG_MAX`, and the progress a pointer move makes) *and* the dot. The dot runs along the path and, when
  the drag needs more, on past its end the same way, to 1.1 x the drag needed.
- Checked: a spec follows the dot with the real progress rule for 5-458 px paths. By hand, real mouse at 1782 x 812:
  the dot ran 98 px for the 90 needed, and all nine panel steps finished in one pass. The old dot rule, planted back,
  failed 2 of the 4 spec tests.
- Not checked: a real phone. The lever (path longer than `DRAG_MAX`) was never affected.

**Rule (general UI):**
- A hint that shows a gesture is derived from the gesture's own completion rule, never drawn separately.
- That includes every clamp in the rule (a minimum or maximum drag), not only the path.
- Test it by following the hint, and nothing more, at the smallest screen you support.
