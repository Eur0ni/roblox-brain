# A game script can't read MaterialVariant maps, so assetCheck skipped them

**What happened:** Snow Day Shovelers, 2026-11-28. On the group game, `assetCheck` said "1025 assets: 1025 load,
0 don't". It counted only 8 pictures, though the code uses 26. The 16 snow texture maps on the MaterialVariants in
MaterialService were never checked: reading `ColorMap`, `NormalMap`, `RoughnessMap`, `MetalnessMap` (and the
`...Content` versions) from a LocalScript or Script fails with "lacking capability Plugin". The `pcall` hid it.
SurfaceAppearance maps are the same.

**Fix:** `modules/AssetCheck` now counts the properties it isn't allowed to read and prints a `NOT CHECKED` line
naming them. To check those pictures, use the Studio MCP (plugin level): `execute_luau` on the Client side can read
the maps. Get each id's creator with `MarketplaceService:GetProductInfo`, then load it with
`ContentProvider:PreloadAsync`. To find every id in the code, run `grep -rhoE "rbxassetid://[0-9]+" src tools`.

**Also learned that day:**
- A Studio playtest of the group game checks the *game's* permission, not yours (Roblox's "Asset privacy" doc), so
  "loads in the group game's Studio" means it works live too.
- Pictures and meshes a person uploaded are Open Use unless that person turned on Asset Privacy before uploading.
  Sounds from Roblox's licensed library (APM, Pro Sound Effects, DistroKid) work in every game.
- Asking for a purchase from MCP code (`PromptProductPurchase`) shows no window, and MCP clicks on a closed menu
  didn't open it. Test the receipt path with the game's `buyProduct` dev command. Leave Studio's Buy window to a
  person.

**Rule:** a check that finds nothing must say what it couldn't look at. Never treat a failed `pcall` as "nothing
there".
