# Import clicks that "worked" but did nothing: screen offset, stolen focus, and the importer's second run

**What happened:** Odyssey 9, 5 Dec 2026, night. Eleven Earth areas to import with the autonomous route
(`autonomous-asset-import`). The first import "clicked Import" six times and nothing happened for about 40 minutes.
Every click script reported success because the foreground check passed. Four separate causes stacked up:

1. **The desktop starts at x = -1920.** Two screens; the left one is the second monitor at -1920..0 (`GetClipCursor`
   said `-1920,0 - 1920,1080`). The screenshot is 3840 wide, so a point read off it is `x * scale - 1920`. Clicks at
   x 3194 were clamped to 1919 by Windows and landed on the edge of the left screen (a YouTube video). The older lesson
   `import-3d-by-desktop-clicks` mentions the offset; read it before the first click.
   **Check:** `SetCursorPos`, then `GetCursorPos`. If it isn't where you sent it, the coordinates are wrong.
2. **Other windows take the focus back.** A Windows Terminal whose title spinner changes, Discord and Opera jumped back
   on top within about 150 ms. `GetForegroundWindow` still said "Import Preview" when the click went out, but another
   window was drawn over the spot. **Fix:** pin the Studio window and its Import Preview with
   `SetWindowPos(h, HWND_TOPMOST, ... SWP_NOMOVE|SWP_NOSIZE|SWP_NOACTIVATE)`, then unpin with `HWND_NOTOPMOST` when
   done. Keep the foreground check before every click. Never click without it: an auto-mode reviewer refuses that, rightly.
3. **A just-started Studio may raise its own window; a background script may not.** `SetForegroundWindow` from
   PowerShell is refused while the person (or a device) keeps sending input (idle stayed at 0 s all night).
   Raise by the *Studio* window's title (`earth3`), not by "Import Preview", which is not a top-level window.
4. **The importer must be toggled off and on between imports.** After one import, `open_plugin MeshImporter` says
   "already open" and no "Open 3D File" window comes. `open_plugin ... open=false`, then `open=true`, and the file
   box appears again.

**What doesn't work:** the Import Preview's content is not visible to UI Automation (only the title bar), and a posted
`WM_KEYDOWN Enter` doesn't press Import. So the one click stays.

**The route that then ran 11 imports in about 12 minutes** (Odyssey 9 `art/earth/pack_save.luau`, scratchpad helpers
`imp_one.ps1` and `safe_click2.ps1`):
- toggle the importer off and on;
- fill the file box by UI Automation and pin the preview on top;
- crop a picture of the preview: Creator must be **Me**;
- foreground check, then click Import at the corrected coordinates;
- one MCP call waits for `Workspace.Scene` to stop growing, packs, serializes to `assets/<Asset>.rbxm` and moves the
  pack into `ReplicatedStorage.Assets`.
Then a fresh `rojo build` holds the code *and* the art, which also proves the saved files load.

**Mind:** say what you're doing before taking the mouse; if the person is clearly using the PC, wait. Minimizing your
own terminal is fine, but restore it afterwards.
