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

**Rule (general UI):**
- A hint that shows a gesture is derived from the gesture's own completion rule, never drawn separately.
- Test it by following the hint, and nothing more.
