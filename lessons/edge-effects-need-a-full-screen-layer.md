# Screen-edge effects need a layer over the whole glass (notched phones)

**What happened:** Airplanes, 2026-11-16. On Jakub's phone the glow that flashes round the screen's edges ended in a
straight line short of the glass's edge, with a bare strip on each side. It lived in the HUD's ScreenGui, which has
`ScreenInsets = CoreUISafeInsets`: on a notched phone held sideways that layer is a box inside the notch, the rounded
corners and Roblox's top bar. `IgnoreGuiInset = true` isn't enough either: it still keeps the notch margins
(`DeviceSafeInsets`). A full white flash looked fine only because Roblox stretches a frame that covers the whole
safe area by itself; edge strips and streaks don't get that.

**Fix:** one helper for effect layers:

```lua
local gui = Instance.new("ScreenGui")
gui.ScreenInsets = Enum.ScreenInsets.None -- no notch, corner or top bar margins
gui.ClipToDeviceSafeArea = false
gui.DisplayOrder = -1 -- under the HUD (or above it for a flash)
```

Edge glows, speed lines, flashes and fades go in such a layer. **Buttons and words never do**: they'd sit under the
notch. Keep them in the HUD's safe-area layer.

**The guide too:** the tutorial's screen arrow and speech bubble were a fixed pixel size, so on a phone the bubble was
half the screen wide. Anything drawn outside the HUD's scaled containers needs its own `UIScale` by kind of screen
(0.5-0.6 phone, 0.85 tablet, 1.2 TV), its offsets multiplied by the same number, and a clamp that keeps it inside the
screen. Give that layer the HUD's insets, so a point on a HUD button is the same point in it.

**Check:** `tools/desk-click/hud-overlap-check.luau` (run on the Client in a playtest) lists HUD pieces that overlap
or leave the screen box. Run it for every phone in the DEV preview (see `phone-layout-and-preview`); it found a
button reaching into the thumbstick's corner on small phones that nobody had seen.
