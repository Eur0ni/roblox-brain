# Device Simulator: choose the device before the orientation

**What happened:** Tidewright, 2026-11-28. A phone check called `StudioDeviceSimulatorService:SetOrientationAsync`
and then `SetDeviceAsync("iphone_7")` inside one `pcall`. The first call failed ("orientation can only be set on mobile
(phone or tablet) devices": no device was active), so the pcall stopped before the device was set, and the whole
"phone" test ran in the PC viewport. It looked fine, which was the trap: the screenshot showed a normal PC layout.

**Fix:** `SetDeviceAsync(id)` first, wait 0.2-0.3 s, then `SetOrientationAsync`, and always return
`svc:GetDeviceAsync()` and `workspace.CurrentCamera.ViewportSize` to prove the device is on (iPhone 7 = 666 x 374).
Set the device in Edit mode before Play (setters fail on the Play server). Afterwards `StopSimulationAsync()`.

**Also:** the iPhone 7 (667 x 375) is the narrowest phone in the list and its GUI is 316 px high under the top bar:
Jakub's "~315 points" budget. In Play, the MCP's Edit-side code can't read PlayerGui, but Client-side code can read
`AbsolutePosition` to measure overlaps.

**By hand (Studio of December 2026):** the "Current device" dropdown above the 3D view lists only desktop sizes. The
phone is behind the small device-type icon to its left: one click shows an iPhone 17 Pro in landscape, drawn small in
the middle of the view (crop that area for pictures; about 630 x 290 screen pixels at 1920 x 1080). The laptop icon
next to it goes back to the desktop. A touch layout shows, so it is a real phone-layout check (device emulation),
still not a phone.

**Rule:** after switching devices, check the device id and viewport size in the same call before trusting a picture.
Related: `modules/DeviceLayout`, the Roblox skill `rbx-device-simulator-lua`.
