# ScrollingFrame.CanvasPosition is in screen pixels, not layout units

**What happened:** the Airplanes Plane Shop should open scrolled to the plane you fly. The code
set `CanvasPosition.Y = row * (cellHeight + gap)` from the layout's numbers. It landed half a
row too high: the HUD has a UIScale for the screen size (cards were 237 px, not 205) and the
window's pop-in animation scales it too, but `CanvasPosition` is in real pixels.

**Fix:** measure a real card: `scale = card.AbsoluteSize.Y / CELL_HEIGHT`, then
`CanvasPosition = Vector2.new(0, row * (CELL_HEIGHT + GAP) * scale)`. Run it every frame while
the window pops in (about 0.4 s), so it stays lined up as the scale changes. Example:
`scrollToEquipped` in Airplanes `src/client/Ui/PlaneShop.luau`.

**Rule:** anything that compares layout sizes with `CanvasPosition`, `AbsolutePosition` or
`AbsoluteSize` must convert with a measured scale. Check it by reading the target's
`AbsolutePosition` relative to the frame, not by eye.
