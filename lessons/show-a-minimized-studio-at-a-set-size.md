# Showing a minimized Studio: give it a size, or its 3D view dies

**What happened:** Snow Day Shovelers, 2026-12-12. The test copy was started minimized (so it wouldn't take the
person's focus) and then shown with `ShowWindow(h, SW_SHOWNOACTIVATE)`. Studio restored itself across all three
screens (8340 x 2180) and put up "Unable to create DXGI swapchain" and "Failed to Bind to Workspace. Please restart
Studio". After that the camera's `ViewportSize` read 1 x 1: no screenshots, no mouse clicks, and
`WorldToViewportPoint` gave numbers for a square screen. Code calls still worked, so it looked fine at first.

**Fix:** set the window's normal rectangle before it is shown, in one call:
`SetWindowPlacement` with `showCmd = 4` (show, not active) and `rcNormalPosition` = a normal size on the main screen
(for example 120, 80 to 1720, 980), then `SetWindowPos(h, HWND_BOTTOM, ..., SWP_NOMOVE | SWP_NOSIZE | SWP_NOACTIVATE)`
to keep it behind the person's windows. Script: Snow Day Shovelers `LocalTools/open-test-copy.ps1` (it can also
`rojo build` over the test copy first, and prints the process id).

**If it already happened:** resize the window (`SetWindowPos` with a size), close the error boxes and the window the
normal way (`WM_CLOSE`, then "Don't Save" on its question) so Studio remembers the size, and open it again. Killing
the process doesn't save the size, and the next start breaks the same way.

**Check first:** read `workspace.CurrentCamera.ViewportSize` from the MCP before any picture, click or screen
measurement. 1 x 1 means the window isn't drawing.

Related: `screenshot-needs-visible-studio`, `two-studio-windows`, `quiet-import-by-window-messages`.
