--!nocheck
-- Run in Studio (the MCP's run_code, Edit mode) after code_manifest.js wrote code_manifest.json into a folder served
-- on localhost (e.g. tools/studio-desk/serve_luau.js <folder> 8776). Prints: checked N, differ, missing, extra.
-- Edit the URL and ROOTS for the game. Lesson: lessons/check-a-saved-place-against-the-commit.md
local URL = "http://127.0.0.1:8776/code_manifest.json" -- if Studio refuses 127.0.0.1, use http://localhost:8776 (2026-12-17)
local ROOTS = {
	["ServerScriptService/Server"] = game:GetService("ServerScriptService"):FindFirstChild("Server"),
	["StarterPlayer/StarterPlayerScripts/Client"] = game:GetService("StarterPlayer").StarterPlayerScripts:FindFirstChild("Client"),
	["ReplicatedStorage/Shared"] = game:GetService("ReplicatedStorage"):FindFirstChild("Shared"),
	["ServerStorage/Tools"] = game:GetService("ServerStorage"):FindFirstChild("Tools"),
}
local HS = game:GetService("HttpService")
local want = HS:JSONDecode(HS:GetAsync(URL))

local function digest(src: string): (number, number)
	local s = string.gsub(src, "\r", "")
	local sum = 0
	for i = 1, #s do
		sum = (sum + string.byte(s, i)) % 2147483647
	end
	return #s, sum
end

-- the path of every script under the roots, built from Name parts (a name may contain dots: "Rules.spec")
local have = {}
for rootPath, root in ROOTS do
	if root then
		local function visit(inst: Instance, p: string)
			if inst:IsA("LuaSourceContainer") then
				have[p] = inst
			end
			for _, c in inst:GetChildren() do
				visit(c, p .. "/" .. c.Name)
			end
		end
		visit(root, rootPath)
	end
end

local differ, missing, extra, n = {}, {}, {}, 0
for p, v in want do
	n += 1
	local inst = have[p]
	if not inst then
		table.insert(missing, p)
	else
		local len, sum = digest(inst.Source)
		if len ~= v[1] or sum ~= v[2] then
			table.insert(differ, string.format("%s (%d vs %d bytes)", p, len, v[1]))
		end
	end
end
for p in have do
	if not want[p] then
		table.insert(extra, p)
	end
end
print(string.format("checked %d: %d differ, %d missing, %d extra", n, #differ, #missing, #extra))
if #differ > 0 then print("differ: " .. table.concat(differ, "; ")) end
if #missing > 0 then print("missing: " .. table.concat(missing, "; ")) end
if #extra > 0 then print("extra: " .. table.concat(extra, "; ")) end
