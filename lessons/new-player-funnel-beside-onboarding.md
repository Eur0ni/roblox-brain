# New early funnel steps go in a second funnel, not inside Onboarding

**What happened:** Airplanes, 2026-11-23. The brief asked for two new onboarding steps: "Loaded" between Joined and First
throw, and "Returned" (the first join on a later day). Squeezing a step into Roblox's onboarding funnel renumbers every
step after it and mixes the chart's history; adding an early step (or "Returned") at its end marks every step before it
as done for whoever reaches it (Roblox counts a skipped step as done, `onboarding-funnel-counts-later-steps`).

**Fix:** a recurring funnel, "New player", with ONE session per player ever (`LogFunnelStepEvent(player, "New player",
"np-" .. UserId, step, name)`): Joined > Loaded > First throw > First level up > Returned, in the order a player meets
them. Only players whose first visit came after it existed go in (a saved flag set on their first visit), so older
players can't fill in steps. "Loaded" waits for the loading screen to lift AND the character to be in the map (the
loading screen gives up after its time limit). "Returned" is also a custom event for every player (value: days since the
first visit). ProfileStore knows the first visit already: `profile.FirstSessionTime`, and `profile.SessionLoadCount == 1`
means a brand-new save (expose them from PlayerData; nothing to migrate).

**Rule:** never insert or renumber Onboarding steps. A new early moment or a "came back" step goes into a second funnel
with a fixed per-player session id, or a custom event. Steps in a funnel are in the order of the game.

Related: `onboarding-funnel-counts-later-steps`, `platform/analytics.md`.
