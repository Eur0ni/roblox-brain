# Effects added to client copies: keep counts and lists per copy, with weak keys

**What happened:** Tidewright, 7 Dec 2026. `HarborLife` adds smoke, a lamp and a little boat to each close-up island
copy that `IslandArt` makes when the camera comes near and drops when it leaves. It counted smoke with one
module-level number (`smokeOn += 1`) and kept every created Instance in one global list for `stop()`. After a tour
of all 21 islands the probe said "smokes 83" with two islands on screen. The global list also held references to
copies that were already gone, so they couldn't be garbage-collected.

**Fix:** Keep `madeOf[copy]` and `smokesOf[copy]` in tables with `__mode = "k"`. When a copy is dropped, its entry goes
with it. Build the live totals on each scan from the copies that are on screen now. `stop()` walks `madeOf`.

**Rule:** Anything you attach to an object another module owns is counted and remembered *per object*, in weak-keyed
tables. Global counters drift as soon as the owner removes things without telling you.
