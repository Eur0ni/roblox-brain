# Test a guaranteed or rare outcome by changing the odds in the throwaway test place

**What happened:** Snow Day Shovelers, 2026-11-25. The rule "a player who never found anything gets a toy by tile 20"
didn't show in a playtest: a lucky find came first (about a 50% chance in 20 tiles).

**Fix:** in the test copy of the place (built with `rojo build`, not synced by Rojo), set the chances to 0 from the
MCP in Edit mode: `m.Source = m.Source:gsub("chance = 1 / %d+", "chance = 0")` on the config module, then play. The
guaranteed find came at exactly tile 20, once. The next rebuild of the test place puts the real numbers back. For the
odds themselves, a Studio-only dev command that rolls 400,000 times without giving anything and counts the results
(expected: tries × chance).

**Rule:** make random paths certain in the test copy, never in `src/` or a place Rojo syncs. Check odds by counting
many rolls.
