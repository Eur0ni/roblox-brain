# "Ready to launch" means the first five minutes are measured, not that the features are done

**What happened:** on 2026-11-17 +1 Paper Planes was "ready" (the release wipe made, a second folder opened for World
4). In the three days to the launch we merged 12 feature pull requests: throw feel, gates, a boss per world, a 4th
leaderboard, landmarks, World 2 props, a plane camera setting. One and a half were about a new player's first minutes.
The tests in the docs had been played on owner accounts (free Auto Throw, the +60% group pet), and the phone test was Studio's
device view. On launch day the real players showed what nobody had felt: the spawn faced away from the sand, the first
throw flew 0 m, two instructions pointed opposite ways, the first gift came at 10:00, a phone downloaded every world
before it could move. **75% left within 5 minutes; 16-18% ever reached the first rebirth** (the leader of the genre:
about 85%; its first rebirth ends its tutorial). The fixes came 5 and 24 hours after the publish.

**Rule:**
- A week before launch, **freeze new content** (worlds, bosses, boards) and work only on the first five minutes.
- Play them **as a stranger**: a fresh save, not an owner account, on a real phone, by someone who has never seen the
  game. Time them with a scripted player (`time-the-first-minutes.md`).
- Make **the first big reset (rebirth) the end of the tutorial**, about 90 seconds in, and the second world minutes
  away. Aim for 60%+ reaching the first rebirth.
- Run **a weekend public test with "Exclude from recommendations"** and read the 5-minute retention, the new-player
  session time, D1 and the funnel in the real order (`onboarding-funnel-counts-later-steps.md`) before the real launch.

Related: `test-as-a-new-player-not-an-owner.md`, `postmortems/plus-one-paper-planes/launch-checklist.md`.
