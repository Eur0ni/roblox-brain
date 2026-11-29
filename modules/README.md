# Modules

Reusable Luau modules, cleaned up from HauntedHouseBLOX so they work in any game. Copy them into
a new game instead of rewriting them. Each folder has a README with where the files go and how
to use them.

| Module | What it does | Goes to |
|---|---|---|
| [PlayerData](PlayerData/) | Saving with ProfileStore: session locking, autosave, safe purchase records | `src/server/Data/` |
| [Purchases](Purchases/) | Game passes, developer products, the one safe ProcessReceipt | `src/shared/Config/` + `src/server/Monetization/` |
| [PlotClaim](PlotClaim/) | Claiming plots, auto-claim after 30 s, release on leave, teleport home | `src/server/Plots/` |
| [DevTools](DevTools/) | Studio-only test commands for the MCP | `src/server/Util/` |
| [Remotes](Remotes/) | All RemoteEvents created in one place | `src/shared/` |
| [RateLimit](RateLimit/) | Per-player token bucket for remotes | `src/server/Util/` |
| [PropKit](PropKit/) | Prepare and place props (faces -Z, bottom pivot, Height) | `tools/` or `src/shared/` |
| [AssetLoader](AssetLoader/) | A custom model from `ReplicatedStorage.Assets` if there is one, else the code-built placeholder | `src/shared/` |
| [ModelFx](ModelFx/) | Sparkles, glowing orbit rings and bobbing parts: the server tags, each client draws them near the camera | `src/shared/` + `src/client/` |
| [RarityItems](RarityItems/) | Earned boxes rolled by rarity chances, a backpack (counts) and item slots with stat bonuses that add up | `src/shared/` + `src/server/` |
| [SlotKit](SlotKit/) | Things you own in stacks and pick a few of (items, pets): the rules, the slots menu, the opening popup, the cartoon UI kit | `src/shared/` + `src/client/Ui/` |
| [SoundLevels](SoundLevels/) | Every sound id and volume in one place: Master/Music/Effects/Ambient groups, music fade-in, quiet positional loops | `src/shared/` |
| [Analytics](Analytics/) | Roblox's Creator Dashboard: the new-player funnel, recurring funnels, the currency economy, custom events; batched, rate-limited, nothing sent from Studio | `src/server/` |
| [Badges](Badges/) | Roblox badges: each tried once per visit, nothing sent from Studio, ids 0 until made; decide them from the save (catch-up on load); at most 5 a day are free | `src/server/` + `src/shared/Config/` |
| [Leaderboards](Leaderboards/) | "The most X ever" boards, the same in every server (OrderedDataStores, a logarithm for huge numbers), this server's players mixed in live; Airplanes' own files, not made general yet | `src/server/`, `src/client/` |
| [DeviceLayout](DeviceLayout/) | Phone / tablet / PC / console (TV safe area, controller support): a phone HUD layout (top row in the top bar's band, side grids, bottom corners free, windows that fit), measured gaps, and a DEV phone preview on the PC | `src/client/Ui/` |
| [LimbRig](LimbRig/) | Moves the limbs of an anchored model made of separate pieces, on each screen: joints from attachments, your poses, smoothed | `src/client/` |
| [TestRunner](TestRunner/) | Automated tests of the game rules: a `.spec` per system, `t.fresh()` gives the test player a new save, dev command `runTests`; no package needed | `src/server/Tests/` |
| [AssetCheck](AssetCheck/) | Dev command `assetCheck`: badges, passes and products (id set, on sale, price), then every image, mesh, sound and animation in use, loaded on the player's side, with who made the ones that fail or need sharing; for launch day | `src/server/Tests/` |
| [Cutscene](Cutscene/) | Plays a camera (field of view, hard cuts), props and bones exported from Blender by `tools/blender-anim`, with events, skip and loop; no Animation asset to upload | `src/client/` + `src/shared/Cutscenes/` |

Dependencies: Purchases and DevTools need PlayerData. PlayerData needs ProfileStore (Wally).
RarityItems needs PlayerData, Remotes, RateLimit and DevTools. SlotKit's menu needs Remotes.

The server start script (`src/server/init.server.luau`) then looks like:
```lua
local ReplicatedStorage = game:GetService("ReplicatedStorage")
require(ReplicatedStorage.Shared.Remotes).init()
-- game systems .init() here
require(script.Monetization.PassService).init()
require(script.Monetization.ReceiptProcessor).init()
require(script.Util.DevTools).init() -- Studio only
require(script.Data.PlayerData).init() -- last
```

**Status:** PlayerData and the purchase pattern ran in HauntedHouseBLOX's playtests. These
versions were made general (callbacks instead of game code) and the first game that uses them
should playtest them once and fix anything here.

Adding a module: make it general (no game names, settings at the top), add a README with
"Install" and "Use", list it here.
