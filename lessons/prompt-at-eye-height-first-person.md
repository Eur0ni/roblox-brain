# In first person, a prompt on the floor is off-screen

**What happened:** in Odyssey 9 the plane's "Board" prompt sat on the door sill. In first person, standing at the door
and looking ahead, the prompt was below the bottom of the screen, so players walked past it. A test with the camera
pointed at the door showed it at once; a player looking straight ahead never saw it.

**Fix:** the prompt hangs from an Attachment raised about 2 studs (eye height), on the same part.

**Rule:** in a first-person game, put prompts between waist and eye height, and test them with the camera looking
straight ahead from where a player walks up, not pointed at the prompt.
Also: `GetPartBoundsInBox` and raycasts skip parts with `CanQuery = false`. A placement check can call a keypad
"floating" when it sits on art that has CanQuery off; turn CanQuery on just for the check.
Related: [mcp-prompt-test-camera](mcp-prompt-test-camera.md), [prompt-inside-prop](prompt-inside-prop.md).
