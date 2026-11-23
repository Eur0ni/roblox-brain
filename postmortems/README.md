# Postmortems: why a game did or didn't take off

One folder per game, written after launch from real numbers: what happened, why, what we'd do differently, and how
we found out. Read them when starting a new game, before setting a release date and before buying ads.

| Game | Launched | Result | Biggest lesson |
|---|---|---|---|
| [+1 Paper Planes](plus-one-paper-planes/) (Airplanes) | 2026-11-20 | 2,173 visits in 3 days, 96% from ads, 25% still playing at 5 min | Kids can't see a new game until 100 highly engaged players have played it. Ads are how to get them, but only 31 of 1,239 counted: a timed log of the count showed plain Plays ads bring about 10 a day (about $1.50 each); log the count, and make the first minutes keep players, so each ad player counts |

## How to write one
1. **Our numbers**, with the date and the dashboard page each came from (`plus-one-paper-planes/our-numbers.md` is the
   pattern). Note what includes the team's own play.
2. **The leader** of the genre, from public data: `tools/rival-stats/rival-stats.ps1 <placeId>` (its badges are its
   funnel), chart history sites, code guides, its page pictures.
3. **Side by side**, row by row.
4. **What changed** between "we're ready" and the postmortem, from `git log`, with who each change was for.
5. **Why**, most important first, each with its evidence and a lesson in `lessons/`.
6. **What to do now** (for the owners) and a **checklist** for next time.
