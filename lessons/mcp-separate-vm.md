# The Studio MCP runs code in its own Luau VM

**What happened:** requiring the game's server modules from the MCP's code tool gave fresh
copies with no player data, so tests saw empty state.

**Fix:** a Studio-only BindableFunction `ServerStorage.DevTools` that the game creates. The MCP
calls `:Invoke("addCoins", player, 5000)` and reaches the real modules (`modules/DevTools`).

**Input only the device has (2026-11-24, Grass):** the scissors cut only on a click, and the MCP's Client-side script
can't call the game's client modules either. The game makes a Studio-only `BindableEvent` on the LocalPlayer
(`DevSnip`, `if RunService:IsStudio()`) wired to the same function a click calls; the test script fires it (4 times a
second with short pauses, like a person).

**Rule:** every game gets DevTools from day one. Add a command for each new system so it can be
tested without grinding. If the MCP is blocked from DevTools, see
[mcp-capability-blocks-tools](mcp-capability-blocks-tools.md).
