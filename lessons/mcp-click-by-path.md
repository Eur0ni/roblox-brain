# MCP clicks: use an instance path without emoji

**What happened:** in Airplanes (2026-11-11) `user_mouse_input` clicks by screen x/y on the DEV panel did nothing,
and `instance_path` failed with "Instance not found" because the button's name had an emoji and a space
("Lighting 💡"). Clicking by path worked once the button had a plain name. Also, `screen_capture`'s
`camera_position` is ignored in a playtest (the player's camera wins).

**Fix:** rename the button for the test from the Client side (`b.Name = "LightingBtn"`), or give new buttons
plain names in code, then click `...LightingBtn.Body.Button` (the TextButton inside). For a playtest picture,
`BindToRenderStep` at a priority after the camera and set a Scriptable camera there, then unbind.

**Rule:** UI built in code gets plain `Name`s (the label can have emoji). Click by path, not by coordinates.
