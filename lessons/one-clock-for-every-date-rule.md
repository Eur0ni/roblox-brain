# One clock for every date rule, so a dev command can fake the date

**What happened:** Snow Day Shovelers, 2026-11-25. Street openings (17:00 UTC on their days), advent doors, the daily
reset at 00:00 UTC and a weekly Blizzard Hour all had to be tested a week before the first of those dates.

**How:** one server module, `Clock`: `now()` = `os.time()` + an offset, and `day()` = `now() // 86400`. Every date rule
reads it, including boost end times, so they all agree. Studio-only dev commands set the offset: `setDate year month day
[hour] [minute]` (UTC, `DateTime.fromUniversalTime`), `clearDate`, `date`. The offset is mirrored to the workspace
attribute `ClockOffset`, so the UI's "now" is `workspace:GetServerTimeNow() + ClockOffset`. Each rule checks the clock
in a loop at least once a second, so a new date shows within a second or two. Weekdays need no `os.date`: 1 Jan 1970 was
a Thursday, so `(day + 4) % 7` is 0 for Sunday.

**Test it:** step the date across each edge: one minute before and at 17:00 on opening day, 23:59 and 00:00 for the
daily reset, 17:59 / 18:00 / 19:00 for the weekly hour, and the calendar's first and last day.

**Rule:** no date rule calls `os.time()` itself. Build the clock and the date commands with the first timed feature.
Module code: Snow Day Shovelers `src/server/Util/Clock.luau`.
