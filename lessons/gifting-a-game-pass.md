# Gifting a game pass item to another player

**What happened:** Airplanes, 2026-11-16. Jakub: "we wanna add gifting so I can give like a plane to my friend". The
Robux planes and Auto Throw are game passes, and Roblox has no way to buy a game pass for somebody else.

**Ask first who may give.** The same evening Jakub said "i only want the gift to be owner thing": he meant a tool
for the owners (give a friend a plane for free), not a Robux feature for every player. The Robux version below was
built, tested with made-up receipts and taken out again. "Gifting" can mean either: ask "for every player, with
Robux, or only for you?" before building. What Airplanes has now: an owner picks a player in the server and an item
in a window opened from the DEV menu's ADMIN tab; the server checks the owner; points 3, 4 and 5 below still hold.
The Robux flow (points 1, 2, 6) was never run with a real purchase.

**How the Robux version was built** (Airplanes, commit `ad349e2`; now `src/server/Gifting.luau` is the owners' tool):

1. **One developer product per giftable pass** (`gift_<pass key>`, the pass's price). A product can be bought again
   and again, a pass can't, so the gift has to be a product.
2. **The receipt never touches the friend's save.** `ProcessReceipt` belongs to the buyer: its grant puts one **spare
   gift** into the buyer's own data, in the same save as the PurchaseId (`PlayerData.processPurchase`). Only after
   that save is the spare handed over. So the friend leaving, a crash, or the friend getting the item some other way
   can't lose a paid gift: the spare waits in the buyer's menu and sending it costs nothing.
3. **A gifted pass lives in the recipient's save** (`data.gifts[passKey] = giver's UserId`). The join check with
   `UserOwnsGamePassAsync` would switch it off again ("Roblox says you don't own it"), so the check keeps a pass that
   is in `data.gifts`. The same trap hit the owners' free Auto Throw the same day: **any pass given by the game, not
   bought, needs its own record that the Roblox check respects.**
4. **Give it like a purchase:** the gift calls the same "granted" callbacks as a bought pass, so the plane is handed
   over and equipped, Auto Throw switches on, with no second code path.
5. **Same server only.** The buyer picks from the player list; the client sends only the friend's UserId and the pass
   key. No offline gifts, so no writing into a save that isn't loaded.
6. Handing over changes two saves at once: save both right then, not at the next autosave.
7. The owners give for free (a config switch); the server checks the UserId.

**Rules that go with it:** never gift random things (eggs: paid random items), currency, or boosts that stack. Show the
price before the prompt. Ask the friend's name back before spending ("Tap again!"): Roblox's own prompt names the
product, not who gets it. Our own caution: a buyer whose `PolicyService` says `IsPaidItemTradingAllowed` is false
can't buy gifts.

**Testing alone:** in Studio the menu lists yourself and the server lets you give to yourself (`RunService:IsStudio()`
on both sides, never in a live server). Dev commands: a made-up receipt (`giftBuy`), `giftSend`, `giftState`,
`giftClear`, and `setPass key false` to drop a pass you really own. Two players and a real purchase still need a
real test.

**Making the products:** they are free to create but can never be deleted. Leave their ids at 0 ("Coming soon") and
ask the owner before creating them.
