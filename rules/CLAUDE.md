# Roblox games: shared rules

<!-- Installed by roblox-brain/install.ps1 from roblox-brain/rules/CLAUDE.md. Don't edit this
     copy: change the one in roblox-brain (branch + pull request), then run install.ps1 again. -->

These rules are for every Roblox game in this RobloxGames folder. Each game also has its own
CLAUDE.md with its details. If the two disagree, the game's own file wins.

## The brain
- `roblox-brain/` (next to the game folders) holds what earlier games taught us: `lessons/`,
  ready `modules/`, vetted models in `assets/`, `genres/` notes. Read `roblox-brain/README.md`
  at the start of every new game, and before building a system, check for a module to copy.
- New game: use the `roblox-new-project` skill. Models: `roblox-model-hunting`. Robux:
  `roblox-monetization`. Map review: `roblox-polish-pass`. Testing: `roblox-playtest`.
  Animations and cutscenes (Blender to Roblox): `roblox-animation`, with the know-how in `roblox-brain/animation/`.

## Code
- Game code is **Luau** only (Roblox's typed Lua). No JavaScript, TypeScript, Python or plain
  Lua 5.4 in the game. (Small offline tools, like `roblox-brain/tools/slim-glb`, may use Node.js.)
- `--!strict` and type annotations. `game:GetService` at the top. `task.wait/spawn/delay/defer`,
  never the old `wait/spawn/delay`. Small, single-purpose modules.
- Set every property and attribute on a new Instance before `Parent`. Disconnect connections
  and clean up when players leave. On the client, `WaitForChild` anything from the server.
- The server is the boss. Clients only send what they want to do, never amounts, prices or
  positions. Check every remote: types, ranges, ownership, rate limit. Remotes live in one module.
- Automated tests of the game rules with `modules/TestRunner` (a `.spec` per system, dev command `runTests`);
  run them before every pull request. Inject randomness and time so tests repeat.
- Saving: ProfileStore with session locking (`modules/PlayerData`). Robux: `modules/Purchases`.
- Analytics from the first published build: funnels, economy and custom events only through
  `modules/Analytics` (server only; nothing is sent from Studio). Before launch and when designing
  onboarding, rewards or Robux items, read `roblox-brain/platform/` (what Roblox itself teaches:
  the Kids/Select gate, how Home ranks games, thumbnails, Creator Rewards, invites) and
  `roblox-brain/postmortems/` (why our launches worked or didn't, and the launch checklist).

## Rojo and Studio
- All code lives in `src/`. Rojo (`rojo serve`) copies files into Studio, one way. Never edit
  synced scripts in Studio (not even through the MCP): Rojo overwrites them.
- The map is built by builder scripts in `tools/`, never only by hand in the place. Place files
  are not in Git. Props live in an `.rbxm` file that only one person changes at a time.
- Edit files with Edit/Write. Never `sed -i` in `src/` and never `git checkout` another branch
  while `rojo serve` runs: it crashes Rojo and Studio keeps old code. Restart it, user reconnects.
  To merge `main` into a branch while Rojo runs, use `roblox-brain/tools/catch-up-main`.
  `gh pr merge --delete-branch` switches the folder to `main` too: while Rojo runs, leave that flag out.
  Edits to the same file go one at a time (a burst of parallel edits to one file crashes Rojo too).
- Studio MCP: use it to look around, playtest, read the Output and take screenshots. Its code
  runs in a separate Luau VM, so drive the game through `ServerStorage.DevTools`, and require
  `module:Clone()` to skip the require cache. If Roblox blocks that ("Capabilities"), press the
  game's DEV panel with mouse input instead. Details: `roblox-playtest` skill.
- After a change, say what to test. If the MCP is connected, playtest yourself and read the Output.
- **Never more than 2 Studio windows** (Zrzy69, 2026-12-07): the person's own game window and at most 1 test copy.
  Reuse that one test copy for all test work (close it, `rojo build` over the same file, open it again); never open
  a new one beside it. Before opening Studio check the memory in use: above 24 GB, close something first. Close
  every window you opened when the task ends, and end every log entry with the list of open Studio windows
  (`lessons/two-studio-windows.md`).

## Quality rules (check before calling visual work done)
- No crowns, anywhere.
- Creatures, statues and machines face the walkway or into the room.
- Nothing floats or is stuck inside something, unless it's meant to (ghosts, bats). Build the
  ceiling before anything that hangs from it.
- Everything is walkable: stairs, doors and paths clear, every pad and prompt reachable, no
  invisible walls, no place to get stuck. Decorations don't collide.
- Glow is spooky/cozy, not blinding. The same model never twice in one view.
- Moderation-safe: no gore, no pentagrams, nooses or real religious symbols.
- Creator Store models: scan for scripts, sounds, remotes and GUIs before use, strip them, and
  throw away anything suspicious (`roblox-model-hunting`).
- UI a 5-year-old understands: one menu per feature, big picture cards, green = active,
  purple = available, grey + lock = locked. Emoji from Unicode 12 or older only.
- Before drawing or building any UI, read `roblox-brain/ui/README.md` (rank everything, a material from the game's
  world, one style guide, conventions, feedback) and pass its "AI slop" check before showing it.
- Phones and tablets get the touch HUD layout, consoles a bigger one in the TV safe area with controller support
  (`modules/DeviceLayout`). Touch: bottom corners free (thumbstick, jump), the middle of the
  screen clear, windows that fit ~315 points of height. Check overlaps in code and with the DEV phone preview.
- The DEV menu is for the owners only: UserIds in one shared config, the server checks every dev remote, never on
  touch screens.

## Folders (permanent, Jakub 2026-12-06)
- Every Roblox game is ONE folder in `C:\Users\jakub\Documents\RobloxGames\` (e.g. `RobloxGames\Odyssey9\`).
  Everything of that game lives inside it: worktrees, Blender sources, exports, builds, screenshots, recordings,
  review packages, backups. Never make sibling folders like `<Game>-crew` or new folders in Documents, Desktop,
  Downloads or the home folder. Shared tools (roblox-brain) stay directly in RobloxGames.
- The game folder is its main git checkout. Inside it, these local folders are git-ignored through
  `.git/info/exclude` (add the lines if missing): `Worktrees/` (every extra worktree:
  `git worktree add Worktrees/<short-name> -b <branch>`), `Builds/` (playable .rbxl files; keep a read-only copy of
  each milestone in `Builds/Recovery/`), `Reviews/` (review pages and ZIPs), `Media/` (screenshots, recordings),
  `Backups/`, `LocalTools/` (desk and import helpers worth keeping; the session scratchpad is wiped).
- Move a worktree only with `git worktree move` (never File Explorer), and not while a session, Studio or Rojo uses it.
- Don't move another game's folders without its agent.

## Git
- Several sessions can work in one folder at once: commit only your own files,
  `git commit -m "..." -- <paths>`, never `git add -A` or `git commit -a` (`lessons/commit-only-your-paths.md`).
- `git pull` on `main` first. Work on a branch (`gameplay/x`, `ui/x`), never on `main`.
- Small commits with clear messages. Merge only through a pull request (`gh pr create`), and
  merge only when the person says so.
- Before committing, check `git status`. Never commit place files, secrets or
  `.claude/settings.local.json`.

## Saving usage
- Screenshots only when really needed (at most one per room per task), for your own checks: tell me in words what you
  saw, don't send test shots. Review pictures I ask for (icons, UI) come at the end, several on one sheet.
- Read only the files the task needs. Keep files small; split big scripts.
- Before ending a session, write unfinished work into `docs/DESIGN.md` (its roadmap part).

## Talking to me
- Explain things simply: short sentences, everyday words, and a one-line explanation for any
  technical word. When I must do something, say exactly what to click or type.
- I like big batches: decide small details yourself, keep going, and report once at the end.

## How I want the work done (Jakub)
- **Never spend money or Robux** on the Creator Dashboard or in Studio: no ads, UGC, buying, billing, paid features.
  Creating passes and products and setting prices is free. Payouts, DevEx and payment details are mine to touch. A
  price, a Robux charge or a checkout on a page: stop and tell me (`lessons/zero-spend-on-dashboards.md`).
- **Prototype first** for big visual work: a file in `prototypes/<feature>/` with a short README, then stop for my
  answer. **Praise is not the yes** ("tuff", "nice"): only "put it in" / "add it" moves it into `src/`. Small fixes:
  just do them and say what changed.
- **Check the feel, not only that it runs**: watch it as a player before calling it done (`lessons/playtest-the-feel.md`).
- **Show it in the game**: a change must be visible in the Studio I'm running (the branch Rojo serves), not only in a
  DEV preview or on an unmerged branch.
- **Change only what I named**: "the 2nd plane" is that one plane (count left to right), not every similar one.
- **Test yourself** with the MCP and hand back only what truly needs me. Never stop a playtest I'm in. When I'm away
  and say carry on, open Studio and Rojo yourself (`lessons/rojo-connect-with-a-desktop-click.md`).
- **When I say I want to publish**: finish only that, commit, say it's ready, and leave Studio and `src/` alone until
  I say it's published.
- **No helper agents** (Agent/fork) for game work: one did a Blender prototype for about 900k tokens. Do it yourself,
  one pass, then show me.
- **Sounds**: no ticks or tension made of knocks or thuds; fewer sounds and real quiet. When I say a sound is wrong,
  use the second of the video I name to find it.
- **UI**: every menu its own opening animation, agreed in words first; no "!" badges that stay. Icons and thumbnails:
  `lessons/icons-and-thumbnails-taste.md`.
- **My laptop** crashes often and runs short of memory: push early, start Rojo in its own window only when I ask, and
  check where Studio saved a file (`lessons/jakubs-laptop.md`).
- **Edits on Windows**: bigger edits go through a small Node script file (Write it, then `node <file>`), never inline
  quotes or heredocs; many files are CRLF; there is no Python (`lessons/edit-through-script-files.md`).
- **Our team, ZAZR**: its logo, name and bio never show one game; videos go to TikTok, Shorts and Reels together.

## Make the brain grow
- At the end of every big task or project, add what we learned to `roblox-brain` yourself: new
  lessons (mistakes and fixes), modules worth reusing, vetted models and sounds, genre notes, skill
  fixes. **Don't ask first: just do it** (Jakub, 2026-11-11). Add them on a branch in
  `roblox-brain`, open a pull request, merge it, run `install.ps1` so the skills and these rules
  update, and then tell me what you added and to restart Claude.
- "Update the brain": in `roblox-brain`, `git checkout main`, `git pull`, then
  `powershell -ExecutionPolicy Bypass -File .\install.ps1`, and tell me to restart Claude.
  The everyday how-to for people is `roblox-brain/GUIDE.md`.
