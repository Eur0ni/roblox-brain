# Gemini prompt: a "GFX action" thumbnail

A reusable prompt for an image AI (Gemini) that makes a cinematic action thumbnail: an avatar throwing (or using) the
game's main item at a boss, landmark or world. It is **one type** of thumbnail; mix it with the cartoon ones
([thumbnails-cartoon-not-renders](../lessons/thumbnails-cartoon-not-renders.md)) and number ones ("1 WIN / 999M
WINS"), and test them against each other (below). Roblox's own thumbnail rules (16:9, 1920x1080, under 3 MB, bottom
clear, personalization): [platform/discovery-and-launch.md](../platform/discovery-and-launch.md), section 3.

First written for Airplanes (Zrzy69, 2026-11-18). The wording is Gemini's own; the two parts marked NEW were added
after the first tries: a small or smeared plane, and an AI-invented boss or world that didn't match the game.

## 1. The template

Fill the three [SLOTS]. Keep the rest word for word.

> A cinematic, high-action 3D Roblox GFX thumbnail in a polished, vibrant blocky voxel aesthetic. In the foreground on
> the left, a classic Roblox Bacon Hair character in a dynamic, wide-legged throwing stance is mid-follow-through,
> having just launched a **[PLANE DESCRIPTION]** toward the center-right. (NEW) The plane is large, bright and clearly
> readable, the second most important thing in the image. No heavy swirling magic trails, only subtle crisp
> wind-speed lines behind the plane. The plane is flying straight toward **[MAIN FOCAL POINT / BOSS / LANDMARK]**. The
> setting is **[WORLD ENVIRONMENT]**. (NEW) Match the attached reference images exactly for the plane, the boss or
> landmark, and the world. Shot from a dramatic low-angle perspective with cinematic depth of field, volumetric fog,
> rich rim lighting, high contrast, and vibrant, saturated colors. No text, no UI overlays, 16:9 aspect ratio.

In another game, "plane" is that game's thrown or used item (the pet, the weapon, the ball): change the word and keep
the two NEW sentences about it.

## 2. Ready-made fills (Airplanes)

Describe the plane from its own render (`art/planes/<id>.png`): its colours, shape and one special detail. Use a
**different plane in every thumbnail** (the lesson's rule).

**A. The lava gorilla boss**
- PLANE DESCRIPTION: `[plane], a chunky blocky paper plane in [its colours] with [its special detail]`
- MAIN FOCAL POINT: `a gigantic gorilla made of dark volcanic rock with glowing orange lava cracks and flames on its
  shoulders, roaring and raising both fists, its glowing chest weak spot the brightest point in the picture`
- WORLD ENVIRONMENT: `a round brick boss arena on top of a volcano at sunset, red and orange sky, lava pools and
  floating embers around the arena edge`
- Attach: the plane's render, an in-game screenshot of the Fire Gorilla in its arena (from the DEV menu's boss
  fight), our best thumbnail.

**B. The dragon skull gate**
- PLANE DESCRIPTION: as above, a plane that stands out against teal fog (warm colours, gold, red)
- MAIN FOCAL POINT: `a giant dinosaur skull built into the lane as a gate, its huge jaws open wide, the plane about
  to fly in through its mouth, rib bones arching beyond it`
- WORLD ENVIRONMENT: `a misty valley in thick teal fog, glowing orange paper lanterns on wooden posts along a long
  straight lane, dark rock walls fading into the mist`
- Attach: the plane, a screenshot of Dragon's Spine's skull gate from the lane in World 3 (the fog on), our best
  thumbnail.

**C. The long lane of gates (World 1)**
- PLANE DESCRIPTION: as above
- MAIN FOCAL POINT: `a long straight lane of eight colourful arched gates one behind the other, each gate in a
  different theme (garden, town, city, harbour, desert, snowy peaks, clouds, outer space), shrinking into the
  distance`
- WORLD ENVIRONMENT: `a bright sunny brick world under a blue sky with fluffy clouds and hot air balloons, the lane
  made of studded toy bricks`
- Attach: the plane, a screenshot down the World 1 lane from the throw area, our best thumbnail.

## 3. How to use it

1. **Attach three pictures:** a render of the plane, an in-game screenshot of the world or the boss, and our best
   thumbnail so far as the style reference. Without them the AI invents its own boss and world.
2. **Check it at phone size** (about 250 px wide, the size on Home): the avatar, the plane and the boss must still
   read; nothing important at the bottom (the player count covers it).
3. **Check it against the game:** the boss and the world must really look like that in the game. No made-up
   things, numbers or scenes a player can't find (the lesson's rule), and the game's own rules hold in thumbnails
   too: no crowns, nothing scary or gory for kids.
4. Redo the avatar by asking the AI again rather than painting it ourselves (our own copies of the bacon hair never
   looked right).

## 3b. What came out (Airplanes, 2026-11-18)

The first two Zrzy69 made with this prompt and Gemini (full size in Airplanes `References/Thumbnail_Kong.jpg` and
`Thumbnail_W3.jpg`; copies here at 1280 px).

**Fill A, the Fire Gorilla:** [airplanes-fire-gorilla.jpg](thumbnail-gfx-examples/airplanes-fire-gorilla.jpg)

![Fire Gorilla GFX thumbnail](thumbnail-gfx-examples/airplanes-fire-gorilla.jpg)

- Works: a huge, angry boss filling the right half, dark rock with lava cracks like the game's Fire Gorilla; the
  bacon hair from behind mid-throw; one strong colour (orange); it reads at phone size.
- Fix next time: Gemini still drew a **big swirling golden trail** from the hand to the plane, which the NEW line
  forbids; say it twice, or ask for "no trail at all, only three thin straight speed lines". The plane is the
  starter plane, white and fairly small against the bright sky.

**Fill B, the dragon skull gate:** [airplanes-skull-gate.jpg](thumbnail-gfx-examples/airplanes-skull-gate.jpg)

![Skull gate GFX thumbnail](thumbnail-gfx-examples/airplanes-skull-gate.jpg)

- Works: the game's own skull gate (horns, glowing violet eyes, violet round the mouth, built into the lane), the
  teal fog, lanterns along a brick lane, a full moon (Moonlit Marsh); the bacon hair big in the front; only a thin
  speed line behind the plane, as asked.
- Fix next time: the **nested neon square tunnel** inside the mouth is made up (in the game the mouth opens onto the
  dinosaur's rib cage); a player won't find it, so ask for "the open jaws showing the rib cage inside" or retouch it.

**Both:** the same white starter plane twice. Use a different, more striking plane in each (its render attached), so
the set shows the planes too (the lesson's rule). Both keep the bottom fairly busy: check the player count doesn't
cover the avatar's feet.

## 4. Testing thumbnails

- Keep **2-5 thumbnails** active with thumbnail personalization on.
- Wait **about 7 days** between changes, so each has enough plays to compare.
- **Always keep the current winner** in the next test; replace the weakest one.
- **Mix types**, so the test tells something: action GFX (this prompt), cartoon, and numbers ("1 WIN / 999M WINS").
- Read the results in the Creator Dashboard's Thumbnail Performance view (qualified play-through).
