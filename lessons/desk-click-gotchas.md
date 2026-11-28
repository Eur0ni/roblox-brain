# desk-click: four ways a click or a typed word goes wrong

**What happened:** 2026-11-28, Snow Day Shovelers and a second screen (Jakub was away, every step from Git Bash with
`tools/desk-click/screen.ps1`):
1. **Negative x** (the second screen is at x = -1920): `screen.ps1 click -202 926` printed `clicked ,`. PowerShell
   read `-202` as a parameter name.
2. **"/command" became a path:** typing `/remote-control` into another Claude terminal sent
   `C:/Program Files/Git/remote-control`. Git Bash rewrites anything that starts with `/` into a Windows path.
3. **A cut-off panel:** a narrow Rojo panel showed "connect"; it was "Disconnect", and the click dropped the session.
4. **Finding a terminal window:** `screen.ps1 windows` lists one window per process, and all Windows Terminal windows
   share one process, so two of the three terminals were missing.

**Fix:**
1. `powershell -Command "& 'screen.ps1' -Action click -A '-202' -B '926'"`.
2. `export MSYS_NO_PATHCONV=1` before the call, and then pass Windows paths (`C:\...`), since `/c/...` stops working too.
3. Read the button's whole word on a screenshot (or widen the panel) before clicking. After a click, shoot again and
   read the toast ("Connected to session ...").
4. `EnumWindows` with class `CASCADIA_HOSTING_WINDOW_CLASS` lists every terminal window with its handle; bring one to
   the front by handle (tap Alt first, then `SetForegroundWindow`).

**Rule:** after every desk click or typed text, take a picture and read what happened before the next step. Take the
shared `SCREEN_LOCK.txt` (RobloxGames folder) while clicking, and delete it when done.
