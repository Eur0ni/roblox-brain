# Phones need their own HUD layout, and a phone preview on the PC to check it

**What happened:** Airplanes, 2026-11-13. The whole HUD was a 1280x720 design scaled to fit. On a phone held sideways
(about 750x330 points under Roblox's top bar) that came out at ~0.46: tiny buttons, and Roblox's thumbstick (bottom left)
and jump button (bottom right) sat on the side columns and the corner chip. Jakub: "it wasn't great on the phone".
Step 1 (a bigger two-column layout) still wasn't right on his real phone: the stats covered the middle and the character,
the gear sat between Wins and the boss timer, the boss face hung onto the button under it.

**Fix:** the [DeviceLayout module](../modules/DeviceLayout/) (phone / tablet / PC) and a phone layout in `Hud.layout()`:
the stats in the Roblox top bar's row (`-GuiService:GetGuiInset().Y`), a thin level bar under them, the boss pill in the
top right with a 2x2 grid under it, the left buttons as a 3-column grid with Settings in it, both bottom corners empty,
everything at 85% of what fits, every window sized to fit when it opens. Gaps worked out from the real on-screen sizes
(shadows, depth layers, pictures sticking up, badges) and checked by code. A DEV "Phone preview" shows it on a PC.
Jakub wanted one thing back that the list had removed: the friend bonus pill, "or I wouldn't even know it exists".

**Rule:** from the first HUD, put every container in one "Screen" frame and give phones their own layout (module README
has the recipe). Keep the bottom corners free, the middle of the screen clear, side buttons up top, and windows that fit
~315 points of height. Measure gaps in code, not by eye. Never remove the only thing that shows a feature exists: move it.
Check with the preview, then on a real phone.

**What the preview can't show (2026-11-24):** it draws a phone-sized HUD box over the PC's own 3D view, so anything placed
by projecting a world point to the screen (`WorldToScreenPoint`: an arrow at a gate down the lane) lands in the wrong
place in the preview; and full-screen layers (a guide's task bar) sit relative to the PC screen, not the box. Check those
in code (is the point on screen, does it overlap the HUD) and on a real phone. Bigger touch buttons: measure the gap to
Roblox's jump button on EVERY preview size; the smallest phones (667x315, 640x302) are where it closes up (a HOLD button
that cleared the jump by 56 points on an iPhone 14 cleared it by 9 on an SE). The DEV menu's own button list scrolls:
set its `CanvasPosition` so the button is on screen before an MCP click, or the click lands off screen and does nothing.
