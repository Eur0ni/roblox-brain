# A narrow ceiling cone lights only the floor: the walls go pink, then the room looks flat

**What happened:** Odyssey 9, 2026-11-29, the baked corridor kit in Roblox. With the old lighting (ceiling SpotLights
at a 58-degree angle, warm colour, brightness 2.6), the ivory walls read pink and peach: the cones never reached the
walls 5.5 studs to the side, so the walls were lit only by the warm end-wall tubes and the cool blue ambient. Lowering
the brightness only made the corridor dark.

**Fix:** a wide, soft ceiling cone (Angle 120, Range 16, Brightness 0.8, a nearly white (246, 240, 232)) lights the
walls evenly; warm amber stays local in short PointLights on one wall (Range 6.5, Brightness 1.1), so it doesn't tint
the opposite wall; Neon lenses a warm white, not amber (amber Neon plus Bloom blew out in play). The global grade
(exposure, saturation) stayed as it was, so the rooms didn't change.

**Rule:** for a corridor, aim the ceiling light at the walls (they fill the view), keep the warm accent short and local,
and judge the colour in a close shot of a wall too, not only the long view down the corridor.
