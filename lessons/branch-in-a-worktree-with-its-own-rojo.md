# Another branch while the person's Rojo serves theirs: a worktree with its own `rojo serve` port

**What happened:** SnowDayShovelers, 2026-11-26. Zrzy69 was away with Rojo serving his unmerged snow-look branch from
the game folder (port 34876), and four new tasks each needed a branch from `main`, tested in Studio. A checkout in the
served folder crashes Rojo (`rojo-crashes-on-checkout`), and stopping his Rojo process was refused by the auto-mode
check ("destructive"), rightly: it's his window.

**Fix:** leave his Rojo alone and serve another folder:
1. `git worktree add --no-track -b gameplay/x <scratch>\wt origin/main`, then copy the ignored `ServerPackages` (and
   `Packages`) folder into it (Wally output isn't in Git).
2. `Start-Process rojo.exe -ArgumentList serve,--port,34877 -WorkingDirectory <scratch>\wt -WindowStyle Minimized`.
3. Studio's Rojo panel (`PluginGuiService["Rojo 7.7.1"].Enabled = true` from the MCP, then desk clicks,
   `import-3d-by-desktop-clicks`): Disconnect, click the port box, Ctrl+A, type 34877, Connect. A docked panel can be
   too short to show its buttons: its float icon turns it into a side tab that opens full height.
4. Check a changed script's `Source` in Edit before the playtest. Push from the worktree; `gh pr merge` without
   `--delete-branch`.
5. A build of two branches together (e.g. a soak test of main + an unmerged look): `git switch -c soak-run` in the
   served worktree (same commit, no file changes), then `tools/catch-up-main/catch-up-main.ps1 -Target
   origin/<other-branch>`: it writes the merge in place, so its Rojo keeps running. Never push that branch.
6. At the end, connect the plugin back to the person's port (34876) so their Studio shows their branch again.

**Rule:** the person's Rojo and folder stay as they left them. Work on other branches in worktrees, each served on its
own port, and say in the report which port Studio was left on. Related: `rojo-second-game-port`.
