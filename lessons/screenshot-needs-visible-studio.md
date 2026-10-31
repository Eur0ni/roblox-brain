# Screenshots hang when Studio is minimized

**What happened:** the MCP screen capture hung, and RenderStepped effects didn't run in
playtests, while the Studio window was minimized or hidden. Code calls still worked.

**Rule:** before screenshots or visual tests, ask the user to bring Studio to the front.
