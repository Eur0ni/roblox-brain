# Testing a ProximityPrompt: stand close, and turn the camera to it

**What happened:** in Airplanes, a playtest teleported the character next to an egg stand and pressed E
through the MCP. Nothing opened, twice, and it looked like a bug:
1. The character stood 12 studs from the prompt, and `MaxActivationDistance` was 11.
2. Then it stood close enough, but a teleport doesn't turn the camera, so the camera looked away from
   the egg. With the camera turned to the egg, the same key press opened the window straight away.

**Rule:** to test a prompt, measure the distance to the prompt's part (not to the edge of the prop), and
set `workspace.CurrentCamera.CFrame` to look at it before pressing the key. A player who walks up is
already facing it, so this is a test problem, not a game bug. From what we saw, a prompt behind the camera
doesn't react; we didn't test the exact limit.
Related: [prompt-inside-prop](prompt-inside-prop.md), [mcp-movement-from-client](mcp-movement-from-client.md).
