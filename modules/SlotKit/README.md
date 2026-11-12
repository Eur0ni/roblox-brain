# SlotKit: things you own in stacks and pick a few of, with their menu and popup

For items, pets, tools: anything where you own many, pick a few for slots, and their bonuses add up.
A game with two such kinds (Airplanes has items and pets) writes the rules, the menu and the opening
popup once. Each kind only adds its list, its words and its pictures.

| File | What it does | Goes to |
|---|---|---|
| `SlotKit.luau` | The rules, on both sides: bonuses, best, wear, tidy, the attribute format | `src/shared/` |
| `SlotMenu.luau` | The window: slots, bonus, "best" button, a card per thing | `src/client/Ui/` |
| `RevealWindow.luau` | The popup: it shakes with the chances under it, then bursts into the thing | `src/client/Ui/` |
| `UiKit.luau` | The cartoon UI style the two windows are drawn with (skip it if the game has one) | `src/client/Ui/` |

Only want one kind of thing, from boxes with rarity chances, with the server half ready? Use
[RarityItems](../RarityItems/) instead. It came first, and it doesn't share code with this one.

**Status:** taken from Airplanes on 2026-11-05 and made general: stats are a list, and the words, toast,
sound and "wait" are options. The Airplanes versions were playtested (bonuses exactly x3.4 and x13.6, junk
remote calls ignored, menus and popups clicked through). `SlotKit.luau`'s general version got a quick run of
its rules in Studio, but the general `SlotMenu`, `RevealWindow` and `UiKit` have not run in a game yet: the
first game that uses them should playtest them once and fix anything here.

## Install
1. Copy the files as in the table. They need [Remotes](../Remotes/) in `src/shared/`.
2. Make a kit in `src/shared/Pets.luau`:
   ```lua
   local kit = SlotKit.new(PetConfig.Pets, 3, PetConfig.Rarities, {
       { Field = "Coins", Emoji = "🪙", Name = "Coins" },
       { Field = "Speed", Emoji = "⚡", Name = "Speed" },
   })
   ```
   Each thing needs `Id`, `Name`, `Rarity` and a number per stat (`Coins = 0.1` is +10%). Rarities need
   `Id`, `Name` and `Color`, commonest first.
3. Add saved fields to `DataTemplate` (`pets = {}`, `equippedPets = {}`), run `kit.tidy` on load, and
   mirror them to attributes in your stats code with `kit.encodeOwned` and `kit.encodeWorn`.
4. Write the server half: remotes for equip (id), unequip (slot) and best (). Check types, ranges and rate
   (see `Backpack.luau` in RarityItems). `kit.wear(owned, picked, id)` does the slot logic.

## Use
```lua
-- The server multiplies gains by the bonus. Kinds multiply with each other.
local gain = BASE * Pets.multiplier(data.equippedPets, "Coins") * Items.multiplier(data.equippedItems, "Coins")

-- The client's menu: only words and pictures.
local menu = SlotMenu.new(parent, {
    name = "PetsMenu", title = "🐾 PETS", hint = "Open eggs! 3 pets follow you.",
    summary = "Your pets give:", listTitle = "🐾 MY PETS",
    bestText = "Best pets", bestDoneText = "Best out",
    useText = "Take out", usingText = "Out", lockedText = "Not found yet",
    emptySlotToast = "Tap a pet below!", toast = Toasts.show,
    list = PetConfig.Pets, kit = Pets,
    ownedAttribute = "Pets", pickedAttribute = "EquippedPets",
    equipRemote = "EquipPet", unequipRemote = "UnequipPet", bestRemote = "EquipBestPets",
    picture = PetArt.picture,
    cardLine = function(pet) return "🥚 Sunny Egg" end,
    lockedToast = function(pet) return `Open an egg to find the {pet.Name}!` end,
})
-- menu.toggle() on a button; menu.canImprove() for a "!" badge.

-- The popup, when the server says what was inside.
local window = RevealWindow.new(parent, {
    name = "EggHatch", title = "🥚 EGG!", closedEmoji = "🥚", picture = PetArt.picture,
    onBurst = function() Sounds.play("Open") end,
})
window.show({
    inside = pet, chances = "Common 60%   Rare 28%   Epic 10%   Legendary 2%",
    rarityName = rarity.Name, rarityColor = rarity.Color,
    name = pet.Name, bonus = Pets.bonusText(pet), where = "✅ It's following you!",
})
```
`picture` makes a picture: `(parent, size, position, anchor, zIndex) -> { frame, set(thing or nil) }`. The
examples are in Airplanes: `src/client/Ui/ItemArt.luau` (a round badge with an emoji) and `PetArt.luau` (the
same badge with the real 3D model in a ViewportFrame, so new models show up in the menus by themselves).

## Rules
- Ids are saved: never rename one. `kit.tidy` drops removed ones on load.
- The menus must not give away what's inside before it bursts: [reveal-spoilers](../../lessons/reveal-spoilers.md).
- Selling a random thing for Robux brings Roblox's paid random items rules (`roblox-monetization`). So does
  selling the currency that buys it.
