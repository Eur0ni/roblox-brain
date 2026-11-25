# YouTube study: 118 Roblox videos, 6 topics (25 Nov 2026)

**How it was made:** `yt-dlp` searched YouTube for 50 videos per topic, the 20 most viewed (2–60 min, no
duplicates, off-topic ones dropped) were kept, and their captions were downloaded as text. No Gemini calls were
needed, so it cost nothing. One Claude agent per topic read all 20 transcripts and wrote ranked notes.
118 of 120 had captions (2 monetization videos had none).

| Topic | Notes | Lists / transcripts |
|---|---|---|
| Roblox development & game design | [notes/1-dev-and-design.md](notes/1-dev-and-design.md) | `lists/`, `transcripts/1-*` |
| Player retention & the algorithm | [notes/2-retention.md](notes/2-retention.md) | `transcripts/2-*` |
| Gameplay loops | [notes/3-gameplay-loops.md](notes/3-gameplay-loops.md) | `transcripts/3-*` |
| UI design | [notes/4-ui-design.md](notes/4-ui-design.md) | `transcripts/4-*` |
| Monetization | [notes/5-monetization.md](notes/5-monetization.md) | `transcripts/5-*` |
| What makes a game fun | [notes/6-fun.md](notes/6-fun.md) | `transcripts/6-*` |

**Redo it for a new topic:** `yt-dlp "ytsearch50:<query>" --skip-download --print "%(id)s|%(view_count)s|%(duration)s|%(channel)s|%(title)s"`,
then `--write-auto-subs --sub-langs "en.*" --sub-format vtt` on the chosen ids. `--flat-playlist` is faster but
sometimes returns no view counts.

**Watch for:** about 8 of the 20 retention videos sell courses or templates, and their revenue numbers are
winners' stories. Creators disagree on how big the Kids/Select gate is (100 / 250 / 500 players): check Roblox's
docs or the Creator Hub dashboard, not YouTube.

## The 12 techniques that showed up across topics

Ranked by how many topics and videos back them.

1. **The repeated action must be fun in a grey box first.** If it isn't fun without the map, skins or story,
   more features won't fix it. (loops, fun, dev)
2. **Juice that action**: a sound with variations, particles, a squish and a tiny camera kick on every repeat.
   The Forge's testers played for hundreds of hours with 8 ores because mining felt good. (fun, loops, retention)
3. **Close the loop**: action → reward → upgrade, and every upgrade earns more, so the next action is better.
   (loops, dev)
4. **The thumbnail is a promise; pay it off in the first 30–60 s.** Home now counts first-play bounce (leaving
   under 60 s / 1–3 min), so a great thumbnail on a slow start hurts. Show, don't tell, in the tutorial.
   (retention, loops, dev)
5. **Stack loops at three scales** (seconds / minutes / days) and always show one clear next goal. (loops, fun)
6. **Days 2–28 matter as much as day 1.** Home ranks recommended players on D1, D2–7 and D8–28 windows. Plan the
   week-2 update before launch. Daily hooks: rewards, 3 daily goals, a timed event, a visible countdown to the next
   drop. (retention, fun)
7. **Social on purpose**: invite button, friend bonus, a favourite prompt at a happy moment, co-op that needs each
   other, things to show off, moments worth clipping. (retention, loops, fun)
8. **A real gameplay video on the game page**: +31–39% playtime from recommendations in Roblox's test. Free,
   about 20 minutes, no voice-over or music with lyrics. (retention)
9. **Measure, then fix the worst stat one at a time.** Log tutorial steps as a funnel, find the steep drop on the
   first-session curve, play to that moment. Change one thing, judge after 1–2 weeks. Watch real players live in
   launch week. (retention, loops, dev)
10. **Money: repeatable products that fix a pain the player feels right now**, offered where the pain happens
    (a "+" next to coins, a pad by the feature), plus a few permanent passes. Currency packs sell worst; a bare VIP
    badge doesn't sell. Keep a product only if playtime and retention don't drop. (monetization, retention)
11. **Purchase safety**: one server `ProcessReceipt`, grant once per `PurchaseId` (ProfileStore cache, wait for the
    save), never grant from client "purchase finished" signals, check passes with `UserOwnsGamePassAsync` on join.
    (monetization)
12. **UI that scales and reacts**: Scale not Offset, one `UIAspectRatioConstraint` per container, buttons grow
    ~×1.15 with Back-Out tweens of 0.2–0.3 s, windows slide in with a light blur, one colour per job (green = buy).
    Test on an iPad view too. (ui)

**What the videos push that we don't do for a kids' game:** pay-to-win packs, paid crates and rerolls, countdown
pressure on offers, paid streak repair, troll products, subscriptions players "forget about". Several creators
rank these top earners; they are predatory for 6–12 and some break Roblox's paid random items rules.

**Gap the videos left:** none of the 20 UI videos covers phone tap-target size, safe areas, or hover not firing on
touch. Use our own rules (`roblox-brain/ui/`).
