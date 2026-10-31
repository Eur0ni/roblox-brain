# Tycoons: what we learned

From HauntedHouseBLOX ("Haunt Lot Tycoon": 12 players, each builds a haunted manor on a lot round
a town square). Research sources are in that game's `docs/DESIGN.md`, section "Sources".

## The loops
- **Earn → spend → expand**, and every purchase must change the base so you can see it. No
  invisible stat-only buys on the main path.
- Stack three loops: seconds-to-minutes (collect, buy), medium (finish a section, quests, daily
  rewards), long (rebirth/prestige, new styles, new areas). Without an endgame a tycoon is played once.
- **Rebirth** that keeps permanent bonuses turns a 4-hour game into a long one. Ours: income
  × (1 + 0.75 × rebirths), costs × 1.15^rebirths, tokens for a permanent perk shop, and unlocks
  (styles, new areas) at set rebirth counts. Runs get shorter until ~rebirth 20; new content
  carries the late game. Show "you keep / you lose / you gain" before confirming.

## Pacing
- Each purchase should cost about **2–5 minutes** of current income; waits over ~10 minutes feel
  slow. Start fast (first buys in seconds), end around 15 minutes per buy.
- Upgrades (levels 1–5 per money maker) fill the gaps, so something is almost always affordable.
- Write a **balance sim** (pure Luau, run from the command bar) that buys greedily and prints time
  per section for rebirths 0, 1, 5, 10, 20. Re-run it after every price change. Our first run: ~4.5 h.
- Income ticks once per second on the server. Droppers and conveyor candy are **client-only
  visuals**; the server never simulates physics drops for 12 plots.
- An uncollected "bucket" at the plot (capped at ~10 minutes) gives a reason to walk back;
  an Auto-Collect pass removes the walk.

## Plots and pads
- 12 plots facing a central hub. Progress is saved **per player**, not per plot: any free plot
  rebuilds their base instantly (`modules/PlotClaim`). Auto-claim the nearest free plot after 30 s.
- Pads appear **where the item will be built**, so the base grows where you stand. Show 2–3 pads
  at once; buying one reveals the next.
- Pad colours: affordable vs not (we used orange/red pumpkin pedestals). Name, price and effect
  ("+17/s") on a billboard above.
- A see-through guide trail to the cheapest affordable pad (green) or the next one (gold), with a
  setting to turn it off. A Build Menu lists the same items (for mobile/console) and sends the
  same request to the server.
- New pads ignore touches for a second (`lessons/pad-buys-itself.md`).
- Order rules: ceilings before hanging things, stairs before upstairs items, belts before droppers
  (`lessons/build-order-nothing-floats.md`). The first two buys are free, to teach the pads.
- Only the owner can use their pads, collector and upgrades; others can walk through.

## Making it pretty and alive
- Build architecture from parts in builder scripts (`tools/`), small props from vetted models.
- Each upgrade level changes the machine itself and adds motion and sound
  (`lessons/upgrades-change-the-machine.md`).
- Tie income to looks: our trick-or-treaters pay by "Spook Rating", which grows with each room.
- NPC visitors that walk through the base and react are a big part of the fun. Render them on
  clients from a shared route config so payouts match what players see.
- A day/night clock from server time (no network traffic) with a special night every few nights.

## Onboarding (first 2 minutes)
- 0–10 s: a beam and arrow to the nearest free plot. 10–20 s: claim, welcome banner, two free
  pads. Then: collect → first buy → five buys → first big unlock.
- The quest tracker always shows the single next thing to do, with an arrow. One-sentence hints.
- Log each step with `AnalyticsService:LogOnboardingFunnelStepEvent` to see where players quit.
- Retention extras: offline earnings (a share of income while away, capped), daily rewards
  (make them more than just currency), quests (a main chain + daily + weekly), trophies/badges.

## Social
- Global leaderboards in the hub, visiting other players' bases, and a "rate this base" button
  (we gave +1% income for an hour per rating, capped).

## Monetization that fits tycoons
- Passes: 2x income (the flagship), auto-collect, faster makers, better offline earnings, VIP
  (lounge, tag, daily gift), plus cosmetics (pet, flying broom, effects).
- Developer products often earn more than passes because they can be bought again: currency packs
  that **scale with progress** (minutes of the player's income, with a minimum), timed boosts,
  "build the next pad now" (pays the equivalent if nothing fits), a server-wide boost that thanks
  the buyer. No rebirth skips.
- See the `roblox-monetization` skill for the rules.

## Performance
- A full base can reach thousands of parts per plot: use StreamingEnabled, non-colliding decor,
  slimmed meshes, and test on a phone (`lessons/part-count.md`).
