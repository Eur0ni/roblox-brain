# UI and UX rulebook (every game)

Read this before drawing or building any HUD, menu, button or icon. It is what good game UI does, taken from
Roblox's own guide, Xbox's accessibility rules, touch research, game-UI tutorials and our own mistakes. Each rule says
why. The last part is the "AI slop" check: run it before showing any UI to Jakub.

Written 2026-11-25 after the Snow Day Shovelers HUD came out tidy but generic ("still like AI slop"). Lessons that go
deeper: [kid-clear-ui](../lessons/kid-clear-ui.md), [phone-layout-and-preview](../lessons/phone-layout-and-preview.md),
[measure-ui-overlaps-in-code](../lessons/measure-ui-overlaps-in-code.md), [figma-to-roblox-ui](../lessons/figma-to-roblox-ui.md),
[icons-and-thumbnails-taste](../lessons/icons-and-thumbnails-taste.md), [juice-a-repeated-action](../lessons/juice-a-repeated-action.md).

## 1. Process: decide before you draw
1. **Rank everything.** For each screen ask Roblox's questions: what is the player doing now, what must they know,
   what can they choose, how often? Give every element a number 1..n. Only #1 and #2 get the big size and the loud
   colour (Roblox "Prioritization"; an art director's HUD rule: build the top items first, then the rest around them).
2. **Show only what's useful now.** Contextual UI: hints before the first action only, a boost timer only while it runs,
   a button only once its feature exists (Roblox: Super Striker League swaps its buttons with the ball).
3. **Pick a material from the game's world.** Ask like a product designer: what is this button made of, and why?
   (Construct's mobile-button tutorial). Candy plastic, wood, ice, paper, metal. The UI should look like it belongs
   to this game and no other. Generic pills are the #1 sign of a template.
4. **Write a small style guide first** (Roblox: "document it in a Style Guide"): 1 font, 3 text sizes, 1 outline weight
   and colour, 1 corner family, 1 depth recipe, a palette split 70 / 20 / 10 (base / support / accent).
5. **Components with states.** Every button: normal, pressed, locked (grey + lock), new (a short bounce, never a
   badge that stays). Every counter: idle and "just changed".
6. **Mock it up, then check it on the real sizes** (844×390 phone, 667×315 small phone, 1280×720 PC, 1920×1080 TV)
   and against section 8 before showing anyone.

## 2. Hierarchy and attention
- **One focal point per screen.** The main action is the biggest, brightest thing; the rest steps down clearly
  (each step at least 1.25× in size, or a quieter colour).
- **Attention tools, in moderation** (Roblox "Attention"): colour (bright = important, muted = less), size, empty space
  around it, grouping, movement. Only one thing moves at a time, and only when the player should act on it now.
- **Group by closeness.** Space between groups is at least 2× the space inside a group. Line up edges; equal padding
  inside containers; text and icons centred in their boxes (DevForum simulator-UI reviews).
- **The middle of the screen belongs to the game.** HUD lives at the edges (Unity UI/UX basics).

## 3. Readability
- **Contrast:** text at least 4.5:1 against what's behind it, big text 3:1 (Xbox XAG 102). On a 3D world the background
  changes all the time, so text always gets an outline or sits on a solid plate. Never a see-through grey plate
  behind important text: it goes muddy.
- **Size:** TV/console text at least 26 px at 1080p (XAG 101); on phones nothing under ~14 points; numbers players
  watch are the biggest text on the HUD.
- **Few words.** Kids: a picture first, 1-3 words second. Big numbers shortened (1.2K, 3.4M).
- **Fonts:** one display font for everything (FredokaOne, LuckiestGuy, Bangers...), white with a dark outline for
  labels; dark text on light plates. Roblox can't load custom fonts.

## 4. Touch, PC and console
- **Tap targets at least 1 cm × 1 cm** (about 44-64 points on a phone), with a gap between them; crowding causes
  wrong taps (NN/g, Parhi/Karlson/Bederson study). The main action button is bigger (1.5-2 cm).
- **Sideways phones are held with two thumbs:** the main action sits near the right thumb, above Roblox's jump; the
  bottom corners stay free for the thumbstick and jump; the middle stays clear
  ([phone-layout-and-preview](../lessons/phone-layout-and-preview.md), `modules/DeviceLayout`).
- **Console:** everything inside the TV safe area, reachable with the gamepad, with the button's glyph shown next to it.

## 5. Visual language and consistency
- **Use the conventions players know** (Roblox "Conventions"): a red square X top right closes; grey + lock = locked;
  green = go / active / buy; purple = available to choose; a price in red = can't afford; the "E" prompt.
- **Same thing, same look, everywhere:** the coin is always the same gold coin, in the HUD, shop, pop-ups and signs.
  A stat's colour is used in its icon, its bar and its text (Roblox: Arcane Odyssey's green health).
- **Colour means something.** Never one random colour per button. Same-level buttons share one base; the icon
  carries the identity; the accent colour is saved for the one thing to press.
- **Buttons look pressable:** a container plus depth: a lighter top, a darker lip underneath, one outline
  (Roblox "Buttons": highlights or shadows suggest 3D depth). Pressed: the face sinks into the lip.
- **Depth recipe, one for the whole game:** the lip/shadow is a darker shade of the element's own colour (not grey),
  always the same offset, below.
- **Corners:** outer radius = inner radius + padding, so nested corners look right.
- **One icon style:** filled shapes, 2-3 tones of shading, light from the top left, the same outline weight as the UI.
  Mixing thin line icons with chunky UI looks like clip art. Icons may stick out of their frame a little: it looks alive.

## 6. Feedback (every input answers at once)
- Every tap: a visual (the button squashes to ~0.92 and back) and a sound, in the same frame (Unity; Roblox "Feedback").
- Every value change: the counter pops, a "+n" flies from where it was earned toward the counter, bars tween, never jump.
- Every refusal says why: can't afford → the price flashes red and the button shakes. Never a silent no.
- Progress is always visible: goals and levels have bars.

## 7. Motion
- Each menu its own opening animation, agreed in words first (Jakub's rule). Pops 0.15-0.3 s with a small overshoot;
  never block input longer than 0.3 s. Idle motion only on the one thing to do now.

## 8. The "AI slop" check (fix every yes before showing)
1. Is everything about the same size, with no clear #1? → rank (1.1) and resize.
2. Is every element the same shape (pills everywhere)? → give each kind its own shape from the chosen material.
3. Does each button have its own random colour? → one base for siblings, colour only where it means something.
4. Are the icons thin, flat or in another style than the UI? → filled, shaded, same outline, same light.
5. Is it all flat colour with no material, or every effect at once? → one depth recipe, used everywhere.
6. Is there a see-through grey plate behind text? → solid plate or outlined text.
7. Uneven padding, misaligned edges, text touching borders? → measure and line up.
8. Words where a picture works, or a picture nobody can read? → picture + 1-3 words.
9. Decoration that means nothing (gradients, glows for their own sake)? → remove.
10. Could this UI belong to any other game? → bring in the game's world (its material, shapes, a detail like snow
    on top or a wooden sign).
11. Never seen at 667×315 and on a TV? → check both.

## Sources
- Roblox: [UI and UX design](https://create.roblox.com/docs/production/game-design/ui-ux-design)
- Xbox Accessibility Guidelines: [101 Text display](https://learn.microsoft.com/en-us/gaming/accessibility/xbox-accessibility-guidelines/101), [102 Contrast](https://learn.microsoft.com/en-us/gaming/accessibility/xbox-accessibility-guidelines/102)
- NN/g: [Touch target size](https://www.nngroup.com/articles/touch-target-size/)
- Unity: [Video game UX and UI basics](https://unity.com/blog/video-game-ui-ux-basics)
- Construct: [Professional-looking mobile game buttons](https://www.construct.net/en/tutorials/design-professional-looking-911)
- thoughtbot: [How to make really nice buttons](https://thoughtbot.com/blog/how-to-make-really-nice-buttons)
- DevForum: [Simulator UI tutorial](https://devforum.roblox.com/t/how-to-make-ui-styled-for-simulator-detailed-tutorial/2895762), [The Ultimate UI Design Guide](https://devforum.roblox.com/t/the-ultimate-ui-design-guide/1236916), [First simulator UI, tips](https://devforum.roblox.com/t/first-simulator-ui-design-any-tips/3166846)
- UX Collective: [7 beginner mistakes with your game's HUD](https://bootcamp.uxdesign.cc/7-obvious-beginner-mistakes-with-your-games-hud-from-a-ui-ux-art-director-d852e255184a)
