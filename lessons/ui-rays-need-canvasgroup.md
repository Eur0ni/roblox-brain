# Light rays in a rounded UI box: put the turned stripes in a CanvasGroup

**What happened:** Airplanes' new cards (2026-11-12, `src/client/Ui/CardKit.luau`) show light rays behind
Legendary and Mythic pictures: 12 thin white Frames turned in steps of 15 degrees. `ClipsDescendants` does
not cut turned (rotated) children, so the stripes would stick out of the rounded picture window.

**Fix:** put the stripes in a `CanvasGroup` the size of the window, with the same `UICorner`. A
CanvasGroup draws everything inside it into one picture and cuts that to its own rounded shape, turned
children too. Keep the 3D picture (ViewportFrame) outside it, as a sibling on top, so it doesn't depend
on the group. Only windows that need rays show the group (`Visible = false` otherwise): each visible
CanvasGroup costs a texture, which matters on phones with many cards.

**Rule:** anything turned that must stay inside a rounded box goes in a CanvasGroup; everything else
in the box stays outside it.
