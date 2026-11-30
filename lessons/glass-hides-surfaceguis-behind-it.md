# Roblox Glass hides see-through parts and their SurfaceGuis behind it

**What happened:** Odyssey 9, 2026-11-30. The Galley's window pane was a MeshPart with `Material = Glass` (transparency
0.88). Behind it hung Jupiter: 18 invisible parts (Transparency 1) carrying SurfaceGuis with the planet's picture. In the
playtest the window was black. Switching the pane to SmoothPlastic (same colour and transparency) made Jupiter appear
at once.

**Why:** Roblox's Glass material does not draw transparent geometry behind it, and a SurfaceGui on a transparent part
counts as transparent.

**Rule:** a window you look through at anything see-through (SurfaceGui backdrops, particles, beams, transparent
parts) gets SmoothPlastic or plain transparency, never `Enum.Material.Glass`. Keep Glass for panes with only opaque
things behind them.
