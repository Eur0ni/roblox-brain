# Reading a .rbxm without Studio: list its content ids and properties

**What happened:** Odyssey 9, 2026-12-06. For the memory check and for "did my save keep this property?", the binary
`.rbxm` packs had to be read offline: which mesh and texture ids each pack uses (404 meshes, 507 textures across the
Earth packs; duplicates between areas), and whether a saved Model still had `PrimaryPart`.

**How:** binary rbxm = a 32-byte header, then chunks (INST, PROP, PRNT, END): 4-byte name, compressed size, size,
4 reserved bytes, then the data, LZ4 (Roblox's default) or ZSTD (starts with 28 B5 2F FD; Node's zlib has
`zstdDecompressSync`). A PROP chunk starts with the class id and the property name, so listing property names per file
is a few lines. Odyssey 9 keeps such a tool in `LocalTools/rbxm_ids.js`.
**Mind:** that tool's FIRST argument is the output file: `node rbxm_ids.js pack.rbxm` overwrote a freshly saved pack with
`{}` (saved again from the copy still in Studio). Give every tool that writes a file a required `--out` flag instead.
