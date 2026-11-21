# Analytics (Creator Dashboard)

Docs: `production/analytics/*` (analytics-dashboard, funnel-events, economy-events, custom-events, custom-fields,
journey-events, retention, acquisition...), `production/configs`, `production/experiments`, `reference/engine/classes/AnalyticsService`.
Ready code: [modules/Analytics](../modules/Analytics/).

## The dashboards
- **Who sees them:** a game needs 10+ daily users and 10+ play hours for 7 days in a row for every chart. The owner needs
  a verified email and 2FA.
- **Retention:** cohorts by first play date. D1 = came back the next day, D7 = on the 8th day, D30 = on the 31st. A cohort
  table shows 7-day playtime per user, payer conversion, and revenue per user.
- **Engagement:** session time, and "New User First Session Retention" (% of new players still playing X minutes after
  joining). Roblox's rule: fun within 5 minutes.
- **Monetization:** revenue, conversion (% of daily players who pay), ARPPU (revenue per payer), ARPDAU (revenue per
  daily player = conversion x ARPPU). High ARPPU with low ARPDAU = a few big spenders.
- **Acquisition:** where players come from (Home recommendations, Continue, Today's Picks, Friends, Search, Charts,
  Sponsored ads, Search ads, Teleport, Other = outside links), with impressions, play-through rate, D7, 7-day playtime and
  30-day revenue per source. Share links show separately: make one per channel (TikTok, YouTube...).
- **Performance:** frame rate, crashes, memory, server load (P50/P90), near real time.
- **Filters** (also used by Configs and Experiments): age, country, language, platform, source, new or returning, payer
  group (Top 15% / Intermediate 35% / Casual 50% / Lapsed / Never), days active in the last 7.
- **Benchmarks:** our numbers next to "games with similar players" (or the genre, or all games with 100+ daily users), as
  a band from P50 (middle) to P90 (top 10%). Below the band = the bottom half. Covers retention, session time, ARPPU,
  ARPDAU, conversion and play-through rate.
- **Explore page:** custom charts, formulas, CSV export. AI reports only from 1,000+ daily users.
- **Do this:** get D1 and session time to at least P50 before buying ads (Home ranks on them). After every update, compare
  D1, D7, session time, conversion and ARPPU with the week before.

## Funnels
- `AnalyticsService:LogOnboardingFunnelStepEvent(player, step, stepName, customFields?)`: the new-player funnel.
- `AnalyticsService:LogFunnelStepEvent(player, funnelName, funnelSessionId, step, stepName, customFields?)`: recurring
  funnels (a shop visit, a boss round, a purchase). A new `HttpService:GenerateGUID()` per go.
- Rules: 10 funnels per game, steps 1-100. Only the first log of a step counts (repeats are ignored but still use the rate
  limit). Skipped steps count as done. Filters and fields only count at step 1. The 10 newest sessions per player per
  funnel are tracked. Progress expires after 180 days.
- Changing steps: set the dashboard's dates to start after the change.
- **Do this:** onboarding = Joined → first core action → first reward → first purchase with soft currency → first level
  → first rebirth or big goal. Log on the server, after the action really happened. Never rename or reorder steps.
- **Because skipped steps count as done, each step's number means "this step or any later one".** Order the steps as a
  new player really meets them (time a playtest), never add an early moment as a new last step (it fills in every step
  before it: use a custom event), and read the drops in the game's real order
  ([lessons/onboarding-funnel-counts-later-steps](../lessons/onboarding-funnel-counts-later-steps.md)).
- **Count every Robux prompt** from the server's `PromptGamePassPurchaseFinished` / `PromptProductPurchaseFinished`
  (they fire for LocalScript prompts too) ([lessons/count-every-robux-prompt](../lessons/count-every-robux-prompt.md)).

## Economy
- `AnalyticsService:LogEconomyEvent(player, flowType, currencyType, amount, endingBalance, transactionType, itemSku?, customFields?)`
  - flowType: `Enum.AnalyticsEconomyFlowType.Source` (got) or `.Sink` (spent). Amount always positive, balance >= 0.
  - transactionType: `Enum.AnalyticsEconomyTransactionType` names (IAP, Shop, Gameplay, TimedReward, Onboarding,
    ContextualPurchase) or your own. Over 20 types or 100 SKUs become "Other". Plan for at most 5 currencies.
- Charts: sources vs sinks (should roughly balance), average wallet of payers and non-payers, top sources and sinks.
- **Do this:** one currency name per real currency. Put the world/zone in a custom field, not in the currency name. Add up
  frequent sources (every throw, every click) and send them once a minute per player.

## Custom events and fields
- `AnalyticsService:LogCustomEvent(player, eventName, value?, customFields?)`. 100 event names. Charts: count, unique
  players, average, sum, min, max. About 24 h delay.
- Custom fields: at most 3, keys `Enum.AnalyticsCustomFieldKeys.CustomField01/02/03.Name`, **values must be strings**.
  After 8,000 combined values the rest show as "Other".
- **Do this:** few fixed event names, the detail in a field (`Boss result` + boss id + win/lose, not one event per boss).

## Other AnalyticsService
- **Journeys** (new): `LogJourneyEvent(player, journeyName, nodeName, journeySessionId?, customFields?)` for branching
  paths (a Sankey chart). Set the journey up in Creator Hub first (2-10 stages, 1-10 nodes each).
- **Progression** events (`LogProgressionStart/Complete/FailEvent`) exist but show in no chart yet.
- `GetPlayerSegmentsAsync(player)` (server): payer group, new/returning, source, engagement level.
- `FireEvent`, `FireCustomEvent`, `FireInGameEconomyEvent`, `FirePlayerProgressionEvent` are old: don't use them.

## Limits and testing
- **Only from the server of a published game.** Studio and clients send nothing. Test live: Analytics → Funnels / Economy
  / Custom → **View Events** shows events in near real time; charts come about a day later. Data is kept 90 days.
- Rate limit: 120 + 20 x players calls per minute (per server).

## Configs and Experiments (A/B tests)
- **Configs:** live key/value settings (string, number, bool, JSON), up to 1,000. Server: `ConfigService:GetConfigAsync()`
  then `:GetValue(key)`; per player (for targeting and experiments) `GetConfigForPlayerAsync(player)`. Published values
  reach servers in 15-60 s; call `Refresh()` when `UpdateAvailable` fires. `SetTestingValue` for Studio tests.
- **Experiments:** 14-60 days, a control and up to 2 variants of a config value. A player joins the test at their first
  `GetValue`, so read it late (where it's used). Results: D1, D7, playtime, ARPU, ARPPU, conversion, session time and up to
  3 of your own events, with confidence intervals. Harm alerts in the first 24 h, judged from 10,000+ players.
- **Do this:** put the numbers you'll want to tune (reward amounts, timers, starting currency) in Configs from the start.
