# A full-screen dim with a hole: reach past the safe area, and no huge UIStroke

**What happened:** Airplanes, 2026-11-24. The guide's spotlight greys the screen except a hole round the button to press.
On the owner's phone two things were wrong: bright strips at the left and right edges (the grey stopped at the safe
area, by the notch and the rounded corners), and a white square round the round HOLD button (four grey rectangles can
only leave a square hole). The first fix, one frame the hole's size with a UIStroke thousands of pixels thick, looked
right on a PC but on Studio's iPhone simulator Roblox drew the stroke's hole as a much bigger rounded box.

**Fix:** the overlay's ScreenGui has `ClipToDeviceSafeArea = false` and the sheets reach past its edges, so the grey covers
the notch area. The hole is four sheets round the button's square (whole pixels, so no seams) plus, inside the square,
a frame with the button's corners whose outline (`BorderStrokePosition.Outer`, as thick as the square) sits in a
`ClipsDescendants` frame the size of the square: it greys the square's corners and nothing else. A medium-thick stroke
(a few hundred pixels) draws its round hole correctly.

**Rule:** a full-screen overlay sets `ClipToDeviceSafeArea = false` (keep buttons and words inside the layer's size). Never
make a hole with a UIStroke much thicker than a few hundred pixels: clip a medium one to the hole's square. Check
overlays on the Device Simulator (`StudioDeviceSimulatorService`, a notched iPhone): the DEV phone preview has no notch.
Setting the device again during Play, from the Client side, gives the touch layout (TouchEnabled true, MouseEnabled false).
