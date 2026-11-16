# Puts pictures captured in a playtest into one sheet (rows of `columns`, each picture `width` wide).
# Run: blender --background --factory-startup --python sheet.py -- out.png <columns> <width> a.jpg b.jpg ...
import math
import sys

import bpy
import numpy

args = sys.argv[sys.argv.index("--") + 1:]
out_path, columns, width = args[0], int(args[1]), int(args[2])
paths = args[3:]
tiles = []
for path in paths:
    image = bpy.data.images.load(path)
    w, h = image.size
    height = round(width * h / w)
    image.scale(width, height)
    pixels = numpy.empty(width * height * 4, dtype=numpy.float32)
    image.pixels.foreach_get(pixels)
    tiles.append(pixels.reshape(height, width, 4))
    bpy.data.images.remove(image)
height = max(t.shape[0] for t in tiles)
gap = 6
rows = math.ceil(len(tiles) / columns)
sheet = numpy.zeros((rows * height + (rows - 1) * gap, columns * width + (columns - 1) * gap, 4), dtype=numpy.float32)
sheet[..., :3] = 0.05
sheet[..., 3] = 1
for index, tile in enumerate(tiles):
    row, column = divmod(index, columns)
    top = (rows - 1 - row) * (height + gap)
    left = column * (width + gap)
    sheet[top:top + tile.shape[0], left:left + width] = tile
result = bpy.data.images.new("sheet", sheet.shape[1], sheet.shape[0], alpha=False)
result.pixels.foreach_set(sheet.ravel())
result.filepath_raw = out_path
result.file_format = "PNG"
scene = bpy.context.scene
scene.view_settings.view_transform = "Standard"
result.save()
print("SHEET", sheet.shape[1], "x", sheet.shape[0])
