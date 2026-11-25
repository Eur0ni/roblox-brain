# A shared progress meter counts the work done, not what's left on the map

**What happened:** Snow Day Shovelers, 2026-11-25. The street meter was `1 - snow left / snow at the start`. Snowfall
refills cleared tiles slowly, so the meter could never reach 100%, and it went backwards while kids watched. With 6
players and big tools a street also empties in seconds, leaving nothing to dig.

**Fix:** the meter counts the snow dug since the street last filled (`dug / full amount`), so refills never take it
back and it always reaches 1. At 1 the street is finished: it's celebrated, helpers get a bonus, and digging still
pays but no longer counts. A fixed time later (60 s) the whole street fills with fresh snow and the meter starts again
at 0, as a new round. Light snowfall keeps going the whole time, so nobody arrives to an empty street.

**Rule:** a shared goal on a map that refills measures work done since the round began, never what's left. Plan the
round's end (finish, then a timed full reset) at the same time as the meter.
