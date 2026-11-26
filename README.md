# roblox-brain

Everything we learned making Roblox games, so each new game starts smarter. Claude reads this
file at the start of every new game. New computer? Read [TUTORIAL.md](TUTORIAL.md) (once).
How to start a game, keep working, and save to the brain: [GUIDE.md](GUIDE.md).

## Find things fast

| I need... | Look in |
|---|---|
| The rules Claude follows in every Roblox game | [rules/CLAUDE.md](rules/CLAUDE.md) (installed to `RobloxGames/CLAUDE.md`) |
| A mistake we already made (and the fix) | [lessons/README.md](lessons/README.md) |
| How to design any HUD, menu, button or icon (rules with sources, and the "AI slop" check) | [ui/README.md](ui/README.md) |
| What Roblox itself teaches: analytics and funnels, how Home recommends games, the Kids/Select gate, thumbnails, ads, Creator Rewards, invites, live ops | [platform/README.md](platform/README.md) |
| Ready code: saving, purchases, plots, dev commands, remotes, rate limit, props, model effects, analytics, leaderboards | [modules/README.md](modules/README.md) |
| A model, sound or image id | [assets/models.md](assets/models.md), [assets/sounds.md](assets/sounds.md) |
| Models never to use | [assets/blocked.md](assets/blocked.md) |
| Vetted props, ready to insert | [assets/props/](assets/props/) (`.rbxm`, see [assets/README.md](assets/README.md)) |
| What works in a genre, and which genres and game types to build now (late 2026) | [genres/README.md](genres/README.md) (tycoon, simulator, what to build late 2026) |
| Why a launch did or didn't work, and the launch checklist that came out of it | [postmortems/README.md](postmortems/README.md) |
| A rival game's public numbers: players, visits, favourites, passes and prices, group size, and its badges as a funnel (PowerShell) | [tools/rival-stats](tools/rival-stats/) |
| Animations and cutscenes, Blender to Roblox: which route, how to make motion look good, the Blender 5 script API, FBX export, import and playing, when it won't play | [animation/README.md](animation/README.md) |
| Animating in Blender from a script: loop check, a contact sheet to look at, Roblox's FBX settings, cameras and props as a Luau table | [tools/blender-anim](tools/blender-anim/) |
| Starter files for a new game | [templates/](templates/) (project, game CLAUDE.md, DESIGN.md) |
| A Gemini prompt for a cinematic "GFX action" thumbnail, with fills and how to test thumbnails | [templates/thumbnail-gfx-prompt.md](templates/thumbnail-gfx-prompt.md) |
| Slimming our own .glb models | [tools/slim-glb](tools/slim-glb/) |
| Brick .glb models into Studio with their colours (keeps the studs, PowerShell) | [tools/prep-glb](tools/prep-glb/) |
| Toy-brick models from a Blender script | [tools/blender-brickkit](tools/blender-brickkit/) |
| Stylised low-poly trees from a Blender script (twisted trunks, shingled leaf puffs, particle markers) | [tools/blender-lowpoly-trees](tools/blender-lowpoly-trees/) |
| Toy-brick meshes without Blender (PowerShell, voxels → .obj) | [tools/voxels-to-obj](tools/voxels-to-obj/) |
| Merging `main` into a branch while `rojo serve` runs (PowerShell) | [tools/catch-up-main](tools/catch-up-main/) |
| Cutting the grey or white background off UI pictures (screenshots of a framed card), PowerShell | [tools/cut-card](tools/cut-card/) |
| Pressing Studio's own buttons when the person is away (Rojo's Connect): a screen picture and a click, PowerShell; a burst of timed pictures for moments shorter than a capture (`burst.ps1`); and a HUD overlap check to run in a playtest | [tools/desk-click](tools/desk-click/) |
| The Claude skills (master copies) | [skills/](skills/) |

## The skills (Roblox only)
- **roblox-new-project**: "We're making a new Roblox game..." → questions, setup, research,
  design, GitHub, then stop for approval.
- **roblox-model-hunting**: find, compare, scan and record Creator Store models.
- **roblox-monetization**: passes, products, safe ProcessReceipt, paid random items rules.
- **roblox-polish-pass**: facing, floating, collisions, duplicates, lighting, walkability.
- **roblox-playtest**: playtesting through the Studio MCP with DevTools.
- **roblox-animation**: animations and cutscenes made in Blender: the route, the craft, the checks, export, import.

## Install and update
`powershell -ExecutionPolicy Bypass -File .\install.ps1` copies the skills to
`$HOME\.claude\skills` and the rules to the RobloxGames folder. Run it again after every
`git pull`.

## How it grows
At the end of every big task or project, Claude suggests new lessons, modules, models and
skill fixes, and asks before writing. Changes go on a branch with a pull request, like game code.

## Games so far
- **HauntedHouseBLOX** ("Haunt Lot Tycoon"): a 12-player Halloween haunted house tycoon. Source of
  every lesson, module and model here. (Lives outside RobloxGames, in its own folder.)
- **Airplanes** ("+1 Paper Planes"): a paper plane throwing simulator with bosses and worlds (2026-11), public
  2026-11-20. Most of the simulator notes, the platform notes, and the launch postmortem
  [postmortems/plus-one-paper-planes](postmortems/plus-one-paper-planes/) come from it.
- **Tidewright**: a turn-based harbor strategy game for 15+ and adults (2026-11), everyone moves at once, AI captains fill
  empty seats. Phase 1 (a whole match against AI) built and tested 2026-11-26.
