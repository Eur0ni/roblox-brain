# A world prompt at hand height lands under the subtitles on a small phone

**What happened:** Odyssey 9, 2026-12-01. The generator's Repair prompt hung in front of the fuse door at hand height
(3.6 studs). On PC it was fine. On the Galaxy A06 (705 x 338 points) it projected to y 238, and the subtitle box covers
about y 224 to 290: whenever ANVIL spoke, which is often, the Repair button was hidden. Raising the prompt's part to
the door's top edge (4.2) put it at y 171, the middle of the screen.

**Rule:** put a ProximityPrompt's part near eye height (about 0.5 below the eye), not at the hand. Check it with
`Camera:WorldToViewportPoint(part.Position)` from where the player stands, on the smallest phone, against the
subtitle box and the touch buttons. Look at it with a desktop screenshot: the Studio MCP's screenshot doesn't show
BillboardGuis under the device simulator.
Related: [mcp-prompt-test-camera](mcp-prompt-test-camera.md), [prompt-inside-prop](prompt-inside-prop.md).
