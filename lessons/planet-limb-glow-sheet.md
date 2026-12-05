# A planet's air glow: a camera-facing SurfaceGui sheet, sized from the visible edge, turned the right way

**What happened:** Odyssey 9, 2026-12-05/06. The thin air glow round Earth (a ring picture, bright on +X, the planet's
edge at 0.926 of the half-width). A BillboardGui drew the ring far outside the planet up close. The sheet version that
replaced it then had its bright arc on the near-black night side: it sat on the planet's true edge, past where the lit
part ends, so a reviewer read it as "1.3x too big". The roll was 180 degrees off. Jupiter's ring needed a part wider
than 2048 studs, got clipped, and ended up hidden behind the planet.

**Fix:** a thin Part at the planet's centre, `CFrame.lookAt(centre, camPos, cam.UpVector)`, a SurfaceGui on its Front
face (LightInfluence 0, FixedSize), the ImageLabel filling it. Each frame:
- size = 2 x R / sqrt(1 - R^2/d^2) x 1.08 (the outline of a sphere seen from distance d, measured in the plane through
  its centre; 1.08 because the picture's edge is at 0.926);
- the front face looks at the camera, so the viewer's right is the sheet's **-RightVector**, and GUI rotation turns
  clockwise: `Rotation = -deg(atan2(sun·Up, -(sun·Right)))`;
- over 2000 studs: move the sheet toward the camera along the same line and scale it by the distance ratio
  (`at = camPos - toCam * (2000 / w)`), so it covers the same circle on screen.

**Rule:** for screen-facing sheets, work out the viewer's axes (front face toward the camera = mirrored right) instead of
flipping signs until one frame looks right; check the arc in a shot where the sun is to one side. Parts stop at 2048
studs. Related: `space-lighting-for-planets`.
