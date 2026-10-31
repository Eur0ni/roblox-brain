# Model library

Models we vetted (scanned, scripts stripped) and liked. Check here before searching the Creator
Store. **Style** tags: `spooky-real` (spooky, slightly realistic: the HauntedHouseBLOX look),
`cute` (rounded, friendly), `blocky` (low-poly / part-built), `own` (we made it).

Where to get it:
- **Id**: insert from the Creator Store by id, then scan it again anyway (uploads can change).
- **rbxm**: already vetted, prepared (faces -Z, bottom pivot, `Height` attribute) inside
  [props/HauntedHouseBLOX-Props.rbxm](props/HauntedHouseBLOX-Props.rbxm). In Studio: right-click
  ServerStorage → Insert from File, then copy the props you need into the new game's library.

## Creatures and characters

| Name | Id | What | Style | Notes |
|---|---|---|---|---|
| RavenPerched | 14856164820 | American Crow (yiypoo1024): realistic rigged crow, wings folded | spooky-real | Head can turn; perches on rails and fences |
| RavenFlying | 15472286840 | Flying Hooded Crow (yiypoo1024): shoulder-jointed wings | spooky-real | Hood recoloured black; wings flap from shoulder and wrist |
| RatRealistic | 6219293844 | Realistic rat (FallenXVI) | spooky-real | Good for scurry effects |
| WolfSpider | 71102928811983 | Wolf Spider Rig: skinned mesh, 56 bones | spooky-real | Legs can crawl (bones) |
| CrackedDoll | 105514673549185 | Creepy old doll, cracked porcelain, one glowing green eye | spooky-real | "Doll that watches you" |
| GhostBride | 131589700524692 | Banshee: long-haired ghost woman | spooky-real | Same artist as the doll |
| PlagueDoctor | 4755398681 | The Plague Doctor: beak mask, hat, long coat | spooky-real | |
| WerewolfHunched | 107113755734876 | Werewolf, one furry mesh, glowing claws | spooky-real | One piece: can't move limbs |
| VampireBat | rbxm | Generated body + one wing used twice, hinged at the shoulders | spooky-real | Wings flap (see lessons/one-piece-meshes-cant-animate) |
| Werewolf, Mummy, Zombie, Ghoul, Witch, WitchTwo, BlackCat, Rat, Spider | rbxm | Store creature rigs | spooky-real | Rigs keep Humanoids so clothing shows |
| Skeleton, SkullPile, GhostSheet, LittleGhost | rbxm | Skeleton, bones, sheet ghost, small cute ghost | mixed | LittleGhost is `cute` |
| BoneDragon, DemonStatue, Gargoyle | rbxm | Big statues | spooky-real | Fantasy only |

## Furniture and room props

| Name | Id | What | Style | Notes |
|---|---|---|---|---|
| TeslaCoil | 8521668028 | Copper coil, rings, toroid top | spooky-real | Mad lab |
| HangingCage | 1387947732 | Rusty cage on a chain (Incredirocks) | spooky-real | |
| AbandonedCrib | 136624355803270 | Dark rusty metal crib | spooky-real | |
| RockingHorseOld | 3072998925 | Realistic rocking horse with saddle | spooky-real | |
| Nightstand | 100016919601848 | Small dark drawer, curved legs (Unlimitens) | spooky-real | |
| DustyRug | 278953506 | Persian rug, decal tinted grey | spooky-real | |
| MusicBox | 3602728073 | Ballerina music box | spooky-real | |
| JarShelf | 12395782866 | Wooden cabinet of glass jars | spooky-real | Witch / lab |
| IronCandelabra | 81809842914211 | Wrought-iron floor candelabra, PBR | spooky-real | |
| RockingChair | 3107259008 | Rocking chair | spooky-real | Its Seat was removed |
| CanopyBed, Wardrobe, Vanity | rbxm | Generated: purple velvet canopy bed, wardrobe with door ajar, oval-mirror vanity | spooky-real | |
| Coffin, Chest, ArmChair, Chaise, GrandfatherClock, Fireplace, Globe, PotionShelf | rbxm | Store furniture | spooky-real | |
| Candles, Candelabra, CandleChandelier, SkullLantern | rbxm | Lights | spooky-real | Real candle models, not floating parts |
| Cauldron, CauldronSmall | rbxm | Cauldrons | spooky-real | |

## Outdoor

| Name | Id | What | Style | Notes |
|---|---|---|---|---|
| Pumpkin, PumpkinStack, JackOLantern | rbxm | Pumpkins | spooky-real | |
| TreeDead, TreeTwisted | rbxm | Dead trees | spooky-real | |
| StreetLamp, Fountain, BronzeBell | rbxm | Town square | spooky-real | |
| Scarecrow, ScarecrowWitch | rbxm | Scarecrows | spooky-real | ScarecrowWitch is generated, so two never stand together |
| ZombieHand | rbxm | Hand out of the ground | spooky-real | |

## Our own models (`own`)

Made by the owner, kept as .glb in HauntedHouseBLOX `assets/models/`, slimmed with
`tools/slim-glb` and painted after import. In the rbxm.

| Name | What |
|---|---|
| IronFence | 12-stud wrought-iron fence section with skull, bat and spider; left post only so copies tile |
| GargoyleStatue | Gargoyle statue |
| GroundBreakers | Skeleton digging out of the ground (arms sway, jaw gnashes) |
| GhostPet | Hooded little ghost with bony hands, cool glow |
| BroomMount | Gnarled broom with light and dark straw and red twine |
| FortuneTeller | "Vesna": fortune teller cabinet with a lit sign and crystal ball |

## Adding a model
Use the `roblox-model-hunting` skill. Add a row with the id, the creator, what it is, its style
and anything special (rigged? one piece? needs recolouring?). Ask the owner before writing here.
