# Close only your own test Studio, matched by its window title

**What happened:** Grass game, 2026-11-22. Each test ran in a throwaway copy of the place (`rojo build` into the
scratch folder, opened with `Start-Process`), so the person's own Studio windows stayed untouched. To rebuild, a
command closed every `RobloxStudioBeta` process. The safety check refused it: it would also have closed any Studio
the person had open, with unsaved work.

**Fix:** find the window by its title and close only that one:
`Get-Process RobloxStudioBeta | Where-Object { $_.MainWindowTitle -like "*scratchpad\bagloop-test.rbxl*" } | ForEach-Object { Stop-Process -Id $_.Id -Force }`.
Stop the playtest first. The Server & Clients windows close with the edit window's red stop button.

**Rule:** never close Studio by process name alone. Test in your own copy of the place and close it by its title.
Related: `server-and-clients-from-the-mcp`.
