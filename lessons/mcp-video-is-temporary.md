# MCP video recordings are deleted when Studio closes: copy them out at once

**What happened:** in Odyssey 9 (Dec 2026), the fresh-start playthrough and a centrifuge ride were recorded with the
Studio MCP's `video_capture` for the owner's morning report. The tool returns paths like
`%LOCALAPPDATA%\Roblox\tmp-capture-storage\mcp\<id>\wob-....mp4`. Studio was closed to free memory for the next job,
and when the report was written the files were gone: that folder is temporary.

**Rule:** right after `video_capture` stops, copy the `.mp4` into the project (for example `docs/review/<topic>/`)
or the scratchpad, before anything closes Studio. Screenshots from `screen_capture` are kept in the session's
tool-results folder and survive; videos don't.
