# {{GAME_NAME}}

{{ONE_PARAGRAPH_PITCH}}

The shared rules for all Roblox games are in `../CLAUDE.md` (the RobloxGames folder) and load
by themselves. This file only has what's special about this game. The design, the roadmap and
what's unfinished are in [docs/DESIGN.md](docs/DESIGN.md): read it before building a system,
keep it updated, and work in the roadmap's phase order.

## Folders (see default.project.json)
- `src/server` → `ServerScriptService.Server` (start script: `init.server.luau`)
- `src/client` → `StarterPlayer.StarterPlayerScripts.Client`
- `src/shared` → `ReplicatedStorage.Shared` (configs in `Shared/Config`, remotes in `Shared/Remotes`)
- `tools` → `ServerStorage.Tools`: builder scripts. Build the map in Edit mode with
  `require(game.ServerStorage.Tools.BuildWorld:Clone())`, then save the place.
- `ServerPackages` → Wally packages (ProfileStore). Run `wally install` after cloning.
- File names: `Name.server.luau` = Script, `Name.client.luau` = LocalScript, `Name.luau` =
  ModuleScript, `init.*.luau` makes the folder itself the script.

## Modules from roblox-brain
{{COPIED_MODULES}}

## DevTools commands (Studio only)
`game.ServerStorage.DevTools:Invoke("help")` lists them. Built in: `getData`, `setField`.
{{GAME_DEV_COMMANDS}}

## Who works on what
{{OWNERS_OR_SOLO}}

## Git
GitHub: {{REPO_URL}}. Pull `main`, work on a branch, pull request to merge.
