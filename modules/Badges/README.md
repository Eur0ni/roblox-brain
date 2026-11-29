# Badges

The one place a game awards Roblox badges. Each badge is tried once per visit, nothing is sent from Studio (Roblox
doesn't award badges in Studio tests: the award is printed instead), a badge without an id yet is only recorded, and
`award` never yields or errors. First used in Odyssey 9 (2026-11-28).

**Goes to:** `src/server/Badges.luau`, plus a config `src/shared/Config/Badges.luau`:
```lua
return {
	welcome = { id = 0, name = "Welcome Aboard", description = "You joined the crew." },
	chapter1 = { id = 0, name = "The 2011 Mission", description = "Finished Chapter 1." },
}
```
**Set up:** `Badges.setup(require(ReplicatedStorage.Shared.Config.Badges))` at server start, in a small game file of
rules (Odyssey 9: `src/server/BadgeRules.luau`) that says when each badge is earned.

**Use:**
```lua
Badges.award(player, "welcome")    -- e.g. in PlayerData.onLoaded
Badges.awarded(player)             -- keys awarded (or that would be) this visit: tests and a DEV command
Badges.setSender(function(player, id) ... end) -- tests: catch the sends, also in Studio; setSender(nil) after
```

**Rules that paid off:**
- Decide each badge from the **save**, not from the moment: check "the furthest part ever reached" and "every file
  found" when the data loads and whenever they change. Players who got there before the badge existed get it on their
  next visit, and a resumed save can't miss one.
- **Badges cost Robux after the 5th a day**: 5 per game per 24 h (GMT) are free, each extra one is 100 Robux. Design
  at most 5 for launch day and keep the list in the config with ids 0 until they're made (`lessons/zero-spend-on-dashboards.md`).
- Badges from day 1: the dashboard's badge counts are a free funnel ("Welcome" vs "finished Chapter 1"), and the
  rivals' badge stats are how we read their funnels too.
