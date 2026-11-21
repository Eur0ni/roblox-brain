# The onboarding funnel counts a step as done when any later step happened

**What happened:** Airplanes, 2026-11-21, the first day after going public. The Creator Hub's onboarding funnel said
"First pet 216 > First boss fight 107", so the boss looked like the problem. But Roblox counts a skipped step as done,
and our steps weren't in the order players meet them (the first rebirth at 3:00 came after "First boss fight" in the
list, and the boss comes 0-15 minutes in). So "First boss fight 107" really meant "fought **or rebirthed** or reached
World 2". Read in the game's real order, most of the drop was players leaving between 0:40 and 3:00, long before any
boss. The same mix-up made "First level up" (0:46) look like a wall when plane 2 (0:28) came first.

**Rule:**
- Each onboarding number means "did this step **or any later one**". Before reading drops, write the steps next to
  the real order a new player meets them (time a playtest), and read each drop as "left after the last step they
  certainly did".
- Put the steps in the order of the game from the start. A step that comes early in the game must never be added at
  the end later: reaching it fills in every step before it. Early moments go in as custom events instead.
- Check every step fires where its name says: "Joined" fired when the save loaded (before the client had loaded),
  "First throw" when the plane landed, "Prompt shown" only when Buy was pressed in one window.
- Add timing events for the first minute: loading time and quitting while loading (server clock from PlayerAdded to a
  "loading screen lifted" remote), and the seconds to the first core action.

Related: `count-every-robux-prompt`, `platform/analytics.md`.
