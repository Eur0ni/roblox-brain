# Testing a phone HUD in the Device Simulator: five traps

**What happened:** Tidewright, 2026-11-30. A phone-first match HUD was built and tested at 844x390 and 667x315 in the
Studio Device Simulator (custom phones), driven by the MCP. Five things cost time:

1. **A 29-point button lost the tap.** The coach's "Got it" was 120x40 in the HUD's units, and the HUD's UIScale on
   phones is 0.72, so on screen it was 86x29. The MCP's click by `instance_path` arrived as a touch 6 points above it
   (UserInputService saw it; the button never fired). Made it `math.ceil(44 / scale)` tall (45 on screen): the tap worked.
2. **`IgnoreGuiInset = true` doesn't change `AbsolutePosition`.** A full-screen ScreenGui still reports
   `AbsolutePosition` from under Roblox's top bar; `Camera:WorldToViewportPoint` gives whole-screen points. Mixing the two
   put rings and toasts 58 points off. One helper, `origin() = AbsolutePosition + (0, GuiService:GetGuiInset().Y)`, and
   keep every shared rectangle in whole-screen points.
3. **Switching phones during a playtest:** the Edit datamodel isn't there while playing ("Edit datamodel is not
   available in Play mode"), but `StudioDeviceSimulatorService:SetDeviceAsync(name)` works from the **Client** datamodel.
   Back to normal: `StopSimulationAsync()` in Edit (`SetDeviceAsync("")` errors: "device not found").
4. **Fonts miss symbols.** Merriweather has no ▸ ◂ ✕: they draw as nothing. ▶ ◀ × work. Check every arrow and close sign
   on screen, not in the code.
5. **A dev switch flipped mid-match.** Every layer that hides itself for the new HUD must also listen to the switch:
   the old HUD's plates stayed hidden after switching off, and an old offer card stayed up next to the new one after
   switching on. Test: switch off mid-match, and switch on while a card is open.

**Also useful:** to say "no island is hidden by the HUD" for every seat, project the islands with a model of the camera
(focus, pitch, distance, FOV) and compare the model with the real `WorldToViewportPoint` for your own seat first (here:
18 points apart at worst). Then report the count with a safety margin too, not only the bare count.

**Rule:** on phones, size touch targets in on-screen points after every UIScale (44 or more) and measure them in a
playtest; keep screen rectangles in one coordinate space; and test a dev switch both ways in the middle of a match.
