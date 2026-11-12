---
name: roblox-monetization
description: Roblox projects only. Use when adding or changing Robux purchases in a Roblox game - game passes, developer products, subscriptions, private servers, ProcessReceipt, shop design and pricing, or checking the paid random items rules. Not for non-Roblox projects or other payment systems.
---

# Robux purchases, done safely and fairly

Code to copy: `roblox-brain/modules/Purchases` (needs `modules/PlayerData`). Read its README.

## Fair design (our rule)
- Everything that affects gameplay can be earned for free. Robux saves time or adds style.
- Never sell random rewards, power free players can't reach, or better odds.
- Show the price and exactly what you get before the purchase prompt.
- Products that grant currency **scale with progress** (e.g. "20 minutes of your income", with a
  minimum), so they're never worthless. If a product can't apply (nothing to build), grant the
  equivalent value instead: a purchase is never lost.
- Don't sell prestige/rebirth skips; keep long-term goals earn-only.

## Paid random items (Roblox policy)
- Anything random bought with Robux, **directly or indirectly**, counts: eggs, crates, spins,
  gacha, and random items bought with a currency that Robux can buy. Paid luck or odds boosts
  count too. If our currency can be bought with Robux, **nothing random may cost that currency**.
- If a game really needs paid randomness, it must follow Roblox's current rules (odds shown
  before buying, regional limits). Check the live policy page first:
  https://create.roblox.com/docs/production/monetization/paid-random-items
- Free random rewards (earned by playing) are fine, as long as no paid item changes the odds.

## Developer products (buy again and again)
- `MarketplaceService.ProcessReceipt` is set **once**, in one module (`ReceiptProcessor`).
- Order: player not in the server or data not loaded → `NotProcessedYet`. PurchaseId already
  recorded → `PurchaseGranted` only if that record is saved. Otherwise grant in the data, record
  the PurchaseId in the same data, save, and only then return `PurchaseGranted`. Errors →
  `NotProcessedYet` (Roblox retries). `PlayerData.processPurchase` does exactly this.
- The grant function only changes data and never yields. Toasts and effects come after.

## Game passes (buy once)
- On join: `UserOwnsGamePassAsync` in `pcall`, retried, and saved in `data.passes` so effects
  work during the check. On `PromptGamePassPurchaseFinished` with `purchased = true`, grant at
  once. Mirror as `Pass_<key>` attributes for the UI. Hide or mark owned passes in the shop.

## Subscriptions and private servers
- At most one subscription with fixed benefits; **tiered subscriptions (Bronze/Silver/Gold) are
  not allowed**, and benefits must be the same on every platform. Check status on the server with
  `MarketplaceService:GetUserSubscriptionStatusAsync` on join and on `UserSubscriptionStatusChanged`.
- Private servers: free or a small monthly price. Detect them with `game.PrivateServerId ~= ""`.
- Rules change: check the Roblox creator docs before relying on a price limit or policy.

## Config and ids
- Every pass/product lives in `Shared/Config/Monetization.luau` with `assetId = 0` until the
  owner creates it on the Creator Dashboard. The shop hides id 0; Studio prints which ids are missing.
- Write a short `docs/MONETIZATION.md` for the owner: each item to create, its name, price,
  description, and where to paste the id.

## Prices (starting points; Roblox's automatic price tests need ~60,000 sales a month)
- **Show prices read from Roblox, never typed in code** (`MarketplaceService:GetProductInfoAsync(id,
  Enum.InfoType.GamePass / Product)`): regional pricing and Roblox Plus discounts change them per player.
- Calm words for kids ("View item", "Open shop"), real discounts only, no stacked pop-ups. More:
  `roblox-brain/platform/earning-and-retention.md` (Creator Rewards, rewarded video ads, Roblox's Shop button).
- A ladder: cheap (25-99 R$), mid (149-399), premium (449-999).
- Typical passes: 2x currency (the flagship), auto-collect, faster production, VIP, cosmetics.
- Typical products: currency packs, timed boosts (buy again = more time, with a cap), a
  server-wide boost that thanks the buyer in chat.

## Testing
- DevTools `buyProduct` (fake receipt): the same purchaseId twice must pay once.
- DevTools `setPass`: own/drop a pass without Robux.
- Studio's test purchases cost no Robux once real ids are set.

## Checklist for every new item
- [ ] Nothing random is sold, directly or through a Robux-buyable currency.
- [ ] No paid item changes random odds.
- [ ] Every paid gameplay advantage has a free path.
- [ ] Price and contents shown before the prompt.
- [ ] Granted once, never lost (fake receipt test passed).
