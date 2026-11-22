# Desk-click typing comes out in capitals when Caps Lock is on

**What happened:** Airplanes, 2026-11-22. Two Save to File runs typed `...\assets\Pets\pack-turkey.rbxm` with
`screen.ps1 type`, and the files came out as `PACK-TURKEY.RBXM` and `PACK-THANKSGIVING.RBXM`: Jakub's Caps Lock was on
(he types in capitals), and SendKeys follows it. Windows found the folders anyway (paths ignore case), but Rojo named the
instance after the file, so the game's loader would have looked for the wrong name.

**Fix:** before typing, read Caps Lock: `[W]::GetKeyState(0x14) -band 1` (user32 `GetKeyState`). If it is on, expect
capitals: after the save, rename the file in two steps (`mv NAME.RBXM tmp.rbxm && mv tmp.rbxm name.rbxm`, a case-only
rename doesn't take in one step on Windows) and check that Rojo shows the lowercase instance. Replacing an existing file
keeps its old (lowercase) name. Don't switch the person's Caps Lock yourself.

**Rule:** check Caps Lock before desk typing, and check every saved file's name (not only its time) afterwards.
Related: `import-3d-by-desktop-clicks`.
