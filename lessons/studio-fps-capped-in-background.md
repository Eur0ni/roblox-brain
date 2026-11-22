# Studio holds itself at 60 FPS in the background: measure with its window in front

**What happened:** Grass game, 2026-11-22. With 4,096 grass meshes (1.3M triangles) a playtest showed 60 FPS, down
from about 200 with plain blocks, and it looked like the grass was too heavy. Pointing the camera at the empty sky
also gave exactly 60. Studio's window had lost the front (a terminal, a desktop click): Studio then caps itself at 60.
With the window brought to the front (`tools/desk-click/screen.ps1 front "<place>"`) the same field ran at 205-222
FPS, and the sky view at 222: the grass cost almost nothing on that PC.

**Fix:** bring Studio to the front right before measuring, and measure from the Client side by counting
`RenderStepped` frames for a few seconds while `BindToRenderStep` holds the camera on fixed views: the sky (nothing
drawn), the whole field, the player's own view.

**Rule:** a frame rate of exactly 60 (and a slowest frame around 50) in Studio is the background cap, not a cost.
Always compare with a sky view before blaming a model. A PC number is a ceiling: Studio runs the server, the player and
the editor together, and phones need their own test. Related: `screenshot-needs-visible-studio`.
