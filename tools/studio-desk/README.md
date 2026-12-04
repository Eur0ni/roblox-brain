# studio-desk: imports, model files and animation uploads without the person's clicks

The how and the stop rules: `lessons/autonomous-asset-import.md`. Ordinary input in the signed-in Studio only: never a
password, PIN, security prompt or price.

| File | What it does |
|---|---|
| `desk.ps1` | `. .\desk.ps1`, then `Shot`, `Click x y [-Right] [-Double]`, `Keys`, `Front <title>`, `Uia <title>`, `UiaFind <title> <name>` (DPI-aware, real screen pixels) |
| `explorer_row.ps1` | `SelectedRowY -X 1845 -Top 110 -Bottom 380`: the y of the selected (blue) Explorer row, for a right-click after `Selection:Set` |
| `receive_rbxm.js` | `node receive_rbxm.js <outDir> [port=8772]`: Studio POSTs a hex `.rbxm` to `/save?name=<File.rbxm>`, it is written to `outDir` |
| `serve_luau.js` | `node serve_luau.js <dir> [port=8774]`: serves `.luau` files (one subfolder level) for `loadstring(HttpService:GetAsync(...))()` in Edit |

The Studio side of a save (MCP `execute_luau`, Edit):

```lua
local Http = game:GetService("HttpService")
local buf = game:GetService("SerializationService"):SerializeInstancesAsync({ model })
local s = buffer.tostring(buf)
local hex = table.create(#s)
for i = 1, #s do
	hex[i] = string.format("%02x", string.byte(s, i))
end
Http:PostAsync("http://127.0.0.1:8775/save?name=" .. model.Name .. ".rbxm", table.concat(hex))
```

Opening the importer: MCP `open_plugin` (plugin_id `MeshImporter`, item_id `Toggle`, data_model `Standalone`,
plugin_type `Feature`), then fill the file box (AutomationId `1148`) with UI Automation and press Enter.
