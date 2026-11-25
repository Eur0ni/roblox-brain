# Badges: award from the saved data, and plan the 5-a-day limit and the pictures first

**What happened:** Snow Day Shovelers, 2026-11-25. Ten badges were wanted (first swing, each tool, each street finished,
a full collection set, Blizzard Hour, advent calendar), a week before launch. Roblox makes 5 badges a day for free per
game (more cost Robux: never), and each one needs its picture when it's made.

**How (Snow Day Shovelers `Config/Badges` + `server/Badges/BadgeAwards.luau`):**
- Config: `{ key, badgeId = 0, name, text }`. Keys follow a pattern the code builds: `tool_<toolId>`, `street_<n>`,
  `set_<n>`, so a new street or tool only needs a config line.
- `check(player)` reads the saved data (tool level, streets finished, finds, advent doors) and awards everything it
  proves. It runs on join and when the attributes that mirror that data change (`ToolLevel`, `Find_<id>`, `Door_<d>`,
  `FirstSwing`). Progress made before a badge existed earns it on the next visit, with no migration.
- Things the save doesn't keep (a dig during an event) award directly where they happen.
- `award` remembers what it gave this session (no repeat calls), calls `BadgeService:AwardBadge` in `task.spawn` with
  `pcall`, and forgets the key on an error so the next check tries again. `badgeId = 0` prints "earned" in Studio,
  so every badge can be tested before it exists (Studio can't really award one anyway).
- A dev command for each hard one: `giveFind id` for the set, `setDate` for Blizzard Hour and the advent calendar.

**Plan:** order the badges by when players can first earn them, make the 5 earnable on launch day first, the rest the
next day, and ask for the pictures before day 1, not on the last day.

**Rule:** badges come from saved progress, not only from the moment it happens. List them with a "make on day N"
column, at most 5 a day, starting at least 2 days before launch.
