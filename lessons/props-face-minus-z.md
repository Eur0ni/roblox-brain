# Store props face random directions

**What happened:** many props faced +X, -X or 45 degrees off, so creatures stared at walls.

**Fix:** fix the prop once in the props library (turn it, pivot at the bottom center, facing -Z
at yaw 0, a `Height` attribute), not at each placement.

**Rule:** every prop in the library follows the same convention (`modules/PropKit`, `prepare`).
