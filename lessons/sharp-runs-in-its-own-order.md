# sharp (Node picture tool) runs its steps in its own order

**What happened:** on 2026-11-15 (Airplanes) a small Node script made the 23 pictures for the Robux items with `sharp`
(cut a model out of its render, draw a dark outline round it, put it on a sunburst). Three things silently did nothing:
no outline, no cut-out, and no error.

**Why, and the fix:**
- One `sharp(...)` chain is **not** run in the order you write it. `threshold` runs **before** `blur`, whatever the
  order of the calls. And calling `blur()` twice keeps only the last one.
  Fix: one step per chain. Blur, make a buffer; threshold that buffer, make a buffer; soften that one.
- `removeAlpha()` and `joinChannel()` in the same chain: the new alpha is removed again.
  Fix: `removeAlpha().raw().toBuffer()` first, then a new `sharp(raw, ...)` and `joinChannel` on that.
- `trim()` keeps faint glow and shadow pixels, so the subject comes out small. Find the box of pixels with alpha of 60
  or more yourself and `extract` it.
- Growing a shape for an outline: blur the alpha by `radius / 1.48`, threshold at 18. Shrinking by a pixel: blur 1.2,
  threshold 205.

**Cutting a model out of its studio render** (pale flat backdrop with a soft shadow):
- A model's grey metal can have exactly the backdrop's tint, only darker, so picking by colour family eats it.
- Fill in from the picture's edges through pixels within 6 of the backdrop's exact colour. Then follow the shadow (a
  smooth fall-off, steps of 5 or less) only in the lower half, where the ground is.

**The rule:** after every picture script, look at the picture close up. "It ran" says nothing. Text that looks fine can
hide that the same step failed on everything else.
