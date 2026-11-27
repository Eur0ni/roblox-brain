# Stylized heroes, realistic monsters: don't chase realistic people for a Roblox crew

**What happened:** Odyssey 9, 2026-11-27/28. The realistic Kie (a monster made of keys) worked first time and Jakub
loved it. Then he asked for the crew (six people styled after streamers) "as realistic as the Kie". It took a full day:
14 research agents for the looks, an MPFB human base, about 30k real hair curves per beard, 12 critic agents, three
render passes. The critics scored 3-6/10, and Jakub's verdict was "they all look off". We went back to a distinctive
Roblox-style crew and kept the realistic Kie.

**Why:** a monster can be anything, so nobody knows what "wrong" looks like. A human face falls into the uncanny
valley: every small error (skin a shade off, a stiff smile, hair that sits on the head like a hat) reads as wrong.
Streamer look-alikes are worse, because players compare them to faces they know. A Roblox export (hair as flat cards,
baked textures, 20k triangles) would make realistic people look worse still.

**Do this instead:**
- Ask early: realistic monsters and sets, stylized people. That mix is normal in Roblox horror, and the heroes stay
  readable.
- Make stylized people recognisable through the silhouette and signature props: hair shape, beard, hat, headset,
  glasses, shirt colour, build and height. The research on each person's look is still worth doing.
- One quick realistic test face before a big push. If it looks off at pass 1, stop and ask, don't polish for a day.

**MPFB traps, if you do build realistic people** (see also [realistic-humans-need-a-base-mesh](realistic-humans-need-a-base-mesh.md)):
- MPFB leaves the body's modifiers off in the viewport, even the Armature, and setting an expression turns them off
  again. Switch them on yourself, or every measurement uses the unposed body.
- With a rig, eyes, brows, lashes and shoes are children of the rig, not of the body.
- `joint-mouth` sits inside the head and `joint-jaw` at the chin: take the mouth from the face surface instead.
- Face-unit expressions stop at 1. Set the shape key's `slider_max` to 2 for a stronger look (wide eyes).
- Blender hair node assets: in "Generate Hair Curves" use Surface Source "Object", or you get zero curves. Keep
  Curl's guide distance tiny (it is in metres), or every strand becomes one giant coil.
- Cycles on a 4 GB laptop card (GTX 1650): 256 px tiles and a low viewport hair amount, or Windows kills the GPU
  driver mid-render (a "TDR" timeout) and Blender crashes.
- Write a per-vertex mask before you delete faces in bmesh: deleting renumbers the vertices.
- Never call a whole-mesh helper inside a list comprehension over vertices (a 35-minute hang). Compute it once.
