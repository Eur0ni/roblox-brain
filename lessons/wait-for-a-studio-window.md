# Wait for a Studio window by its MainWindowTitle, with a time limit

**What happened:** Snow Day Shovelers, 2026-11-25. After `Start-Process <place>.rbxl`, a background loop waited with
`until tasklist /v | grep -q "<place>.rbxl - Roblox Studio"`. `tasklist /v` cuts long window titles short, so the
line never matched. Studio had opened within a minute; the session sat waiting for 59 minutes.

**Fix:** wait in the same PowerShell script that opens the place, with a deadline:
`Get-Process RobloxStudioBeta | Where-Object { $_.MainWindowTitle -like "*<place>*" }` every 3 seconds, give up
after about 150 seconds, then wait about 8 more seconds for the place to load. After that, `list_roblox_studios`
shows the new id. Every wait needs an end and a message when it gives up.

**Rule:** never wait on a text match you haven't seen match once. Wait loops get a time limit. Related:
`close-only-your-own-studio`.
