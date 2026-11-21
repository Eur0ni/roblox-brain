# Count every Robux prompt from the server, without touching the purchase code

**What happened:** Airplanes, 2026-11-21. "The Robux Egg prompt was shown to 1 player" was our only Robux number: the
one funnel step fired when Buy was pressed in one egg's window. The AUTO brick, the Store, Skip Rebirth and the slot
passes opened their prompts from LocalScripts and were counted nowhere, so "0 payers" said nothing about why.

**Fix:** the server hears when ANY purchase prompt closes, also ones a LocalScript opened:
`MarketplaceService.PromptGamePassPurchaseFinished(player, passId, purchased)` (on the server `purchased` is Roblox's
final answer) and `PromptProductPurchaseFinished(userId, productId, isPurchased)` (never use it to grant: only the
receipt proves a product purchase). A closed prompt was shown, so log a recurring funnel step 1 "Prompt shown" (the
item's key in a custom field) there, and step 2 "Bought" from the pass answer or the granted receipt. A product's
receipt usually comes before its prompt closes (the player still presses OK): keep the first one a few minutes and let
the second join its session. Separately, log "offer seen" (the Store opened, the offer button on screen) once per
visit from a fixed list the server checks.

**Also:** an offer drawn grey with a lock reads as "locked", not "for sale" (`kid-clear-ui`): purple with its price.

**Free trials (from 2026-12-02):** when a player starts a pass trial, `PromptGamePassPurchaseFinished` also fires
with `purchased = true`. If any pass has a trial switched on, log "Bought" only when
`MarketplaceService:GetPassOwnershipAsync(player, passId).Owned` is true (`pass-free-trials-need-live-checks`).

Related: `onboarding-funnel-counts-later-steps`, `modules/Analytics`, `platform/offers-and-starter-packs.md`.
