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

**Many images at once** (Airplanes, 2026-11-12, 24 stage icons): serve the whole folder and send every
URL in one `upload_image` call. It returns a map of URL → id. There's no Python on Jakub's PC, so use Node:
`node -e "const h=require('http'),fs=require('fs'),p=require('path');const d=process.argv[1];h.createServer((q,r)=>fs.readFile(p.join(d,p.basename(q.url)),(e,b)=>{if(e){r.writeHead(404);return r.end()}r.writeHead(200,{'Content-Type':'image/png'});r.end(b)})).listen(8765,'127.0.0.1')" "<folder>"`
Local file paths don't work ("Only http/https URLs are supported").
