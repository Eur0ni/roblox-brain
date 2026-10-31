# Client animation with PivotTo drifts

**What happened:** a press plate floated a whole stroke too high. The client moved the model with
`PivotTo`, but the server replicated the model's pivot again after the client had started (at
the end of the drop-in tween), and every later move was shifted.

**Fix:** record each part's offset once while the model is at rest, and move the parts from those
offsets (parts that stream in later are added from their resting place).

**Rule:** client-side motion never trusts the live pivot; it works from recorded rest offsets.
