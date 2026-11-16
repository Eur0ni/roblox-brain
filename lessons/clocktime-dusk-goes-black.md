# A "dusk" past 18:00 is a black night

**What happened (Airplanes, 2026-11-16):** World 4's Viking Fjord got a dusk mood with `Lighting.ClockTime = 18.1`. In
the playtest the sky was pitch black, like midnight: just after 18:00 Roblox's sky turns dark very fast.

**Fix:** `ClockTime = 17.8` (World 1's dusk uses 17.6) and a little more `Ambient`/`OutdoorAmbient`. An orange sunset sits
at about 17.6-17.8; a real night is 21+.

**Rule:** for dusk or sunset keep `ClockTime` at or under about 17.8, and look at it in a playtest before calling it
done. Glowing things (an aurora, lanterns) still read well at 17.8.
