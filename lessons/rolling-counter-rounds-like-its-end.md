# A rolling counter must round the same way as its final text

**What happened:** Airplanes, 2026-11-24. After a landing the Power counter sometimes showed 9, then 10, then 9 again.
Power is fractional (a flying second pays 0.85 of a target hit). The counter rolls a NumberValue to the new value and
showed `Format.number(math.floor(value + 0.5))` while rolling (round to nearest), but `Format.number(target)` at the end,
and `Format.number` rounds down. Rolling up to 9.6 showed 10 for the last frames, then the end showed 9.

**Fix:** the rolling text uses exactly the same `Format.number(value)` as the end.

**Rule:** a number that animates must be formatted by the same function, with the same rounding, on every frame and at
the end. Fractional stats (Power per second, multipliers) are where a mismatch shows.
