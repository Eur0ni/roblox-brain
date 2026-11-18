# Step 1 of copying a reference picture (lessons/copy-the-reference-picture-measured.md): crops a part of a picture
# and saves it bigger, with a pixel grid drawn every `grid` source pixels (every fifth line magenta), so outline
# points can be read off it.
#   blender --background --factory-startup --python refcrop.py -- <in> <out> <x0> <y0> <x1> <y1> <zoom> [grid]
# x, y in the picture's own pixels, y from the top.
import sys

import bpy
import numpy as np

a = sys.argv[sys.argv.index("--") + 1:]
src, out = a[0], a[1]
x0, y0, x1, y1 = (int(v) for v in a[2:6])
zoom = float(a[6])
grid = int(a[7]) if len(a) > 7 else 0
img = bpy.data.images.load(src)
w, h = img.size
px = np.array(img.pixels[:], dtype=np.float32).reshape(h, w, 4)[::-1]  # top row first
part = px[y0:y1, x0:x1]
oh, ow = round(part.shape[0] * zoom), round(part.shape[1] * zoom)
rows = (np.arange(oh) / zoom).astype(int)
cols = (np.arange(ow) / zoom).astype(int)
big = part[rows][:, cols].copy()
if grid:
    for gx in range((x0 // grid + 1) * grid, x1, grid):
        c = round((gx - x0) * zoom)
        if 0 <= c < ow:
            big[:, c] = (1, 0, 1, 1) if gx % (grid * 5) == 0 else (0, 0, 0, 1)
    for gy in range((y0 // grid + 1) * grid, y1, grid):
        r = round((gy - y0) * zoom)
        if 0 <= r < oh:
            big[r, :] = (1, 0, 1, 1) if gy % (grid * 5) == 0 else (0, 0, 0, 1)
image = bpy.data.images.new("crop", ow, oh, alpha=True)
image.pixels.foreach_set(big[::-1].ravel())
image.filepath_raw = out
image.file_format = "PNG"
image.save()
print("CROP DONE", out, ow, oh)
