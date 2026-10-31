# require caches modules across MCP calls

**What happened:** in Edit mode, re-running a builder after Rojo changed its source ran the old
version, because `require` returns the cached module.

**Fix:** `require(game.ServerStorage.Tools.BuildWorld:Clone())`. A clone is a new module, so it
runs the current source.

**Rule:** always require a `:Clone()` of tools and configs from the MCP or the command bar.
