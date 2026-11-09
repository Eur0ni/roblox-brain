# Several quick edits to one file crash rojo serve

**What happened** (Airplanes, 2026-11-09): several Edit-tool edits to the same `src/` file were
sent at once (in parallel, in one response). Each edit saves through a temp file and a rename,
so Rojo saw the file vanish and reappear several times within a moment and crashed with
"change_processor.rs ... NotFound". Studio kept the old code until Rojo was restarted and the
user clicked Connect again.

**Fix:** restart `rojo serve` (best in a loop: `while true; do rojo serve; sleep 2; done`) and
have the user click Connect in the Rojo plugin.

**Rule:** while Rojo runs, edits to the **same file** go one at a time: wait for each Edit's
result before sending the next. Edits to **different** files can still go in parallel. For many
changes to one file, make one bigger Edit or one Write of the whole file instead of a burst of
small ones. A truncate-and-write in place (Python `open(path, "w")`) is also safe.

See also [rojo-crashes-on-checkout](rojo-crashes-on-checkout.md).
