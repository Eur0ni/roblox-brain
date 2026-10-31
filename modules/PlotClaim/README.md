# PlotClaim: claiming plots

For tycoons and base builders. Players step on a plot's claim pad to own it, get the nearest free
plot after 30 s if they didn't pick one, and lose it when they leave. A cleaned-up version of
HauntedHouseBLOX's PlotService (claiming only; building items is game-specific).

## The map needs
`Workspace.Plots` with one Model per plot (`Plot01`, `Plot02`... sorted by name = plot id), each
with a `ClaimPad` BasePart (a glowing "Claim this lot!" pad by the gate) and an optional `Spawn`
part. Build them with a builder script in `tools/`. Make plots face the hub/spawn.

## Install
Copy `PlotClaim.luau` to `src/server/Plots/`. Call `require(script.Plots.PlotClaim).init()` in
`init.server.luau`.

## Use
```lua
PlotClaim.onClaimed(function(player, plot)
	-- rebuild the player's saved base on this plot (wait for PlayerData if it isn't loaded yet)
end)
PlotClaim.onReleased(function(player, plot)
	-- destroy what was built, so the plot is empty for the next player
end)
local plot = PlotClaim.getPlot(player) -- nil if they have none
PlotClaim.teleportHome(player)         -- streams the area in first
```
The client reads the `PlotId` attribute on the Player (0 = no plot) and `OwnerId` on each plot.

## Lessons built in
- Only the owner may use their plot's pads: check `PlotClaim.getOwner(plot) == player`.
- Touch triggers have a cooldown; new buy pads also need an arm delay (`lessons/pad-buys-itself.md`).
- Teleports stream first (`lessons/streaming-teleport.md`).
