# Hiding spots in first person: send the facing; don't read it back from the body

**What happened:** Odyssey 9, 2026-12-06. A new hiding spot without a door (a nook behind an air scrubber) used the
locker code: the server moves you to the spot's `Inside` attachment, and the client turns the view 0.12 s after the
`Hiding` attribute changes by reading `HumanoidRootPart.CFrame.LookVector`. By then first person had already turned
the body back to the camera's old yaw. Going in, you faced the nook's back wall. The Leave prompt was behind you, and a
ProximityPrompt behind the camera doesn't show, so it looked as if you couldn't get out.

**Fix (Agent 1):** the server sends the look it placed you with (`HideLook` + `HideTurn` attributes), and the client
turns to that value. Played: hiding faces the gap (+X), and leaving faces the room (-Z).

**Rule:** when the server places a first-person player, send the direction along with the move. The client's camera
owns the body's yaw, so reading it back gets the old direction. After building any hide spot, press E in and E out in a
playtest, and check you can see the Leave prompt without turning. Related:
[mcp-prompt-test-camera](mcp-prompt-test-camera.md), [prompt-at-eye-height-first-person](prompt-at-eye-height-first-person.md).
