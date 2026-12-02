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
**In a first-person game** (Odyssey 9, 2026-12-02) setting the camera's CFrame does nothing: the game's camera
writes it again every frame. Turn with the real keys instead: `user_keyboard_input` with the Right/Left arrow keys
(measured: about 50° per 0.4 s held), then step back with S if the prompt sits below the bottom of the view. Check
`camera:WorldToViewportPoint(prompt.Parent.Position)` says on screen before pressing E: off screen (just below the
view, 2.7 studs away), E did nothing; on screen, the same key worked.
**Faster: move the body, not the camera.** The MCP's Luau runs in its own VM, so it can't call the game's camera
module (`turnToward`). Read the camera's flat look direction on the Client side, then `PivotTo` the character on the
Server side to `target - look * 5`: the target is straight ahead without turning (Odyssey 9: centrifuge seat, keypad
door, practice Kie, the gantry's lift). Check the spot is free first (`GetPartBoundsInBox`, 2 x 4.5 x 1.5).
Related: [prompt-inside-prop](prompt-inside-prop.md), [mcp-movement-from-client](mcp-movement-from-client.md),
[mcp-tools-leave-the-camera-scriptable](mcp-tools-leave-the-camera-scriptable.md).
