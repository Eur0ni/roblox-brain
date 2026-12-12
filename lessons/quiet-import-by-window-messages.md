# Import 3D without taking the person's mouse: window messages, with checks before every Import

**What happened:** Snow Day Shovelers, 2026-12-11/12. The person works on the same computer and said not to take the
mouse or keyboard. Models still had to go through Studio's Import 3D under the group (ZAZR) in the test copy.

**How:** open the importer from the MCP (`open_plugin` MeshImporter / Toggle / Standalone / Feature; between files
close and open it again). A PowerShell script then works only with window messages: it puts the path into the "Open
3D File" dialog, waits for the "Import Preview" window, posts `WM_MOUSEMOVE` + `WM_LBUTTONDOWN` + `WM_LBUTTONUP` to
the preview's first child window for the Creator box, the group's row and Import. `PrintWindow` takes the pictures.
Nothing comes to the front and the cursor never moves.

**Checks that saved an upload:** before any click the script compares the Creator box ("Me") and the "Import as
Package" box (unticked) with saved crops, and presses Import only when the Creator box shows the group. One click
once ticked "Import as Package"; the check stopped it.

**Mind:**
- On a 300% monitor the preview is drawn broken and clicks land wrong. Move that one window to the 100% screen, at
  the back: `SetWindowPos(h, HWND_BOTTOM, x, y, 0, 0, SWP_NOSIZE | SWP_NOACTIVATE)`. Make the script per-monitor DPI
  aware (`SetThreadDpiAwarenessContext(-4)`).
- A "Have you imported this before?" banner pushes the form down: close it first.
- In a new Studio session "File General" can be folded shut: click its header first.
- Exact-pixel crops break when the window is one pixel bigger another day. Then look at the picture yourself and
  read "Creator: <group>" and the empty package box before pressing Import. Never press Import unchecked.
- Docked plugin panels (Rojo's Connect) ignore posted clicks. To find a panel's window, set its PluginGui
  `Enabled = false` from the MCP and see which child window turns invisible; but pressing it needs a real click
  (`rojo-connect-with-a-desktop-click`) or the person.
- In a published place the MCP's `HttpService` calls to `127.0.0.1` are refused ("not in the Assistant HTTP
  allowlist"); in an unpublished test copy they work. So files can be pushed into a test copy, not into the person's
  game. That needs Rojo connected.
- While the "Open 3D File" dialog is open, the Studio process's `MainWindowTitle` can read empty, so a script that
  finds the test copy by its title finds nothing. Remember the process id when you open the test copy and pass it in.
- When the crops don't match, do it in steps and look at a picture between them: unfold, pick the group, read
  "Creator: <group>", then press Import (Snow Day Shovelers `LocalTools/quiet-import/step.ps1`).
