# Turn a folder of JPEG frames (0000.jpg, 0001.jpg, ...) into an H.264 MP4 with Blender's own FFmpeg (no separate
# video tool on this laptop). Light: no 3D rendering, only the sequence editor.
#   blender -b --factory-startup --python frames_to_mp4.py -- <framesDir> <out.mp4> <fps>
import os
import sys

import bpy

argv = sys.argv[sys.argv.index("--") + 1:]
frames_dir, out_path, fps = argv[0], argv[1], int(argv[2])
files = sorted(f for f in os.listdir(frames_dir) if f.lower().endswith(".jpg"))
assert files, "no frames"

scene = bpy.context.scene
se = scene.sequence_editor_create()
strips = se.strips if hasattr(se, "strips") else se.sequences
strip = strips.new_image(name="frames", filepath=os.path.join(frames_dir, files[0]), channel=1, frame_start=1)
for f in files[1:]:
    strip.elements.append(f)

img = bpy.data.images.load(os.path.join(frames_dir, files[0]))
w, h = img.size
w, h = w - (w % 2), h - (h % 2)  # H.264 wants even sizes
scene.render.resolution_x, scene.render.resolution_y = w, h
scene.render.resolution_percentage = 100
scene.render.fps = fps
scene.frame_start, scene.frame_end = 1, len(files)

s = scene.render.image_settings
if hasattr(s, "media_type"):
    s.media_type = "VIDEO"
s.file_format = "FFMPEG"
ff = scene.render.ffmpeg
ff.format = "MPEG4"
ff.codec = "H264"
ff.constant_rate_factor = "MEDIUM"
ff.audio_codec = "NONE"
scene.render.filepath = out_path
scene.render.use_file_extension = False
bpy.ops.render.render(animation=True)
print("MP4", out_path, len(files), "frames", w, "x", h, fps, "fps")
