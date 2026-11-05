# RarityItems: boxes with rarities, a backpack and item slots

Earned boxes (a boss win, a quest, a daily reward) roll an item by rarity chances. Items go into
a backpack, and the player wears a few of them in slots for stat bonuses. The same item can be
owned (and worn) more than once: the backpack stores counts, so the save never grows. The server
rolls and checks everything.

Two kinds of slotted things in one game (items and pets)? See [SlotKit](../SlotKit/): Airplanes moved
to it on 2026-11-05, so its menus are no longer the ones named under "The UI" below.

First used in Airplanes (boss boxes, 2026-11-04). Playtested there: 400 rolls came out
48 / 31 / 15.5 / 5% for 50 / 30 / 15 / 5, 3 x +100% items gave exactly x4, and junk remote
calls (wrong types, slot 99, 1.5, NaN, unknown ids) were ignored.

## Install
1. Copy `ItemConfig.luau` to `src/shared/Config/`, `Items.luau` to `src/shared/` and
   `Backpack.luau` to `src/server/`. Needs the PlayerData, Remotes, RateLimit and DevTools
   modules.
2. Add the remotes to `Remotes.luau`: `"BoxOpened"`, `"EquipItem"`, `"UnequipItem"`,
   `"EquipBestItems"` (and `"Notify"` if the game has no message toast yet).
3. Add to `DataTemplate`: `items = {}` (type `{ [string]: number }`) and
   `equippedItems = {}` (type `{ string }`). Reconcile fills them in for old saves.
4. In `init.server.luau`: `require(script.Backpack).init()` before `PlayerData.init()`.
5. Change `ItemConfig.luau` to your items. Use your game's stat names in `Bonuses`.

## Use
```lua
-- A reward: one box.
Backpack.openBox(player)

-- The bonus: the worn items' bonuses add up per stat, then multiply everything else.
local function coinGain(data): number
	return BASE * Items.multiplier(data.equippedItems, "Coins")
end

-- Stats that depend on items (attributes, leaderstats) update after every change.
Backpack.onChanged(function(player, data)
	Stats.refresh(player)
end)
```
The client reads `player:GetAttribute("Items")` / `"EquippedItems"` with `Items.decodeOwned` /
`Items.decodeWorn`, and fires `EquipItem` (itemId), `UnequipItem` (slot) or `EquipBestItems`.
It never rolls; `BoxOpened` (itemId, worn) is the moment to show the box opening.

## The UI (Airplanes as the example)
- One menu: the slots on top (green = worn, tap to take off), the total bonus, "Wear best"
  (grey when nothing is better: compare `Items.totalScore` of worn vs `Items.best`). Below, the
  backpack: a big card per item with its rarity, picture, bonus and box chance (`Items.chance`).
  Green = worn, purple = tap to wear, grey + lock = not found yet. A "!" on the menu button
  when "Wear best" would help.
- Items can be pictures only (no 3D model): a round badge in the rarity's colour with the emoji,
  or an uploaded icon. See Airplanes' `src/client/Ui/ItemArt.luau`, `ItemsMenu.luau` and
  `BoxReveal.luau` (the box shakes with the chances under it, then bursts open).
- After a fight or a teleport, wait until the player is back before showing the box.

## Rules
- Boxes are **earned**. Never sell boxes, or anything that changes the chances, for Robux
  without the paid random items rules (`roblox-monetization`).
- Item and rarity ids are saved: never rename one. `Items.tidy` drops removed ones on load.
- Show the chances somewhere a kid can see them (on the cards and on the box).
