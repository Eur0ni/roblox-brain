# Pass free trials: nothing permanent from "owns the pass"

**What happened:** 2026-11-22, reading Roblox's pass page for Airplanes' offers. From **2026-12-02** a game pass can
have a **free trial**: a player presses "Try" in Roblox's Shop and has the pass for one game session; before the
session ends the button becomes "Buy". A trial runs only for a pass that has it switched on (Creator Hub →
Monetization → Shop → Free Trials; new passes start with it off). Nothing broke for us: this was found before any
trial was on. But our pass code (`modules/Purchases/PassService`, and Airplanes' copy) was written for "owned once =
owned for ever", and a trial breaks that.

**What a trial looks like to the code:**
- `MarketplaceService:UserOwnsGamePassAsync` returns **true** during the trial, and false again after it. No event
  fires when it ends.
- `PromptGamePassPurchaseFinished` fires with `purchased = true` **when the trial starts** (client and server).
- Only `MarketplaceService:GetPassOwnershipAsync(player, passId)` tells them apart: `Owned` (really bought), `Active`
  (has it now, bought or on trial), `StartTime` and `EndTime` during a trial. The server can ask about any player.
- In a Studio playtest a trial lasts one hour, so the start, the trial and its end can be tested.

**What would go wrong with our code if a trial were switched on:**
1. Every "granted" callback runs at the trial's start. Anything it **saves** stays for ever: an item put in the
   inventory, currency, an unlock, a bonus "for buying".
2. `data.passes[key] = true` is saved. Our join check sets it again from Roblox on the next visit, so the pass itself
   goes away, but only then (a trial ends with the session, so that is in time).
3. The analytics count a purchase that wasn't one ("Bought" from `PromptGamePassPurchaseFinished`).
4. A gift is refused: "they already have it".

**Before switching a trial on for a pass:**
- What the pass gives is worked out while playing from "has it now" (a multiplier, a button, a slot), never written
  into the save as a thing of its own. Something the player keeps and uses up (currency) is a developer product.
- One-time bonuses, the "Bought" analytics step and a thank-you message wait for `Owned`.
- A gift or a refusal "already owned" asks `Owned`, not "has it now".
- Things that only fit with the pass (a 4th slot's pet, a pass plane in the hand) are tidied when the pass is gone, on
  join. Ours already are (`pass-items-sync-on-join`).
- Test in Studio: start a trial, play, let it end, rejoin: nothing of the pass is left, and nothing was logged as bought.

**Which pass to try it on:** one whose worth is felt in one session and missed afterwards (Auto Throw, a x2). Not a
pass that hands over something permanent.

**The rule:** a pass is something a player **has now**, checked with Roblox each time it matters. "Bought" is a
different question with its own answer (`Owned`). Never save what a pass gives.

Related: `pass-items-sync-on-join`, `gifting-a-game-pass` (a given pass has its own record), `count-every-robux-prompt`,
`platform/offers-and-starter-packs.md`.
