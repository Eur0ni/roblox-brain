# Turning many loose parts round one middle: set their PivotOffset

**What happened (Airplanes, 2026-11-16):** World 4's time portals needed curved glowing arms that swirl round the
portal's middle, and holograms whose pieces turn together. The game already had a simple spinner (`PortalFx`): every
part with a tag turns round its own pivot (`part:PivotTo(home * CFrame.Angles(...))`). A part's pivot is its own centre,
so each arm would just spin on the spot.

**Fix:** move each part's pivot to the shared middle, no Model and no welds needed:

```lua
part.PivotOffset = part.CFrame:ToObjectSpace(middle) -- middle: a CFrame at the portal's centre
part:SetAttribute("SpinSpeed", 0.7)
part:AddTag("PortalSwirl")
```

`GetPivot()` now returns `middle`, so `PivotTo(home * turn)` turns the part round the middle. Every part keeps its own
offset, so a whole swirl (or a hologram made of several bricks) turns as one.

**Rule:** to turn loose parts round a point with a per-part spinner, set `PivotOffset` to that point when you build
them; then the same spinner works for single parts and groups.
