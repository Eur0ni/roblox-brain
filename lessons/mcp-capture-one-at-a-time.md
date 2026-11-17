# Studio MCP screen captures: one at a time

**What happened:** to look at eight stages of a map, eight `screen_capture` calls (each with its own
camera position) were sent at once. Studio answered three of them; the other five hung for over two
minutes, moved to the background and never came back.

**Fix:** stop the hung calls (`TaskStop`), then take the pictures one call after another. Each one came
back in a few seconds.

**Rule:** never send several `screen_capture` (or other camera-moving MCP) calls in parallel. Send them
one by one; parallel calls are fine for reading code or files, not for Studio's viewport.
