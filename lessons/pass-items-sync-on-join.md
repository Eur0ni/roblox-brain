# A thing that comes with a game pass: give it on every join, not only at the purchase

**What happened:** Airplanes, 2026-11-16. Jakub published and had no Robux planes in the live game. Roblox said his
account owned all four plane passes, and the game knew it (`data.passes` was true), but the planes were not in his
saved plane list. The plane was only added at the moment of the purchase (`PassService.onGranted`) or when tapped in
the shop. So three roads led to "paid, but no plane":
- the pass was bought on Roblox's website, not in the game;
- the player left, or the server closed, before `PromptGamePassPurchaseFinished` fired;
- a dev reset wiped the saved list.

**Fix:** one function that makes the saved thing follow the pass **both ways**, run on every join (after the save
loads) and whenever the pass's state changes: pass owned = the thing is owned; Roblox says the pass is gone (a refund)
= the thing goes. Airplanes: `PlaneShop.syncRobuxPlanes`.

**How we found it without the live data:** in Studio's Edit mode,
`MarketplaceService:UserOwnsGamePassAsync(userId, passId)` asks Roblox what an account really owns. Then a playtest
and `getData` showed passes true and the plane list empty.

**Good to know:**
- A pass's own effect read straight from the pass (`PassService.owns`) has no such hole. Only things copied into the
  save do.
- Developer products are safe by design: Roblox sends the receipt again until `ProcessReceipt` says it is saved.
- A pass given with a dev command is not real: the next join asks Roblox and takes it away again.
- Studio and the live game have separate saves, and an unpublished local copy saves nothing. "I had it in Studio"
  says nothing about the live game.

**Rule:** anything a player gets for a game pass is worked out from the pass on every join. Test it with a fresh
save on an account that already owns the pass.
