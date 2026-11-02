# Imported .glb models face backwards

**What happened:** a paper plane made in Blender with its nose at +Y (glTF -Z, which should be
Roblox's front) flew tail first in the game, and its trail came off the nose. The Roblox 3D
importer flips the model around.

**Fix:** turn the model 180° around the up axis in Blender before export
(`tools/blender-brickkit`, `stage.face_roblox_front`), re-import, save again.

**Rule:** for anything with a front (planes, creatures, machines), export with the front at -Y
in Blender, and check the facing in one playtest before making more models the same way.
