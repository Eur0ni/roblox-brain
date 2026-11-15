# A leaderboard's store can't hold a simulator's numbers

**What happened:** Airplanes (2026-11-15) got leaderboards for the most Power, Wins and Rebirths. Roblox's
OrderedDataStore only keeps whole numbers up to about 9e18, and a simulator's Power passes that. Power also goes back to
0 on a rebirth and Wins are spent, so a board of "what you have now" throws people off it for playing on.

**Fix:**
- Store the logarithm: `math.floor(math.log10(value + 1) * 1e9 + 0.5)`, read back with `10 ^ (stored / 1e9) - 1`
  (round it when it's under 1e12). The order stays right and the number is good to 9 digits.
- Write with `UpdateAsync` and `math.max(old, new)`: a board is "the most you've ever had".
- Write only what grew, every 2 minutes and on leaving; read the top 10 every 2 minutes; mix this server's players in
  live so nobody waits to see themselves (and the board works in Studio, where the stores are usually off).
- In Studio without API access every call fails with "502: ... Studio access to APIs is not allowed": match "studio
  access" in the message, warn once and stop asking.
- Keep the owners off the boards in live games if they have a dev menu there.

**Rule:** a leaderboard of a number that can pass 9e18 stores its logarithm, and shows the best ever, not the current.
Ready code: `modules/Leaderboards`.
