# Every warn() of a live game lands in the Error Report: no player names, no ids

**What happened:** SnowDayShovelers, 2026-11-26, preparing launch. Roblox's **Error Report** (Creator Hub → the game →
Monitoring) collects every script error *and warning* from servers and clients by itself, with stack traces, no code
needed. Our warnings carried player data and unique ids: `Swing failed for <name>`, `"<badge>" for <name>`, Analytics'
`... (<name>): <err>`, `Granting purchase <PurchaseId> failed`. The report keeps only 500 different texts (reset every
6 hours) and counts equal texts as one row, so a unique id splits one problem into hundreds of rows, and names don't
belong in a report anyway. A `pcall` that only retried (the pass check) failed without a word.

**Fix:** warnings say what failed, never who: `[ShovelService] Swing failed: <err>`. Roblox's own error text from a
`pcall` around a web call can hold a UserId: `tostring(err):gsub("%d%d%d%d%d+", "#")`. A retry that finally gives up
warns once. Test it: catch `LogService.MessageOut` while a stand-in player (`Name = "SecretKid"`, a made-up UserId)
goes through the failure, and check the warning has neither (SnowDayShovelers `Tests/ErrorReports.spec.luau`).

**Mind:** Roblox writes client script paths with the player's name (`Players.<name>.PlayerScripts.Client...`). The
report's Rules (Group, regex `^Players\.\w+\.PlayerScripts\.Client\.SnowRenderer` → "SnowRenderer (client)", one per
system, then `^Players\.` → "Client (other)") show systems instead of names; the lasting fix is client code that
doesn't live under Players (e.g. Scripts with `RunContext = Client` in ReplicatedStorage), a bigger change.

**Rule:** before launch, grep every `warn(` and `error(` for `.Name`, `DisplayName`, `UserId` and ids; read the Error
Report in the first hour after going public.
