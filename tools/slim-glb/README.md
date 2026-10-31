# slim-glb: make an own .glb model fit for Roblox

Roblox's 3D importer struggles with big exports (hundreds of parts, 300k triangles) and drops
plain material colours. This Node.js script merges duplicate materials, joins every piece that
shares a material into one mesh, simplifies the shapes, and names each piece after its colour so
it can be painted in Studio.

## Setup (once, needs Node.js)
```powershell
cd roblox-brain\tools\slim-glb
npm install
```

## Use
```powershell
node slim.mjs <in.glb> <out.glb> [ratio, default 0.12] [error, default 0.0015]
```
Lower `ratio` = fewer triangles. A three.js fortune teller (940 parts, ~300k triangles) became 43
pieces and ~45k triangles with ratio 0.1, error 0.005.

## After importing in Studio
- `C_<hex>` pieces: `part.Color = Color3.fromHex(hex)`.
- `Glass_<hex>_<alpha>` pieces: that colour, `Transparency` from the alpha.
- `_glow` pieces: Material Neon.
- `T<n>` pieces keep their texture.
- Add one invisible, anchored "Collider" box; make the visual parts non-colliding.
- Then `PropKit.prepare` and put it in the props library.
