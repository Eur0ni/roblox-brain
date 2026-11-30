# Four traps from one morning: a dark ViewportFrame, clipped TextBounds, and 1x1 viewports

**What happened:** Tidewright, 2026-11-30, a 3D ship preview in a shop and a tutorial card, checked in Studio playtests.
1. The ship in a `ViewportFrame` came out nearly black. Not the lights: a `UIGradient` (the "sky") was a child of the
   ViewportFrame, and a gradient tints **everything** the frame draws, the 3D content included.
   **Fix:** put the sky on its own Frame behind (`ViewportFrame.BackgroundTransparency = 1`, higher ZIndex).
2. A card sized itself from `TextLabel.TextBounds.Y`, but the label was still short, and the bounds came back
   **clipped to the label's height** (the last lines of a long text were cut off). **Fix:** make the label tall
   first, then read `TextBounds` a frame later (`task.defer`), then size the card.
3. A custom **Desktop** device made with `StudioDeviceSimulatorService:CreateDeviceAsync` (1920x1080) gave the playtest a
   **1x1 viewport**. Built-in devices (Xbox One 1920x1080) and custom Phone devices worked. **Fix:** use the Xbox preset
   for 1920x1080, or Studio's normal window for PC.
4. With two Studios maximised on one screen, the one behind rendered a **1x1 viewport** in its playtest (captures
   empty, the camera far off, LODs wrong). **Fix:** bring that Studio to the front (`desk-click/screen.ps1 front`,
   under the screen lock) before a playtest you measure or capture.

**Rule:** before trusting a capture or a measurement, read `workspace.CurrentCamera.ViewportSize` in the Client datamodel:
1x1 means the window or the simulated device isn't really drawing.
