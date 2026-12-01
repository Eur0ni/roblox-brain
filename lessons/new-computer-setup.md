# Setting up a new computer: what the tutorial assumes

TUTORIAL.md assumes Rokit is already installed. On Jakub's second laptop (1 Dec 2026) these were all missing, and
two steps can't be run by Claude in auto mode.

**What happened**
- Rokit, Rojo, Wally and the Luau CLI were missing, and so was Studio's Rojo plugin (only the MCP plugin was there).
- Claude Code's auto mode refused to run `install.ps1`: it writes into `~/.claude/skills`, Claude's own settings.
- Auto mode also refused `rokit install --no-trust-check`, because that flag skips Rokit's trust check.
- Git had no author name, so the first commit failed.
- The game's place file (`Tidewright.rbxl`, git-ignored) and the art pack (not in Git) existed only on the other
  computer.

**The fix, in order**
1. Rokit: `gh release download -R rojo-rbx/rokit --pattern "rokit-*-windows-x86_64.zip"`, unzip, `rokit self-install`.
2. In the game folder: `rokit trust rojo-rbx/rojo`, `rokit trust UpliftGames/wally` (the tools in `rokit.toml`),
   then `rokit install`. This keeps the trust check: name each tool instead of skipping it.
3. `rojo plugin install` (the Studio plugin of the same version), then `wally install`.
4. Luau CLI for the offline tests: `gh release download -R luau-lang/luau --pattern luau-windows.zip` into the game's
   `test/offline/bin/` (git-ignored).
5. Git identity per repo, matching the history: `git config user.name` / `user.email` (not `--global`).
6. The brain: the person types `! powershell -ExecutionPolicy Bypass -File .\install.ps1` in the roblox-brain folder,
   then restarts Claude.
7. Prove each tool with a real run: the offline tests, `rojo build -o <temp>.rbxl`, a headless Blender script that
   opens a .blend. With Studio closed, an MCP call hangs and does nothing (stop it); it's only proven with Studio open.

**Rule:** on a new computer, list what lives only on the old one (place files, the art pack, Studio's custom devices,
reference pictures) in one message, with each file's path in the repo, so the person moves everything in one go.
