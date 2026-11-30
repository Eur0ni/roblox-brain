# Send each player only the models they can see yet, in a ScreenGui that survives respawns

**What happened:** Snow Day Shovelers, 2026-11-30. All 96 toy models (429 meshes, 12 streets' collectibles) sat in
`ReplicatedStorage.Assets.Finds`, so every phone downloaded them at join, though a new player can only find and see the
8 toys of the streets open to them. The plan said "change `default.project.json` to keep them out of
ReplicatedStorage", but that wasn't needed: the server moves the folder to ServerStorage when it starts (like
`builder-assets-out-of-replicatedstorage`) and clones each player's open streets' toys into their own PlayerGui,
which only that player receives; more arrive when a street opens. At launch: 24 toys instead of 96.

**The trap:** the first try used a plain Folder `PlayerGui.AssetsOnDemand`. After the character died and respawned the
folder was gone (a respawn clears PlayerGui's other children, not only the ScreenGuis with `ResetOnSpawn`), and the
Finds Book's cards went empty. A test that called `player:LoadCharacter()` caught it.

**Fix:** make the holder a ScreenGui with `ResetOnSpawn = false` and `Enabled = false` (it draws nothing), Folder per
category inside, properties set before Parent. The client looks in ReplicatedStorage first, then in that ScreenGui, and
a card whose model isn't there yet fills itself when it arrives (poll for ~20 s while the card exists).

**Check it:** a spec that the open streets' models are sent, a closed street's aren't, they survive `LoadCharacter()`,
and opening a street sends its models; on the client, `ReplicatedStorage.Assets.Finds` is gone and a card fills.
`assetCheck` then counts only what this player holds (1052 assets became 687): say so in the report.

**Rule:** per-player content (collectibles, unlocked areas' models) goes from ServerStorage into a `ResetOnSpawn = false`
ScreenGui in that player's PlayerGui, when they unlock it. Related: `builder-assets-out-of-replicatedstorage`,
`phone-first-load`.
