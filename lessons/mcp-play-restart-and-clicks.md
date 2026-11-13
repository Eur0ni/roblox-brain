# MCP playtests: wait before restarting, and don't trust clicks on HUD buttons

**What happened:** Airplanes, 2026-11-13. `start_stop_play` start right after a stop said "Game Started" but Studio stayed
in Edit mode (and `execute_luau` then failed with "not available in Edit mode"). Separately, `user_mouse_input` clicks by
`instance_path` on HUD buttons sometimes landed on a different button (the Settings gear click toggled the Guide button,
a "Nice!" click closed the whole window), while the DEV panel's buttons took clicks fine.

**Fix:** after a stop, run something small first (or check `list_roblox_studios` for mode Play) and start again if needed.
Test HUD behaviour from code where possible: give state through DevTools / attributes, read `Visible`, attributes and
`Source` back, and use screenshots only to look.

**Rule:** never conclude "the button is broken" from an MCP click alone; and check the mode after starting a playtest.
