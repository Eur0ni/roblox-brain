# Two builders rendering to the same file names: you review the wrong model

**What happened:** Tidewright Q28, 7 Dec 2026. A queue ran `build_life3.py` (the redesigned Kraken and Sea Serpent)
and then `build_life2.py` (the humpback, shark and the retired Q27 legends). Both wrote `renders/Kraken-*.jpg` and
`Serpent-*.jpg`. The review read the pictures after the queue and judged the redesign a failure, but the pictures were
the old Q27 models, written a few minutes later by the second builder.

**Fix:** a retired model is no longer rendered by the old builder; a new version renders under its own name or the old
builder drops it. **Before reviewing a render, check its timestamp against the log of the job that should have made
it.**

Related: [[compare-renders-in-one-sheet]].
