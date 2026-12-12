# Too many different meshes on a street: join each model's plain colours into one vertex-coloured mesh

**What happened:** Snow Day Shovelers, Gingerbread Row, 2026-12-12. The kit made one mesh piece per colour
(`<Id>__C_<hex>`), so eight models were 53 meshes and the street 89 (the limit is 70). A lamp was 1,464 triangles and
stood 11 times.

**Fix:** in the Blender kit, join every plain-colour piece of a model into one mesh and write the colour into a
corner colour attribute (`BYTE_COLOR`, `CORNER`), named `V_FFFFFF`; export glTF with `export_vertex_color="ACTIVE"`.
In Roblox the MeshPart stays white SmoothPlastic and shows the stored colours. Eight models became 18 meshes, the
street 52. Keep as their own pieces: Neon and glass parts, pieces the builder tints per house, and anything that
would push one mesh over 10,000 triangles.

**Mind:**
- Roblox shows vertex colours as stored, with no linear-to-sRGB step. Write the sRGB values of the hex colour into
  the attribute (as if they were linear). Linear values come out dark and over-saturated. For Blender renders, put a
  Gamma 2.2 node between the colour attribute and Base Color.
- A prop that stands 10+ times: count triangles first. Six-sided canes, eight-sided domes without bottoms and a 6 x 4
  sphere took the lamp to 284 and a bush to 268.
- The importer script must know the new piece letter (`V`), or it drops the piece.
