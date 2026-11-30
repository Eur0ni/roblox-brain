# PreloadAsync through the MCP says Failure even for good images

**What happened:** Odyssey 9, 2026-11-30. Checking 18 freshly uploaded images, `ContentProvider:PreloadAsync` through
execute_luau reported `AssetFetchStatus.Failure` for every one, in Edit and on the playtest client. It also failed for
an image the game's UI shows fine and for an old Roblox image, so the check itself was broken, not the uploads.

**What works:** `MarketplaceService:GetProductInfo(id)` (AssetTypeId 1 = Image, the creator) to see that an upload
exists; `ContentProvider:GetAssetFetchStatus(content)` on the playtest client (it said Success for all 18); and
`ImageLabel.IsLoaded` while the image is on screen, plus a screenshot.

**Rule:** never conclude an image is broken from PreloadAsync run through the MCP. Use the three checks above.
