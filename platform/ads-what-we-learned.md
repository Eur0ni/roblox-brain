# Roblox ads: what our first campaigns taught us

Real numbers from +1 Paper Planes' launch ads (2026-11-20 to 23), written by **Zrzy69 with his Claude** on 2026-11-23
and checked against Roblox's docs the same night. Marked: **(docs)** = Roblox's Ads Manager or Kids & Select docs say
so; **(ours)** = what we saw on our own account. Read this before planning any ad spend. Ads cost money: only the owners
run them (`lessons/zero-spend-on-dashboards.md`). A developer's step-by-step method is in
[ads-step-by-step.md](ads-step-by-step.md).

## Setup and billing
- A card can be added only by users 18+; it gets a temporary $1 hold, refunded after checking **(docs)**. Then a $5
  first charge, and later a charge at a threshold or at the end of the month **(ours)**.
- A group's ad account pays with ad credits; to pay by card we used a personal billing account (18+) **(ours)**.
- Converting Robux to ad credit is **permanent and can't be undone** **(docs)**. For us it was a worse deal than paying
  by card **(ours)**.
- A campaign's audience can't be changed after publishing. Thumbnails can be switched on or off but never removed
  **(ours)**.

## How spending works
- Our ad account's day runs on UTC: the daily budget resets at 01:00 Prague time, and a custom date range is in UTC
  too **(ours)**. (The time zone is picked when the ad account is made **(docs)**.)
- Spending is paced, not instant. It comes in bursts (once 12,000 views in 40 minutes, then slow). A budget can't be
  spent "all at once" for a crowd **(ours)**.
- Our $15 a day went mostly in Europe's and Asia's daytime. US prime time (19-22 ET = 01-04 Prague) got the next day's
  fresh budget, and it was our best stretch: overnight 3.4% clicked at 1.3 cents a click, against 2.4% and 1.6 cents
  in the European daytime **(ours)**.
- Servers hold 12 players, so a burst of players just opens more servers. Ad players don't count in Home's "Recommended
  for You" ranking **(docs: discovery-and-launch.md part 2)**, so a burst doesn't start free traffic by itself.

## The learning phase
- Every campaign learns for about 24-48 hours. Pausing restarts it, and so did adding a picture: our campaign went back
  to "Learning" when we added one **(ours)**.
- Finishing learning made our clicks only about 10-15% cheaper. A restart costs a dollar or two, not the campaign.
  Add new pictures in batches, so it restarts once **(ours)**.

## Reporting delays (the trap)
- Views and clicks show within hours; **plays and playtime take up to 48 hours** **(docs)**.
- So during a campaign, "Spent" covers more days than "Plays": cost per player and the click-to-player share look much
  worse than they are. **Compare campaigns only over the same finished days** (a custom date range).
- Don't compare a running campaign with a paused one by their totals. A Claude fell for this on 2026-11-23:
  [compare-ads-fairly](../lessons/compare-ads-fairly.md).

## Plays against "Qualify for Kids & Select"
- The **Qualify for Kids and Select** goal reaches age-checked highly engaged players whose sessions count toward the
  Kids/Select threshold, and the campaign stops by itself once the game reaches it **(docs)**.
- Ours, for the same finished days (plays reported for 20-21.11):

| Goal | Spent | Plays | Cost per player | Playtime a player |
|---|---:|---:|---:|---:|
| Plays ("Launch") | about $18 on 20-21.11 | 591 | about 3 cents | 5.1 min |
| Qualify for Kids & Select | $14.65 | 127 | about 11.5 cents | 5.2 min |

- **Kids & Select cost 2-4 times as much per player, and its players didn't stay longer.** Whether it brings more
  *counted* players per dollar is **not proven**: both ran at the same time and the count lags. Run one goal at a time,
  2 days each, and compare how much the count rises per dollar: that's the only measure that matters for the 100.

## The Kids/Select count (100 highly engaged players)
- A 16+ game gets almost no free traffic: ours had 14 Home views in a week **(ours)**. The count is the big unlock.
- It counts highly engaged, age-checked players over 60 days **(docs)** and moves in steps, hours behind ("evaluated
  hourly" in the docs).
- Ours (Prague time): 9 (Sat 9:00), 15 (Sun 7:00), 19 (Sun 12:00), 26 (Sun 18:00), 27 (Mon 4:00), 31 (Mon 18:00).
  Fast on the first weekend, about 5 a day after. Overall about $1.50-2 of ads per counted player **(ours)**.
- Reaching 100 is a chance, not traffic: Roblox then tries the game on small groups and keeps sending players only if
  they stay. Work on the first 5 minutes at the same time (only about 25% of our new players were still playing after
  5 minutes).
- The refundable **publishing fee** on the checklist is not the speed-up. The speed-up is the **expedited review**, a
  separate refundable **50,000 Robux** **(docs, 2026-11-23)**. (Zrzy69's first notes said 100,000: the docs say 50,000.)

## Thumbnails (ad pictures)

| Picture | Views | Clicked |
|---|---:|---:|
| "1 / 50K / 90M WINS": three panels, the same character calm, then excited, then shocked | 75,766 | 2.9% |
| Mistlands world | 1,923 | 1.9% |
| "1 / 1M / ..." variant | 7,188 | 1.7% |
| Legendary planes | 615 | 1.3% |
| 1 minute / 2 hours | 802 | 1.2% |
| Fire Gorilla boss | 2,803 | 1.1% |
| Thanksgiving Event (from 23.11) | 64 | 4.7% (too early to tell) |

- **The number climb wins.** It's the game's own promise (+1 to huge numbers). Make new pictures as the winner plus one
  change, and keep the winner running so a new one must beat it.
- Don't judge early: at 5,000 views a true 3% picture can show anywhere from 2.5% to 3.5%. Only big gaps count early.
- Shrink every picture to about 320 px wide before uploading: if the story doesn't read in a second, drop it.
- At most about 3 pieces of text. Don't spend the best spot on "PLAY NOW!". One number system, not LVL and WINS
  together. Only what's really in the game.
- In ads, show what a new player gets (World 1, a free event pet), not late content (Worlds 4-5 take hours to reach).
- Tools: Gemini, with the winner and the icon attached, made our winner. ForgeGUI took 20 minutes for one cluttered
  result: not worth it **(ours)**.

## Who came (16+ only, launch day)
- 31% US, 12% Brazil, 7% Mexico, 6% France, 6% UK, 5% Czechia. 54% English, 16% Spanish, 11% Portuguese.
- 67% were 21+: adults with their own money. Ten sales in the first two days (x2, x4 and x8 Wins, x2 and x4 Power, Auto
  Throw, a Sunburst Egg), mostly from two big spenders on one full server. Ads Manager credited only 30 Robux to ad
  players by 23.11 (a player who first joins through an ad is credited to it for 30 days, and earnings show up to 48
  hours late **(docs)**, so that number may still grow).
- Roblox's automatic translation of the name, description and in-game text was already on for 18 languages.
  Translating the text inside thumbnails is a separate switch.

## Around an update
- Title: keep the name, change one tag at a time and only to what is live now: "[⏳ UPDATE]" before, "[🔥 ADMIN ABUSE]"
  during the event, then the update or event. "[🦃 THANKSGIVING]" beat "[🌍 2 NEW WORLDS]" for us: the event was in
  World 1, and almost nobody had reached World 3.
- Countdown icons (the icon darkened, a white hourglass and "18H", "3H", "1H") are made by hand and uploaded again;
  every icon waits for Roblox's approval, so upload a little early. During a live event use a bright banner icon, not
  the hourglass.
- Big games run "admin abuse" about an hour before an update goes live, flowing into it. Our ADMIN events and
  announcements can reach every server (MessagingService).
