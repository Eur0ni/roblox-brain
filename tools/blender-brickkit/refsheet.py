# The check sheet for copying a reference picture (lessons/copy-the-reference-picture-measured.md): renders models
# from three views in a neutral grey studio and puts them on one sheet, each under its reference picture.
# It uses the game's own art/blender/modelkit.py (Airplanes: pictures(), midday_stage(), VIEWS).
#   blender --background --factory-startup --python refsheet.py -- <repo> <art folder> <out.png> <res> id id ...
# An id can carry its reference: id@<picture path>@full (or @top / @bottom for half of a sheet). For the folder
# "planes" the first view is from straight above, nose up.
import importlib
import os
import sys
import traceback

args = sys.argv[sys.argv.index("--") + 1:]
repo, folder, out, res = args[0], args[1], args[2], int(args[3])
ids = args[4:]
sys.path[:0] = [os.path.join(repo, "art", "blender"), os.path.join(repo, "art", folder)]

try:
    import bpy
    import numpy as np
    import modelkit

    # A neutral grey studio, like the reference pictures: colours can be compared (the midday sky tints them blue).
    _stage = modelkit.midday_stage

    def studio(size, center_z):
        result = _stage(size, center_z)
        world = bpy.context.scene.world
        bg = next(n for n in world.node_tree.nodes if n.type == "BACKGROUND")
        bg.inputs["Color"].default_value = (0.62, 0.62, 0.64, 1.0)
        bg.inputs["Strength"].default_value = 0.75
        for obj in bpy.data.objects:
            if obj.type == "LIGHT" and obj.name.startswith("Sky"):
                obj.data.color = (1.0, 1.0, 1.0)
                obj.data.energy = 0.9
        return result
    modelkit.midday_stage = studio
    tmp = os.path.join(os.path.dirname(out), "frames")
    os.makedirs(tmp, exist_ok=True)
    views = ("front", "left", "threequarter")
    if folder == "planes":
        modelkit.VIEWS["top"] = (0.0, -0.02, 1.0)  # straight down
        views = ("top", "left", "threequarter")
    rows = []
    def reference(path: str, half: str, width: int):
        """The top or bottom half of a reference sheet, scaled (nearest) to width."""
        img = bpy.data.images.load(path)
        w, h = img.size
        px = np.array(img.pixels[:], dtype=np.float32).reshape(h, w, 4)
        bpy.data.images.remove(img)
        if half != "full":
            px = px[h // 2:] if half == "top" else px[:h // 2]  # Blender's rows go bottom-up
        out_h = round(px.shape[0] * width / w)
        rows = (np.arange(out_h) * px.shape[0] / out_h).astype(int)
        cols = (np.arange(width) * w / width).astype(int)
        return px[rows][:, cols]

    for entry in ids:
        model_id, *ref = entry.split("@")
        if ref:
            rows.append(reference(ref[0], ref[1], res * 3))
        module = importlib.import_module(model_id)
        stats = modelkit.pictures(module, tmp, views=views, resolution=res)
        print("STATS", model_id, stats)
        row = []
        for view in views:
            img = bpy.data.images.load(os.path.join(tmp, f"{model_id}-{view}.png"))
            px = np.array(img.pixels[:], dtype=np.float32).reshape(img.size[1], img.size[0], 4)
            if view == "top":
                px = px[::-1, ::-1]  # the nose up, as in the reference pictures
            row.append(px)
            bpy.data.images.remove(img)
        rows.append(np.concatenate(row, axis=1))
    sheet = np.concatenate(list(reversed(rows)), axis=0)  # Blender's rows go bottom-up
    h, w = sheet.shape[0], sheet.shape[1]
    image = bpy.data.images.new("sheet", w, h, alpha=True)
    image.pixels.foreach_set(sheet.ravel())
    image.filepath_raw = out
    image.file_format = "PNG"
    image.save()
    print("SHEET DONE", out)
except Exception:
    traceback.print_exc()
    print("SHEET FAILED")
    sys.exit(1)
