# Three Roblox UI traps: a tiled image with UICorner, two UIScales, and Positions that don't scale

**What happened:** Snow Day Shovelers HUD v6, 2026-11-27.
1. The Codes window's airmail stripes (an ImageLabel, `ScaleType.Tile`) never showed, though `IsLoaded` was true and
   the size was right. It had a `UICorner`: Roblox doesn't draw a tiled image that has one.
2. An advent door's "appear" UIScale was added to the same frame as the button's press UIScale. Only one UIScale per
   GuiObject works, so one of the two animations silently did nothing.
3. After making the PC HUD bigger (a UIScale per container), the menu grid overlapped the boost pills: a frame's own
   UIScale scales its size and children, never its Position.

**Fix:**
1. Tiled images: no UICorner; inset the image a few pixels inside a rounded parent instead (or clip with the parent).
2. One UIScale per frame: put the second one on another level (the TextButton for "appear", the block inside it for
   "press").
3. Multiply hand-placed Positions by the same scale (`UDim2.fromOffset(x * s, y * s)`), or place things inside one
   scaled container with a layout.

**Rule:** when a picture or animation "does nothing" with no error, check these three first.
Related: [measure-ui-overlaps-in-code](measure-ui-overlaps-in-code.md).
