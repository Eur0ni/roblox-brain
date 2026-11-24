# Nothing pops up before the first core action

**What happened:** Airplanes, 2026-11-23. 12.6% of new players never threw (phones 15.7%). Playing it as a new player,
before the first throw the screen already had: a Starter Pack button with a 15-minute countdown running, a Robux button
by the throw bar, reward and gift buttons, the boss JOIN banner (the guide's first tip, so it pointed there instead of
the sand), a group-gift reveal, an invite-egg reveal, admin notices and announcements; and a lower guide tip flashed for
half a second ("Go to the egg!") when its turn came while the HOLD hint wasn't on screen yet.

**Fix:** one shared helper (`FirstThrow.done(player)` / `FirstThrow.after(player, fn)`, reading a "Throws" attribute; nil
counts as not yet, so nothing slips through while the save loads) and every popup, offer, reward, banner and notice
waits for it, then comes as before. Delay, don't remove: an offer's timer starts at the first throw (else the hidden
minutes are used up); a reward that waits is owed in the save (`inviteEggOwed`) so leaving first doesn't lose it; spread
the things that waited by a few seconds so they don't land in one burst. News that would be stale (a boss coming) goes
only to those who have thrown. The guide's tips that send the player elsewhere need the first throw too. A new player
also starts ON the spot of the core action (moved there by code on their first spawn; the map's spawn stays for
everyone else), and a touch hint's timer counts from when the loading screen lifts (they spawn under it).

**Rule:** from the first build, list everything that can reach a brand-new player before their first core action, and
gate all of it on one helper. Time hints from when the screen is visible, not from the spawn.

Related: `time-the-first-minutes`, `test-as-a-new-player-not-an-owner`, `platform/offers-and-starter-packs.md`.
