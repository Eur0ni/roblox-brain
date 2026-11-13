# DeviceLayout: a HUD that fits phones, tablets, PCs and consoles

From Airplanes (2026-11-13, PRs #120, #121 and #122). The HUD was one 1280x720 design scaled to fit; on a phone held sideways
(~750x330 points under the Roblox top bar) it came out at ~0.46, tiny, with Roblox's thumbstick (bottom left) and jump
button (bottom right) sitting on the side columns. Jakub played it on his phone and wrote a list; this is the result.

**Files:** `Device.luau` → `src/client/Ui/Device.luau`; `PadIcons.luau` (the pad's button pictures) → `src/client/Ui/`. The HUD part (below) lives in your own `Hud.luau`; Airplanes'
`src/client/Ui/Hud.luau` is the full worked example.

## The HUD recipe

1. **One `Screen` frame** in the HUD's ScreenGui (`IgnoreGuiInset = false`, `ScreenInsets = CoreUISafeInsets` for
   notches). Every corner container (Top, Left, Right, Bottom, Center for windows, BottomRight) sits in it, each with its
   own UIScale. Remember each container's PC anchor/position/size, so a layout function can put them back.
2. **`Hud.layout()`** runs on start, on `gui.AbsoluteSize` changes and on `Device.onChanged`:
   - PC / tablet: the old way, `min(X/1280, Y/720)` for every container.
   - Phone: one scale for everything, `min(X/1000, Y/600) * 0.85`, and the phone positions:
     - **Top row in the Roblox top bar's row:** the Top container at `y = -GuiService:GetGuiInset().Y + 4` (a ScreenGui
       doesn't clip, so negative offsets draw in the top bar's band, next to Roblox's menu/chat buttons). Move the stat
       pills to y 0, the level bar right under them and thinner, the small text line smaller (keep each piece's PC and
       phone position in a table, `placeTop(phone)`). The middle of the screen stays clear.
     - **Left buttons:** swap the UIListLayout for a UIGridLayout (3 columns, `FillDirectionMaxCells`), at the top left,
       ending above the thumbstick. Settings goes in as the grid's last button; the round gear hides.
     - **Right buttons:** a 2x2 grid under the boss/timer pill in the top right corner, right-aligned with it
       (`Device.slot`). An info pill (friend bonus) goes under the grid.
     - **Both bottom corners empty** (thumbstick, jump button). Hints at the bottom centre or under the top row, never
       on the character; a tutorial bar smaller (UIScale 0.6) and under the top row.
3. **Windows that fit:** a hook in `UiKit.popIn` (`UiKit.beforeWindowOpens`) sets the Center container's scale for the
   window that's opening: `min(X*0.96/width, Y*0.92/(height + 60))`, the title tab included. Design windows ~500-650
   high and they still open whole on a 315-high phone.

## Gaps (measure, don't guess)

The first try had 0 px between the boss pill and the buttons, though the numbers said 12: the pill is 64 high but 78
with its depth layer and shadow, each brick button is 66 + 6 depth, its picture sticks up 19 above it, and a "!" badge
sticks out of a corner. Put those real sizes in the slot maths (`row = PILL + GAP + STICK`, GAP 24 design ≈ 11 px on a
phone, columns 36 apart for the badge), keep the boss face/badge inside the pill's height, and **check with code**:
take each child of the container, the min/max of all its visible descendants' AbsolutePosition/AbsoluteSize, and report
overlaps and the smallest gap. Airplanes ended at 0 overlaps, smallest gap 7 px (a badge's tip), on both phone sizes.

## Tablets (iPads)

A tablet is a touch screen too: thumbstick and jump button in the bottom corners. Give it the **touch layout**, not the
PC one (the PC layout's left column reached the thumbstick and the corner pill sat under the jump button). Same scale
rule (`min(X/1000, Y/600) * 0.85`, up to 1.1), so it's bigger than on a phone; the left grid in **2 columns** (3 reached
the level bar on an iPad's narrower-for-its-height screen), starting a little lower; windows up to full size.

## Consoles (Xbox, PlayStation)

`GuiService:IsTenFootInterface()` → "console". A TV seen from the couch:
- the PC layout **10% bigger**, but the tall side columns stay at what fits the height (bigger, they grew into the gear);
- everything inside the **TV safe area**: the Screen frame at 92% of the screen, centred (TVs can cut the edges off);
  lift a bottom-anchored hint a little more (its shadow poked past the line);
- **controller support**, or a console player can't play at all:
  - throwing: hold the **right trigger** (`Enum.KeyCode.ButtonR2`) like the mouse button, let go to throw; not A
    (jump). Hints say "HOLD the right trigger" when `Device.usingGamepad()`.
  - windows: when one opens with a gamepad connected (`UserInputService.GamepadEnabled`), set
    `GuiService.SelectedObject` to its first real button (top-left first, skipping the close X) after a `task.defer`;
    **B** closes the window opened last (keep each window's onClose and an open-order list in the UI kit); the dark
    full-screen backdrop button gets `Selectable = false`; clear the selection when its window closes.
  - **Roblox's own UI navigation (the View/Select button) is not enough:** Jakub, with a PS4 pad, couldn't press
    anything or join the boss. Roblox's console guidelines say every key action needs its own button and its picture
    on screen. Airplanes' scheme (`GamepadActions.luau`, one InputBegan handler): **R2** throw (hold), **L1** the
    menus (`GuiService.SelectedObject` = the first side button; the stick moves, Cross/A presses, L1 again or B
    leaves), **Triangle/Y** the main "join" action, **B** closes the window opened last (or leaves the menus). Square/X
    stays for ProximityPrompts, which show it themselves. A stays jump.
  - **The pad's own pictures on the buttons** (`PadIcons.luau` here): `UserInputService:GetImageForKeyCode(keyCode)`
    gives PlayStation shapes or Xbox letters for the pad that's plugged in. Put them on the things they press (L1 on
    the first side button, R2 on HOLD, Triangle on JOIN, B on each window's close X), visible only while
    `usingGamepad()`. Better than a separate hints panel: the screen corners are full on PC and console.
  - **Testing without a pad:** the Studio MCP's `user_keyboard_input` can press `ButtonL1`, `ButtonY`, `ButtonB`,
    `ButtonR2`... and your InputBegan handlers get them. But they count as keyboard input (`GetLastInputType` =
    Keyboard), so the pictures don't show, and Roblox's own "A presses the selected button" doesn't happen: check those
    two with a real pad.
- Setting `SelectedObject` with no controller connected (the DEV console preview on a PC) makes Roblox warn: only do
  it when `GamepadEnabled`.

## The DEV phone preview

A DEV button cycles big phone (750x332), small phone (667x315), tablet (1024x708), console (a TV at 1280x720, the
safe area drawn as a line), off: `Device.setPreview{ kind, size }`.
`Hud.layout()` then sizes the Screen frame to that, centred on the PC screen (no clipping: the top row sits above it), and
draws rings where the thumbstick (`(110, h-100)`, 130 across) and the jump button (`(w-95, h-85)`, 90 across) would be,
plus a fake 58-high top bar with three menu buttons on its left. You (and Claude, with screenshots) can then check the
phone layout without a phone. Studio's own device emulator can't be driven from Claude's tools; this can.

**Rule:** from the first HUD, every container in one Screen frame, a phone layout, the bottom corners free, and a check
with the preview (and the overlap code) before calling phone work done. Then the real phone.
