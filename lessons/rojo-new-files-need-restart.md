# New Rojo folders need a restart

**What happened:** a new entry in `default.project.json` didn't show up in Studio. Once, even
brand-new files weren't synced while edits to existing ones were.

**Fix:** restart `rojo serve` and reconnect the plugin.

**Rule:** after changing `default.project.json` or adding a new folder, restart Rojo and check in
Studio that the new script exists before testing.
