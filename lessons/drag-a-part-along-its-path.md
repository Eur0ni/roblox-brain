# Dragging a 3D part along its path: let it follow the pointer, and snap the ends

From Odyssey 9's electrical panel repair (2026-12-01): parts you carry (a cable end, a terminal block, a plug) move
along a path the code knows (`handleAt(action, u)` in the part's model space), and the screen shows that path through
the close-up camera.

**What went wrong first:** progress was the drag's dot product with the path's direction at the current point,
divided by the path's length on screen (clamped to 90..380 pixels). On a long path the part ran ahead of the mouse
(a 693-pixel path counted as 380); at a corner (the spare block lifts up out of its clip, then travels down) a drag
that cut the corner counted for nothing; the last tiny push into a clip (1-2 pixels on screen) could not be traced at
all; a breaker toggle that looked flipped at 85% (its snap point) stayed unfinished; the burnt block's path went up,
then down, then off the screen toward the camera.

**What works:**
- **Follow the pointer.** Each frame, project the pointer (plus the offset from where it grabbed) onto the path's
  screen samples, forward only: from the current point up to a third of the path ahead, never behind it, and only
  within 140 pixels. Progress moves to that point (still capped by the rate). A part held still catches up.
- **Snap home.** Past 70% and within 30 pixels of the path's end, the target is the end.
- **Toggles flip on their spring.** A breaker pushed past 80% finishes by itself, held or not, like a real one.
- **One plain direction** for a part whose screen path goes back and forth or leaves the screen (the burnt block: a
  pull down), with a fixed number of pixels for the whole move.
- Let go early and a carried part falls back where it was (a slide stays where you left it).
- Keys and gamepad: grip (Space / A / R2) plus the part's direction (arrows / WASD / D-pad / stick), progress only when
  the direction matches (dot > 0.5), so one held key never does every step.

**Rule:** for a hands-on part, the thing under the finger should be the part. Check every action with real mouse
input in Studio (the MCP's `user_mouse_input` with points read from `WorldToScreenPoint` of the path), not only
through a test hook, and release right at the end once: that's where the snapping matters.
Related: [physical-closeup-in-first-person](physical-closeup-in-first-person.md),
[show-the-effect-in-its-own-shot](show-the-effect-in-its-own-shot.md),
[progress-cap-counts-the-whole-move](progress-cap-counts-the-whole-move.md).
