# Raycasts hit a MeshPart's collision shape, not the surface you see

**What happened (Tidewright Q26, 6 Dec 2026):** to check that miniature houses stood on an imported terrain mesh, a
Studio raycast measured the ground 0.1-0.9 studs above the houses' feet. It looked like a placement bug. Blender, on
the same mesh at the same points, measured them exactly on the ground. Some points matched to the millimetre, others
were off: the ray was hitting the terrain's rough collision hull (CollisionFidelity Default), which bridges hollows
such as flat building pads.

**Fix:** measure heights in Blender (BVHTree on the real mesh), or set `CollisionFidelity` to
`PreciseConvexDecomposition` before trusting a ray. A hull is fine for what the game uses the ray for (Tidewright: the
camera keeps its eye above the island).

**Rule:** a ray against a MeshPart is only as exact as its CollisionFidelity. Don't "fix" art placement from a ray
against a Default hull.
