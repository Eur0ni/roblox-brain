# Reusing a HUD kit frame for something new: look for painted-in icons, and it can't go narrow

**What happened:** Odyssey 9, 2026-11-30. Two picture frames from the HUD kit got a second job and both went wrong:

- **The BACK plate used the files counter's frame.** That picture has a folder and a disk icon painted into its glass.
  On a PC a key cap happened to cover the folder; on touch the cap is hidden and the BACK plate showed a files icon.
  Fix: the kit's plain hint frame, narrowed with 9-slice (`ScaleType.Slice`, `SliceCenter` leaving 48 px ends,
  `SliceScale` = the frame's own scale) so its ends stay as drawn.
- **The dialogue frame was told to fit a 204-point strip** (subtitles moved beside a close-up on a 667-point phone).
  Its end caps are 400 picture pixels and it scales with its height, so at 4 lines it could not get under 824 points
  and covered the keypad it was meant to avoid. Fix: under 420 points of room, the line goes on a plain solid glass
  plate (the kit's glass colour, a thin amber-dim stroke, rounded corners) sized by its text.

**Rule:** before reusing a kit picture, open it: is anything painted in (icons, labels, glow strips)? Work out its
smallest size from its caps before promising it a narrow or tall box, and have a plain plate of the same material
for the cases it can't do. Check at 667 x 375 with the device simulator, not only with the game's own "phone" switch:
the switch changes the layout, not the screen size.
Related: [phone-hud-in-the-device-simulator](phone-hud-in-the-device-simulator.md),
[device-simulator-device-first](device-simulator-device-first.md).
