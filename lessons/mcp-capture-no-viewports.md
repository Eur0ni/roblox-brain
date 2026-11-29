# The MCP's screen capture doesn't draw ViewportFrames

**What happened:** in Airplanes (2026-11-12) the new pet and plane cards looked empty in every
`screen_capture`: the coloured windows were there, the 3D pets and planes inside were not. The models
were really there (each ViewportFrame had its Model, its Camera aimed at it, Visible = true). The
"before" captures of the old cards were empty in the same way, while real players see the pictures.

**Fix:** don't chase it. Check a 3D picture from code instead: the ViewportFrame has a Model with
parts, `CurrentCamera` is set, `ImageTransparency` is 0, its `AbsoluteSize` isn't 0. Ask the person to
look at it in their own playtest, and put that check on the roadmap.

**Also (Snow Day Shovelers, 2026-11-29):** in the same playtest the PC captures showed empty shop cards and a black
world behind the open window, while the real Studio window (seen with `tools/desk-click/screen.ps1 shot`) showed both,
and a Device Simulator capture (iPhone 7) showed the 3D cards too. So a desktop shot or a phone-sized capture is a way
to really see them.

**Rule:** in a Claude capture, an empty ViewportFrame proves nothing. Flat ImageLabels do show, so test
the layout on a menu with pictures (items) and the 3D views by reading their properties.
