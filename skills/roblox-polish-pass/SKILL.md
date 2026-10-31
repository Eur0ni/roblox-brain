---
name: roblox-polish-pass
description: Roblox projects only. Use when reviewing and fixing a Roblox map, room or area - things facing the wrong way, floating or stuck objects, collisions, duplicates, lighting, and whether everything is walkable. Not for non-Roblox projects.
---

# Polish pass on a map

Fix things in the **builder scripts in `tools/`** (or in the props library for a prop that is
wrong everywhere), never only in the place: the place file isn't in Git. Rebuild with
`require(game.ServerStorage.Tools.BuildWorld:Clone())` and check again. Studio must be in front.

## 1. Pick the area and list what's in it
Go room by room (or area by area). For each, list the models in it (code, not screenshots).

## 2. Check with code first (cheap)
**Floating:** a ray down from the bottom of each model. Models meant to float (ghosts, bats,
anything with a `Float`, `Flit`, `Bob` attribute, or hanging from a chain) are fine.
```lua
local area = workspace.Map.Library -- the area to check
local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Exclude
for _, m in area:GetChildren() do
	if m:IsA("Model") and not (m:GetAttribute("Float") or m:GetAttribute("Flit")) then
		local cf, size = m:GetBoundingBox()
		params.FilterDescendantsInstances = { m }
		local from = cf.Position - Vector3.new(0, size.Y / 2 - 0.2, 0)
		if not workspace:Raycast(from, Vector3.new(0, -1.5, 0), params) then
			print("FLOATING?", m:GetFullName(), from)
		end
	end
end
```
**Stuck inside each other:** `workspace:GetPartsInPart(part)` on each model's main part, report
overlaps between different models (walls hiding half a statue, props in props).
**Duplicates:** two models with the same name and almost the same position (stacked copies), the
same prop twice in one view, two lights of the same kind on one part, more than one Atmosphere,
Bloom, Sky or ColorCorrection in Lighting, duplicate names in the props library.
**Collisions:** decorations should have `CanCollide = false` (and `CanQuery`/`CanTouch` off);
walls, floors and stairs collide; big props use one invisible "Collider" box. Look for invisible
colliding parts in walkways.
**Prompts:** every ProximityPrompt's part is outside its prop and reachable.

## 3. Check facing
Creatures, statues, machines and chairs face the walkway or into the room. Work it out from each
model's `LookVector` (props face -Z) versus the direction to the room's middle or the path.
List suspects, then confirm with the screenshot.

## 4. Walkability
Walk every route as a player: doors at least 5 studs wide and 8 tall, steps about 1 stud high,
nothing to snag on, no gaps to fall through, every pad and prompt reachable, NPC routes
(e.g. `Config/Visitors`) clear. Move the character from the **client** side of a playtest (the
server's `MoveTo` fights client physics) or teleport it with `PivotTo` step by step.

## 5. Lighting
Check day and night. Glow should be spooky/cozy, not blinding: cap Neon brightness and light
`Brightness`/`Range`; no stacked lights; one of each Lighting effect; no dark corners where the
player can't see the path; sky objects on the Sky (not far parts).

## 6. One screenshot
At most **one screenshot per room**, from a player's eye height, after the code checks. Compare
with the game's quality rules (no crowns, facing, nothing floating, moderation-safe art, the
same model never twice in view).

## 7. Fix and report
Fix each problem in `tools/` (or the prop library), rebuild, re-run the checks. Then report to
the user as a short list: what was wrong → what you changed, plus anything you weren't sure
about. Say whether the other person must re-run `BuildWorld`. Write anything left over into
`docs/DESIGN.md` ("Unfinished"). Suggest new lessons for `roblox-brain` (ask before writing).
