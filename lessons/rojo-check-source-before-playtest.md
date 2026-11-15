# A playtest ran the old code: check the script's Source before testing a change

**What happened:** Airplanes (2026-11-14). Five files were edited, a playtest was started through the MCP, and a new
function "was nil": the playtest had the old code. Rojo's panel said Connected. After the playtest was stopped the new
code was in Studio, and the next playtest had it.

**Fix:** before the playtest, read a marker from the synced script in the Edit datamodel:
`game.ReplicatedStorage.Shared.Gains.Source:find("topMultiplier") ~= nil`. If it's false, wait a moment and look
again (or look at Rojo's panel) before starting.

**Rule:** "Rojo is connected" is not "this change is in Studio". One `Source:find` per changed module before a test
costs a second and saves a confusing playtest.
