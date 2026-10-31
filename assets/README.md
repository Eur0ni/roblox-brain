# Assets

- [models.md](models.md): the model library, with ids, what each is and its style.
- [sounds.md](sounds.md): sound and image ids we've used.
- [blocked.md](blocked.md): models and creators never to use (malware).
- [props/HauntedHouseBLOX-Props.rbxm](props/HauntedHouseBLOX-Props.rbxm): a copy of
  HauntedHouseBLOX's vetted props library (Halloween, `spooky-real`), already stripped and
  prepared (faces -Z, bottom-center pivot, `Height` attribute). It's a snapshot: the game's own
  `assets/Props.rbxm` is the newest version.

## How a game keeps its props (the HauntedHouseBLOX setup)
- Props live in `ServerStorage.Props`. Rojo syncs it from `assets/Props.rbxm` (a model file,
  because unions and meshes can't be rebuilt by script): `"Props": { "$path": "assets/Props.rbxm" }`
  under `ServerStorage` in `default.project.json`.
- To add or change a prop: vet it, put it in `ServerStorage.Props` in Studio, right-click Props →
  Save to File, overwrite `assets/Props.rbxm`. Check the file size before committing.
- Only one person changes the props file at a time (Git can't merge it).
- Builder scripts place props with `modules/PropKit`.

## Our own models
Own .glb models (from Blender, three.js, AI tools): slim them with [tools/slim-glb](../tools/slim-glb/)
before importing, then paint each `C_<hex>` piece (`lessons/glb-import-loses-colours.md`).
