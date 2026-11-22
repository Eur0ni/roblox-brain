# Item icons drawn as SVG in code, uploaded through the MCP

**What happened:** 9 new item icons had to match 4 Figma badges. Claude drew them as SVG from a Node script
(`@resvg/resvg-js` turns SVG into PNG, no browser or Python needed), sampled the old PNGs' colours and outline
width with `pngjs`, and checked them on a contact sheet next to the old ones and at 48 px. Then Claude asked
Jakub to import them in the Asset Manager, which went nowhere: **code can't read Asset Manager imports**
(they aren't Instances, and Open Cloud has no "list my images"). Jakub was annoyed: "u can do by yourself".
A localhost web server for `upload_image` was blocked by Claude Code's auto mode. (Airplanes, 2026-11-12)

**Fix:** ask once for the icons folder in **Assistant Settings → MCP Permissions** (see
[mcp-upload-approved-folders](mcp-upload-approved-folders.md)), then `open_cloud_invoke` `POST /assets/v1/assets`
(`assetType: "Image"`, creator = `StudioService:GetUserId()`) for each PNG and poll the operations for the ids.
Most were "Approved" within seconds, one "Reviewing" for about a minute.

**A game owned by a group (2026-11-22):** with the creator set to the user, the upload answered
`403 "User not authenticated"`. With the group it went through at once:
`"creationContext": { "creator": { "groupId": "<the group's id>" } }`. Check `game.CreatorType` first. `assetType`
must be `"Image"` for an id an ImageLabel can show (a `"Decal"` gets a different id).

**Testing traps:** `ContentProvider:PreloadAsync` from the MCP's Luau VM reports `Failure` for every image,
even good ones. Read `ImageLabel.IsLoaded` instead, or look. Cards scrolled out of view stay blank
(`IsLoaded = false`) until they are on screen for a moment: wait before calling an icon broken.

**Rule:** keep the drawing script in the repo next to the PNGs (`art/icons/item-icons.js`) so one icon can be
redrawn in seconds. Look for things a picture can be misread as (a crack down a heart = a broken heart; a long
arc = a blade). Upload it yourself; never ask the person to import and copy ids.
