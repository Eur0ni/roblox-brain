# rival-stats

A Roblox game's public numbers from its place id, in one PowerShell command. No login and no key: it reads Roblox's
public web data (the same numbers the game's page shows) and sends nothing but the id.

```powershell
powershell -ExecutionPolicy Bypass -File .\rival-stats.ps1 89352481582001 84561834629230
```

The place id is the number in the game's link: `roblox.com/games/<placeId>/...`. Give as many as you like.

## What it prints
- Name, creator, and the group's member count (a big group is a big pull-back channel).
- Made and last updated, players online now, visits (and visits a day since it was made).
- Favourites and likes, each as a share of visits.
- Server size and genre, and the whole description (codes and the "like and favourite" line live there).
- Every game pass and its price (developer products are not public).
- **The badges as a funnel**: how many players earned each one, all time and in the last day, as a % of the most-earned
  badge. Most simulators give "Welcome", "First Rebirth", "World 2"... so this is the closest thing to a rival's
  onboarding funnel we can see. Read the **past day** column: a badge made later has fewer all-time players.

## What it found the first time (2026-11-23)
"+1 Plane Throw" (the leader of our genre): 85% of its players rebirth and 36% reach World 2 (all time), x2 Power costs 3
Robux, 249,180 group members. Ours: 0 badges, so the same view needs the Creator Dashboard (16% rebirth, 3.5% World 2).
The whole story: [postmortems/plus-one-paper-planes](../../postmortems/plus-one-paper-planes/).

## Notes
- Windows PowerShell 5.1. Numbers print with commas and dots on any Windows language.
- A Roblox endpoint can change: if a part prints a warning, the rest still prints.
- Players online is one moment. Run it at the same hour on several days, or use a chart history site (RoMonitor Stats,
  newtoplay) for the trend.
