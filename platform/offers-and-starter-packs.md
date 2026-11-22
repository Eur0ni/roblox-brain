# Offers: starter packs, pop-ups and deals

Read on 2026-11-22 for Airplanes. Roblox docs: `production/game-design/starter-pack-design`, `contextual-purchases`,
`monetization-foundations`, `ui-ux-design`, `balance-virtual-economies`, `resources/feature-packages/bundles`,
`production/monetization/passes` (free trials), `managed-pricing`, `production/analytics/monetization`,
`production/experiments`. Roblox's Community Standards ("Roblox Economy", "Paid Random Items"). DevForum announcements:
"Managed Pricing" (2026-06-15), "Roblox-Provided Discounts on In-Game Items" (2026-09-09). From outside Roblox: a
Stanford field test of promotions in a free game (160,000 players, 2017), Google Play's and PocketGamer's starter pack
advice (2016, phone games), the University of Sydney's report "Misleading and Deceptive Monetisation in Roblox" (May 2026).

**The short version:** the first purchase is the hard one, so make one small, generous, honest offer for new players
(a starter pack), keep it on a HUD button with a real timer, open a window by itself only at a quiet moment and only
one at a time, never put anything random in a pack, and count every step (seen, opened, prompt, bought).

## 1. Why the first purchase matters
- **Payer conversion** = the share of a day's players who pay. It is small everywhere (phone games: about 3.5% of
  players pay, AppsFlyer 2016). A kids' Roblox game can sit far under 1%; one DevForum game had 0.06%.
- A player who has paid once pays again far more easily, and leaves less (Roblox, Google Play). So the first offer
  is cheap and generous on purpose: its job is the first purchase, not the money.
- Stanford's test: players who got discounted bundles converted 37% more and paid about 24% more over six months
  than players who got none, with no harm later. Offers from the first day converted the most players (offers that
  started on day 25 earned the most in the long run).
- Roblox: a game with a starter pack earns **2-10% more on average** (industry benchmarks; more if the game sold
  badly before).
- The dashboard's numbers (Monetization → Overview): conversion rate, paying users, **ARPPU** (Robux per paying
  player), **ARPDAU** (Robux per daily player). High ARPPU with low ARPDAU = only a few players pay: widen the cheap end.

## 2. The starter pack (Roblox's own recipe)
| Question | Roblox's answer |
|---|---|
| Who and how often | New players. **One purchase per player**, then it is gone for them. |
| From when | **From the first spawn.** Don't hide it behind the tutorial, a first match or play time: fewer see it. |
| How long | A timer, so it doesn't outlive its use (500 coins mean nothing at level 10). **24 hours to 3 days**; "give players time to decide rather than aggressively limiting it". (Google Play: 3-5 days. PocketGamer: 3-7 days.) |
| Where | A **HUD button that shows the countdown** for as long as it runs; the top of the store with the timer and the discount; a pop-up, sparingly. |
| What is inside | **2-5 things** that give a head start: currency, resources, a progress boost, powerups, and one exclusive cosmetic (a trail, an aura). The buyer should "feel smart and special". |
| Price | **99, 199 or 299 Robux; anything under 399** (about $5). |
| Discount | **About 90%**, so the value is obvious at a glance. Things with no Robux price (XP): work the value out from the time they take to earn. |
| After it | Enough else to buy at many prices ("spend depth"), or the new payer has nowhere to go. |

What we add to it:
- **Nothing random in the pack.** Roblox: "Bundling several items including a random item into a single paid pack
  would still make the entire bundle a paid random item" (odds on screen, blocked where `ArePaidRandomItemsRestricted`).
  Put a named pet in, never an egg or a spin.
- **Show what is inside before Roblox's prompt.** A DevForum game's pack button opened the purchase prompt straight
  away; players didn't know what they would get (conversion 0.06%). The button opens a window: every item as a
  picture with its amount, the price, the time left, then Buy.
- **The button from the first spawn, the window later.** Roblox itself says a starter pack on the loading screen of
  the very first visit is wrong: the player can't judge its value yet. Let the button sit there; open the window by
  itself only once they know what the items do (after the first rebirth, level-up or upgrade).
- **Currency in the pack follows our rule** (`roblox-monetization`): an amount that still matters when it is bought.

## 3. Pop-ups (a window that opens by itself)
Roblox's five places for an offer outside the shop ("right item, right time"):
- **In play, at a pause:** Dress to Impress sells theme picks between rounds. Only where the player has time to go
  through Roblox's whole purchase flow (buying Robux takes many seconds). No pause in the game = no offer there.
- **Before play:** Doors sells run items in the lift before each run, with what each one does.
- **In the lobby, on a 3D thing:** a stand or a sign; if it shows only some items, it opens the full shop.
- **Matching items:** Bee Swarm lists its two passes that work together one under the other. Offering the second
  after the first is fine; done for every pair it becomes noise, so sell the pair as a bundle.
- **In the UI:** a badge on the shop button, an event window, a loading screen offer (Adopt Me: on later visits), a
  plain window (Adopt Me offers a bigger house while you look round the small one).

Rules:
- **One at a time.** Roblox: "implement logic that prevents multiple modals from layering". Every window that opens
  by itself (offers, rewards, "new world", a wheel) goes through one queue.
- **Sparingly.** "Some players feel that popups are aggressive." Roblox's moments for the starter pack window: at
  spawn on the **last day** of the offer, at a **level-up**, after a lost match where the pack would have helped.
- Our numbers (ours, not Roblox's): one offer window per session at most, never in the first minutes, never over a
  fight, a flight, a cutscene or another window, and never twice for an offer the player closed today.
- **A big X that works at once.** Closing costs nothing, and the offer stays on its HUD button.
- **It opens for something that happened now**, never because a saved value arrived at join
  (`lessons/first-value-is-not-a-change.md`: a wheel that opened on every rejoin).
- The biggest pack gets the biggest card: size and space show "best deal" (Dragon Adventures).
- Kids: calm words ("View item", "Open shop"), pictures over text, the phone layout first (315 points of height).

## 4. Kinds of deals
| Deal | What it is | Notes |
|---|---|---|
| Starter pack | Once, new players, a timer | Part 2. |
| Moment offer | Shown once, at the moment it helps (out of currency) | No HUD button; gone when closed. |
| Event bundle | Until a calendar date (a holiday), exclusive things | Its own event currency and shop keep the main economy safe. |
| Pair bundle | Two matching items for less than both | Instead of prompting the second item. |
| Daily drip | Pay once, collect a part every day for 30 days | Brings players back too (Google Play, PocketGamer). Each day's part must be fixed, not random. |
| Pass free trial | Roblox's "Try" button: a pass for one session | From 2026-12-02, part 6. |
| Roblox's own discounts | Roblox gives some players a discount on our passes and products | Roblox pays: we earn on the full price. Shown in Roblox's Shop, a banner or a notification. Turn the Shop button on (Creator Hub → Monetization → Shop). |
| Flash sale | A lower price for a short, announced time | Switched on through Configs (no server restart), tested with Experiments. Must be a real, rare sale (part 5). |

## 5. Honest deals: the rules, and what gets a game into trouble
Roblox's rules (Community Standards):
- No "deceptive, sensational ... or otherwise misleading content ... used to drive discoverability, monetization, or
  engagement". A countdown that starts again and a "discount" on a price nobody ever paid are exactly that.
- A pack with one random thing in it is a paid random item (part 2).
- No "removing functionality for buyers without proper notice": what was sold stays, also after a rebalance.
- No selling game items outside Roblox, no donation or charity prompts. A tip jar is fine if it says the player gets nothing.

What a study found (University of Sydney, May 2026: 14 of 15 top-earning Roblox games; it asks regulators to step in):
"daily discounts" that are there every day, so the low price is the real price; "worth" prices that were never
charged; countdowns and limited-time offers that aren't; offers pushed right after a loss; near-miss pictures; prices
hidden behind a second currency; no way to a refund. A supermarket chain lost in court over the same kind of fake
discounts (Australia, 2026), and Epic had to refund players for purchases they didn't mean to make. These are the
things to stay clear of.

So for our games:
- **The timer is real:** one end time per player, saved on the server, shown from the server's clock. It never starts
  again, not after a rejoin, an update or a reset of the offer's code.
- **The crossed-out price is real:** the sum of what the same items cost in our store today, read from Roblox. "x% off"
  is worked out from the prices this player sees (regional prices, Roblox Plus and price tests change them), never
  typed into a picture. If an item has no price of its own, list what is inside and leave the % out.
- **No offer window right after a loss** in a kids' game, although Roblox's guide lists it as a moment.
- No "LAST CHANCE", no fake "only 3 left", no second window when the first was closed.

## 6. Building it
- **A timed or one-time offer is a developer product of its own, marked not Listed.** A game pass on sale can always
  be bought from the game's page, timer or not, and a Listed product is sold by Roblox's Shop and outside the game:
  both make the timer a lie. One product per bundle also gives the bundle its own sales numbers.
- Roblox can't limit a product to one purchase, and the server has no clean way to refuse a receipt. So the server
  never opens the prompt for an offer that is bought or over, and **a receipt that arrives anyway is granted** (a
  prompt left open past the end, a prompt opened by a cheat): a purchase is never lost.
- Save the offer in the player's data: when it started (`os.time()` on the server), and the PurchaseId when bought,
  in the same save as the grant (`modules/Purchases`, `PlayerData.processPurchase`).
- A pack can't hand over a real game pass. If a pack includes one, save it as a given pass with its own record, like
  a gift (`lessons/gifting-a-game-pass.md`), or sell the pass next to the pack.
- **Roblox's Bundles package** (Creator Store, needs the "Core" package) does all of this ready-made: a HUD button
  with the countdown, the offer window, one-time tracking, and three kinds: `RelativeTime` (a timer from the first
  showing: the starter pack; by default it **counts only time in the game**, so say "play time left" or switch
  offline time on), `FixedTime` (until a date), `OneTime` (a moment offer). It shows the bundle's price against the
  sum of its items' prices. It wants to route `ProcessReceipt` and keeps its own data store: in a game that already
  uses `modules/Purchases`, copy its design instead of dropping it in (two stores for one purchase).
- **Free trials for game passes** (from 2026-12-02; a trial runs only for a pass that has it switched on in Creator
  Hub → Monetization → Shop → Free Trials; new passes start with it off: look at that page once after the date).
  A player presses "Try" in Roblox's Shop and has the pass for that session;
  it becomes "Buy" before the session ends. During a trial `UserOwnsGamePassAsync` is true and
  `PromptGamePassPurchaseFinished` fires with `true`. So before switching one on: nothing permanent may be saved from
  owning a pass, and "bought" is only `MarketplaceService:GetPassOwnershipAsync(player, passId).Owned`
  (`lessons/pass-free-trials-need-live-checks.md`). In Studio a trial lasts one hour, for testing.
- **Managed Pricing** (since 2026-06-15; it joined regional pricing and price optimization): new games and new items
  are in it by default. It runs price tests by itself at least every 90 days (a notice 7 days before; we can move or
  refuse a test, or take an item out) and keeps a new price only if it earned more. Regional prices are 30-100% of
  ours. Roblox's numbers: regional pricing +4-10% Robux spent and +43-52% pass purchases in the cheaper regions;
  price tests +4% earnings on average. A price test needs about 60,000 purchases in 30 days. Every price on screen
  must be read from Roblox: the tool finds typed-in prices and asks for them to be fixed first.

## 6b. What building it taught us (Airplanes, 2026-11-22)
The code to read: Airplanes `src/server/StarterPack.luau`, `src/server/OfferCards.luau`, `src/client/Ui/StarterPackMenu.luau`,
`StarterPackButton.luau`, `OfferCard.luau`, `Quiet.luau`.
- **The owners never see their own offer** if they own one of its things for free (a free pass for the team). Give the
  offer a dev command that forces it on for one visit, and say so in the docs, or nobody on the team can look at it.
- **A pet (or item) no egg gives breaks every "has a pet" rule:** the free first egg, the tutorial's egg tip, a balance
  script's "this pet is in no egg". Ask "does it come from an egg?", not "is it the gift pet?".
- **Pick the offer cards' moments by comparing the save every few seconds** (more pets than last time, more planes, a
  rebirth), not with hooks in five systems. Joining is the first look, so it is never "something happened".
- **The server sends an offer, the client waits for a quiet screen, and only an offer that really showed is counted**
  (the client answers "shown"). Otherwise a card sent during a boss fight is used up unseen.
- **One "is the screen quiet" check for everything that opens by itself:** no fight, flight, charge, cutscene (the
  camera isn't the player's), window, or anything showing in the HUD's middle box. An empty see-through layer that is
  always there (a confetti layer) must not count, or the screen is never quiet.
- **Where a small card goes:** under the right-hand buttons when there is room, else beside the lowest of them. On a
  touch screen it must end above the jump button (61% of the height). Make the **whole card** the button: on a phone
  the brick inside it is tiny.
- The time attribute for the client is the **server's clock** (`workspace:GetServerTimeNow()` plus the seconds left),
  not `os.time()`: a phone's own clock can be wrong. The save keeps `os.time()`.
- Roblox's advice is a discount of about 90%. With real prices ours came to 56% (three Store items worth 227 for 99):
  say the real number.

## 7. Measuring an offer
- Four steps for every offer: **seen** (the button or window was on screen), **opened**, **prompt shown**, **bought**
  (`lessons/count-every-robux-prompt.md`). "Nobody buys" means something different at each step.
- **Experiments** (14 to 60 days) can test starter pack kinds, prices and where the shop shows; payer conversion and
  ARPU update every 5 minutes in the first day, to catch a change that hurts. A small game can't reach a sure answer:
  the tool shows the smallest change it could detect before the test starts.
- Watch the other side too: first-day returns, playtime and the like ratio. An offer that annoys costs more than it earns.

## Checklist for a new offer
- [ ] Nothing random inside; every item named with its amount, in the window, before Roblox's prompt.
- [ ] Its own developer product, not Listed; a receipt is always granted; the offer's state is in the player's save.
- [ ] The timer is one real end time per player and never restarts.
- [ ] Prices and the "% off" come from Roblox's prices for this player; the crossed-out price is a real one.
- [ ] A HUD button for as long as it runs; a window by itself at most once a session, at a quiet moment, through the
      one queue; a big X.
- [ ] Calm words; fits a phone; nothing right after a loss.
- [ ] Seen, opened, prompt shown and bought are logged.
- [ ] The owner said yes to the price and the contents (creating the product is free; never buy anything).
