# A pack that game code clones must carry its own materials

**What happened:** Odyssey 9, 2026-12-06. The fight-damage pack (`FightMarksArt`: scorch, floor crack) was imported
the usual fast way: plain MeshParts named `<Prop>_<Look>`, coloured only when the builder `RoomArt.place` skins them
by the look name. The fight code cloned the models straight from `ReplicatedStorage.Assets`, so the "Black" cracks
showed as pale white sticks ("like scattered straw") under the deck lights. In Edit, placed through RoomArt, they had
looked right.

**Fix:** re-save the pack already skinned. For each model, `RoomArt.place(pack, name, folder, model.WorldPivot)`,
keep the name and pivot, then serialize that folder as the new `.rbxm`. RoomArt skins idempotently, so the
builders still work. Scale changes (a mark that's too small) go in at the same step (`Model:ScaleTo` keeps the
pivot).

**Rule:** if anything but a builder places a pack (fight effects, spawned props, held items), bake the looks into
the pack. Ask the code owner how they place it before shipping.
