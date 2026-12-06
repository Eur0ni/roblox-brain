# Blender scripts: three traps that wasted a render round

**What happened:** Odyssey 9, 4 Dec 2026, a queue of six prototype renders.
1. **A comment ate code.** Small fix scripts appended `   # r2: why` to the end of a line, but the "end" was in the
   middle of an expression: `...strength=16.0)  # comment,` lost its comma, and `Vector(...)   # comment) @ Matrix...`
   lost the rest of the line. Python refused to start the script, and the queue's log showed only "Blender quit",
   because the SyntaxError went to stderr, which the log didn't capture. A 5-second job with 180 MB peak looked like
   success.
2. **Copies inherit "hidden".** The build parts were hidden (`hide_render = True`) and placed with `obj.copy()`. Every
   copy was hidden too, so all nine raygun pictures showed no gun at all.
3. **The swing transform was applied twice** to a hatch latch (once to its pivot point, once to the object), so it
   landed in the wrong place.

**Fix:**
- Put the reason comment on its own line above, never after the code, when a script edits a script.
- Before queueing, parse every script in one go:
  `blender --background --factory-startup --python-expr "import ast; [ast.parse(open(f, encoding='utf-8').read()) for f in [...]]"`
  (print OK/BAD per file), and send stderr into the job log (`2>&1`).
- Treat a render job that ends in seconds as a failure until its PNGs are checked.
- After `obj.copy()`, set `c.hide_render = c.hide_viewport = False`.
- Apply a hinge transform once: either move the pivot or multiply the object's matrix, not both.

**Rule:** syntax-check before the queue, log stderr, and look at the first picture of every job before calling the round done.

**Third trap (Odyssey 9, 2026-12-07): "new verts = index >= N" is wrong in bmesh.** A helper built a shape into a
shared bmesh, then moved "its" verts as those with an index past the count before it. `bmesh.ops.create_uvsphere`
(and ops that delete) reuse freed slots, so old verts got moved too and one part of the Master Key's head blew up to
13 studs. Fix: tag verts instead: set `v.tag = True` on everything that exists, build, then transform only
`not v.tag` and tag them. Check each part's dimensions in the log after a build.
