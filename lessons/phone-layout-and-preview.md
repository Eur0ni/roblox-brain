# Phones need their own HUD layout, and a phone preview on the PC to check it

**What happened:** Airplanes, 2026-11-13. The whole HUD was a 1280x720 design scaled to fit. On a phone held sideways
(about 750x330 points under Roblox's top bar) that came out at ~0.46: tiny buttons, and Roblox's thumbstick (bottom left)
and jump button (bottom right) sat on the side columns and the corner chip. Jakub: "it wasn't great on the phone".

**Fix:** `Ui/Device.luau` says phone (touch, short side < 500 points) / tablet / PC, and `Hud.layout()` has a phone
layout: one scale of min(X/1000, Y/600) (~20% bigger), side buttons in two columns at the top (a UIGridLayout swapped in
for the UIListLayout), the right column's slots from one function (`Device.rightSlot`), nothing in the bottom corners,
and each window sized to fit when it opens (a hook in `UiKit.popIn`). PC and tablet unchanged.
A DEV "Phone preview" puts every HUD container in a phone-sized Frame in the middle of the PC screen (ClipsDescendants)
with the thumbstick and jump button drawn as rings, so phone layouts can be checked (and screenshotted) without a phone.

**Rule:** from the first HUD, put every container in one "Screen" frame and give phones their own layout: keep the bottom
corners free (thumbstick, jump), side buttons up top, and windows that fit ~330 points of height. Check it with the
preview before calling phone work done.
