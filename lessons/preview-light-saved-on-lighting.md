# A preview light's "put it back" values must live on Lighting, not on the folder you rebuild

**What happened:** Tidewright, 2026-11-28. The Phase 3 prototype had its own dusk light: `view(1)` saved the game's
Lighting and Atmosphere values as attributes on the prototype folder, `view(0)` put them back. Between two views the
folder was rebuilt (`build()` destroys and remakes it), so the saved values went with it; the next `view` saved the
*prototype's* values as "the game's", and `view(0)` then "restored" the dusk. The game's lighting was wrong until it
was set again by hand from the map builder's numbers (`tools/BuildWorld.luau`). Two values the builder doesn't set
(`EnvironmentDiffuseScale`/`SpecularScale`) could only be guessed (the template's 1 and 1).

**Fix:** keep the saved values as attributes on `Lighting` itself (names with your own prefix; never touch Roblox's
`RBX_` attributes: clearing all attributes failed on `RBX_OriginalTechnologyOnFileLoad`). Tag the effects you add
(Sky, ColorCorrection, Bloom) with an attribute and remove only those. Test the round trip in code: snapshot the
values, view, rebuild, view again, restore, compare: `same=true`.

**Rule:** anything that changes the game's global settings for a preview stores the originals somewhere that outlives
the preview, restores them before the place is saved, and is tested with a rebuild in the middle. Related:
`save-the-place`, `clocktime-dusk-goes-black`.
