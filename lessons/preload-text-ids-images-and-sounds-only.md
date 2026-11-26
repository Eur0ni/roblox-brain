# PreloadAsync: an id given as text loads only as a picture or a sound

**What happened:** Snow Day Shovelers, 2026-11-26, building the launch-day asset check (`modules/AssetCheck`). Ids
written in code ("rbxassetid://..." in Config) were loaded as text with `ContentProvider:PreloadAsync({ url })`. A mesh
id loaded that way always came back `Failure`, though the mesh was fine. And loading 306 assets in one call once
failed a picture that loaded alone a minute later.

**Fix:** ask `MarketplaceService:GetProductInfo(id, Enum.InfoType.Asset)` for its `AssetTypeId` first (1 and 13 =
picture, 3 = sound, 4 and 40 = mesh, 24 = animation). Then make a holder that isn't parented anywhere (Decal.Texture,
SpecialMesh.MeshId, Sound.SoundId, Animation.AnimationId) and preload that. Give every failure a second try before
calling it broken. The same lookup's `Creator` (`CreatorType` "User" or "Group") tells which sounds and animations a
person made, and those play only in games they're shared with.

**Rule:** preload instances, not text, unless you know it's a picture or a sound. Retry once before reporting a
failure. Related: `sounds-belong-to-the-uploader`.
