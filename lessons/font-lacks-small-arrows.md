# Small triangle arrows show as boxes in Merriweather

**What happened:** Tidewright, 2026-11-28. The island panel's "More ▸", "◂ Back" and "Callout ▸" buttons had shown an
empty box instead of the arrow since Phase 2. Nobody noticed in code or tests; it only shows on screen.

**Test:** one label in the game font with candidates, one picture. In Merriweather (Bold): `▶ ◀ › ‹ » « → ← ▼ ✓ ·` and
the lock emoji all draw; the small `▸ ◂` (U+25B8, U+25C2) do not.

**Fix:** use `▶ ◀` (or `› ‹`). Swap characters with a small Node script that reads and writes UTF-8 (a Git Bash `grep`
counts bytes, so `[◂▸]` also matched `▶` and looked as if nothing changed).

**Rule:** any symbol that isn't a plain letter gets one on-screen check in the game's own font before it ships.
Related: `ui/README.md` (emoji from Unicode 12 or older).
