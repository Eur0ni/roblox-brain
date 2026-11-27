# A reference picture means "make it look like this", not "the layout is already there"

**What happened:** Snow Day Shovelers, 2026-11-27. Jakub gave a long UI brief plus one reference sheet (glossy toy
plastic, thick snow caps, chunky icons) and said to recreate it. The game already had a UI with the same menus and
layout (v5), so Claude kept it, swapped in new icons and a little gloss, and reported it as done. In the game it still
looked small, thin and flat next to the picture. Jakub: "THIS LOOKS NOTHING AND I MEAN NOTHING LIKE THE PROMPT OR
REFERENCE".

**Fix:** a round of side-by-side checks, one piece at a time, each screenshot in Studio held against the same part of
the reference. What actually made the difference:
- **Proportions on the screen people use.** On a PC window the HUD was 1.15x and looked lost; the reference is a phone
  screen. Size the PC HUD by the window's height (here `clamp(h / 620, 1.15, 1.6)`) and multiply frame Positions by it
  (a frame's own UIScale never moves the frame).
- **The arrangement in the picture** (a 2x2 menu grid, boost pills stacked under the backpack), even where the old
  design doc said "a column on PC".
- **Each button its own meaning colour** (BOOK purple, GOALS teal, ADVENT red), not one pale colour for all.
- **Material details at real thickness:** a drawn 9-slice snow cap that hangs over the edge, a gloss gradient plus a
  white highlight bar, heavier outlines on big numbers, icons bigger than their button so they poke out.
- **Every small state in the picture:** padlocks in the middle of future doors, a check plus coins on opened ones,
  chips (YOU'RE HERE / GO / Opens 8 Dec) instead of words on a coloured bar.

**Rule:** before saying a visual task is done, take an in-game screenshot of each screen the reference shows and
compare them yourself, part by part. "The same layout already exists" is the start of the work, not the end. Say
plainly what still differs.
