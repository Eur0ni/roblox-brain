---
name: roblox-new-project
description: Roblox projects only. Use when the user says they want to make or start a new Roblox game (e.g. "We're making a new Roblox game...", "let's start a new Roblox game"). Asks about the idea, checks the roblox-brain folder, sets up the game folder with Rokit + Rojo + Git, researches the genre, writes docs/DESIGN.md with a phased roadmap, and stops for approval before building. Not for non-Roblox projects.
---

# Start a new Roblox game

Talk to the user simply: short sentences, everyday words. Work through the steps in order and
don't build any gameplay before step i.

**Find the folders first.** The RobloxGames folder is the one that contains `roblox-brain`. Look
in this order: the current folder or its parents, `$HOME/Documents/RobloxGames`,
`$HOME/OneDrive/Documents/RobloxGames`. Call it `RG` below; the brain is `RG/roblox-brain`. If
there is no brain, say so and point to `TUTORIAL.md` in the roblox-brain repo.

## a) Ask about the idea
Use the AskUserQuestion tool (one call, up to 4 questions, offer sensible options) for whatever
the user hasn't said yet:
- **Genre** (tycoon, obby, simulator, horror, roleplay, fighting, ...).
- **Vibe / theme** (spooky, cute, sci-fi, realistic, ...).
- **Players per server** (e.g. 6, 12, 20).
- **Monetization** (fair: passes + products, everything earnable free / cosmetics only / none yet).
Then ask, if still unknown: a working name, and whether they work alone or with their friend.

## b) Check the brain
Read `RG/roblox-brain/README.md`, then the files it points to that fit:
- `genres/<genre>.md` if it exists.
- `lessons/README.md` (titles), and every lesson that matters for this genre.
- `postmortems/README.md`: how our earlier launches went; keep its launch checklist in the roadmap.
- `modules/README.md`: pick the modules this game needs.
- `assets/models.md`: models whose style fits the vibe.
Tell the user in 3-5 short bullets what you found and will reuse.

## c) Create the game folder
1. Folder name: the working name in PascalCase, no spaces (e.g. `RobotRanchTycoon`), inside `RG`.
   Never inside `roblox-brain` and never moving an existing game.
2. Copy `RG/roblox-brain/templates/project/` into it (including `.gitignore`). Create
   `src/shared`, `src/server/Data`, `src/server/Util` and `docs`.
3. In `default.project.json` set `"name"`; in `wally.toml` set `name = "<github-user-lowercase>/<game-name-lowercase>"`
   (drop the ProfileStore line and the `ServerPackages` entry only if the game won't save data).
4. In the game folder run `rokit install` (if it asks to trust a tool, `rokit trust <tool>`),
   then `wally install`. If Rokit is missing, the user installs it:
   `Invoke-RestMethod https://raw.githubusercontent.com/rojo-rbx/rokit/main/scripts/install.ps1 | Invoke-Expression`.
   Run `rojo plugin install` once per computer.
5. Write the game's `CLAUDE.md` from `RG/roblox-brain/templates/GAME-CLAUDE.md`: fill every
   `{{...}}` (the pitch, copied modules, dev commands, who works on what, the repo link later).
   Keep it short: the shared rules in `RG/CLAUDE.md` load by themselves.
6. Add the Studio MCP for this folder: from inside the game folder run
   `claude mcp add Roblox_Studio -- cmd.exe /c 'cd /d %LOCALAPPDATA%\Roblox && .\mcp.bat'`.
   If that fails, give the user the line to run themselves.

## d) Research the genre
Search the web for how the most successful Roblox games of this genre work (top games now,
their core loop, pacing, retention features, monetization, what players complain about), and
check Roblox's current monetization rules (paid random items, subscriptions). Use several
searches in one go. Keep only findings that change the design, each with its source.
Then run `RG/roblox-brain/tools/rival-stats/rival-stats.ps1 <placeId>` on the 2-3 biggest games of the genre: their
badges are their funnel (how many reach the first rebirth, world 2...), plus passes and prices, group size, codes and
how often they update. Put those numbers in the research table as the bar for our first 15 minutes.
Also read `RG/roblox-brain/platform/` (what Roblox itself teaches: how Home ranks games, the
Kids/Select gate for under-16s, onboarding, Creator Rewards, invites). The design's onboarding,
retention and launch plan must follow it, and the technical plan includes `modules/Analytics`
(a new-player funnel from the first build).

## e) Write docs/DESIGN.md
Start from `RG/roblox-brain/templates/DESIGN.md`. Fill in: research table, concept and loops,
world, economy with numbers, systems, monetization (with the fairness checklist), onboarding
for the first 2 minutes, UI, technical plan (which brain modules), and a **roadmap split into
numbered phases, each playable and testable on its own** (phase 1 = the smallest fun loop).
Reuse what `genres/<genre>.md` says works. Keep the "Unfinished", "Done lately" and "Notes for
Claude" parts: unfinished work goes there at the end of every session.

## f) Set up Git and GitHub
1. `git init -b main`, check `git status` (no place files, no secrets), commit
   ("Start <name>: design draft and project setup").
2. If `gh --version` works and `gh auth status` is logged in:
   `gh repo create <GameName> --private --source . --remote origin --push`.
   Otherwise ask the user to create an empty **private** repo on github.com and paste the link,
   then `git remote add origin <link>` and `git push -u origin main`.
3. Put the repo link into the game's CLAUDE.md. If the friend works on it too, remind the user to
   invite them (repo → Settings → Collaborators).

## g) Copy modules from the brain
Copy the modules picked in b) from `RG/roblox-brain/modules/` to the places their READMEs say
(always `Remotes`, `PlayerData` + `DataTemplate`, `DevTools`; `Purchases`, `PlotClaim`,
`RateLimit`, `PropKit` when the game needs them). Don't rewrite them. Rename `coins` in
`DataTemplate` to the game's currency. Wire them in `src/server/init.server.luau` (PlayerData
last). Commit ("Add reusable modules from roblox-brain") and push.

## h) Hand over to the user
Tell them, as numbered steps:
1. Type `/exit`, then in PowerShell: `cd "<full path of the game folder>"` and `claude` (so Claude
   starts inside the new game and loads its rules).
2. In a second PowerShell window in the same folder: `rojo serve` (leave it open).
3. Open Roblox Studio → New → Baseplate → File → Save to File As → `<GameName>.rbxl` in the game
   folder (Git ignores it).
4. Studio: Plugins → Rojo → Connect.
5. Studio: Assistant window → ⋯ → Manage MCP Servers → turn on "Enable Studio as MCP server".
   Then in Claude type `/mcp` and check `Roblox_Studio` says connected.

## i) Stop for approval
Say: "Please read docs/DESIGN.md (at <path>) and tell me what to change. I won't build anything
until you say it's good." Don't write gameplay code, builder scripts or models before that.
When they approve, start Phase 1 on a branch.
