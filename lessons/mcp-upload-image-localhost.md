# The MCP's image upload won't take Figma links: serve the PNG on localhost

**What happened:** a new icon drawn in Figma had to become a Roblox image (Airplanes, 2026-11-09).
`upload_image` with the Figma screenshot URL (`figma.com/api/mcp/asset/...`) failed with "Image Url
is not trusted". The first try from localhost failed too ("Unable to read file"), because the
little server wasn't running yet.

**Fix:**
1. Download the PNG: Figma `get_screenshot` on the icon frame with `contentsOnly: true` and
   `maxDimension: 512` keeps the background see-through (check one corner pixel has alpha 0),
   then `curl` its URL into the repo (`art/icons/<Name>.png`).
2. Serve that one file for a moment, in the background:
   `node -e "require('http').createServer((q,r)=>{r.writeHead(200,{'Content-Type':'image/png'});require('fs').createReadStream('art/icons/X.png').pipe(r)}).listen(8765)"`
3. `upload_image` with `http://localhost:8765/X.png`. If it says "Unable to read file", try once
   more. It returns `rbxassetid://...`. Stop the server afterwards.

**Rule:** images (like sounds, see [mcp-upload-approved-folders](mcp-upload-approved-folders.md))
belong to the account logged in to Studio. Images work in other people's games, but write down whose
account it is next to the id.
