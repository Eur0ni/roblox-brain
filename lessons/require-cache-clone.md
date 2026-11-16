# require caches modules across MCP calls

**What happened:** in Edit mode, re-running a builder after Rojo changed its source ran the old
version, because `require` returns the cached module.

**Fix:** `require(game.ServerStorage.Tools.BuildWorld:Clone())`. A clone is a new module, so it
runs the current source.

**Rule:** always require a `:Clone()` of tools and configs from the MCP or the command bar.

**Also (2026-11-12, Airplanes):** a `:Clone()` has no Parent, so a module that requires `script.Parent.Something`
fails ("attempt to index nil"). From the MCP that's fine to skip: the MCP runs in its own Luau VM
(`mcp-separate-vm.md`), so `require(original)` there loads the current source anyway. Clone only for the command bar,
or parent the clone next to the original first.

**Correction (Airplanes, 2026-11-16):** the MCP's VM keeps its cache between calls too. After GameConfig was changed,
`require(GameConfig)` from the MCP (Edit mode) still returned the old table (no new eggs), and the checks looked wrong.
What works everywhere: clone it, give the clone another name, parent it next to the original (so `script.Parent` requires
still work), require the clone, then destroy it.
