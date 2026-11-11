# Our guide: making Roblox games with Claude

<!-- The master copy is roblox-brain/GUIDE.md. install.ps1 puts a copy in the RobloxGames folder. -->

The everyday how-to. (Setting up a new computer once: see `roblox-brain\TUTORIAL.md`.)

## The folders

```
Documents\RobloxGames\
├── CLAUDE.md          the rules Claude follows in every game here (installed, don't edit)
├── GUIDE.md           this guide (installed, don't edit)
├── roblox-brain\      our shared brain: lessons, code modules, models, skills (its own GitHub repo)
├── <YourNewGame>\     each game in its own folder, with its own GitHub repo
└── <AnotherGame>\
```
HauntedHouseBLOX lives in its own folder outside RobloxGames. It has its own rules, and it also
knows about the brain.

## 1. Start a new game
1. Open PowerShell:
   ```powershell
   cd "$HOME\Documents\RobloxGames"
   claude
   ```
2. Say: **"We're making a new Roblox game: (your idea)"**.
3. Answer Claude's few questions (genre, vibe, players per server, how it makes money).
4. Claude sets up the folder, researches the genre, writes the plan (`docs\DESIGN.md`), makes a
   private GitHub repo and copies in our ready code.
5. Claude tells you to restart Claude inside the new game folder and to connect Rojo and Studio.
   Do that.
6. **Read `docs\DESIGN.md`** and tell Claude what to change. Nothing is built until you say
   "looks good, start phase 1".

Making it together with your friend? Tell Claude at the start. Claude can invite him on GitHub,
and he clones the game into his own `Documents\RobloxGames`.

## 2. Keep working on a game (every time)
1. PowerShell: `cd "$HOME\Documents\RobloxGames\<GameName>"`, then `claude`.
2. Say **"let's continue"**. Claude gets the newest code (`git pull`), reads the plan and says
   what's next.
3. Start Rojo: type `rojo serve` in a second PowerShell window in the game folder (or ask Claude
   to start it). Open your place file in Studio → Plugins → Rojo → **Connect**.
4. Tell Claude what you want. Claude works on its own branch.
5. When a piece of work is finished, say **"I'm done with (the thing)"**. Claude commits, pushes
   and opens a pull request on GitHub. Say **"merge it"** when you're happy.
6. Before you stop, say **"write down what's unfinished"**. Claude puts it in `docs\DESIGN.md`.

## 3. Save what we learned to the brain
At the end of a big task, Claude adds what we learned to the brain by itself (no asking), merges
it and tells you what it added. You can also say it any time, in any game:

> **"Add what we learned today to the brain."**

Claude then does all of this by itself:
1. gets the newest brain (`git pull`) and makes a branch, e.g. `lessons/basement-fixes`;
2. writes the new lessons, models, code modules or skill fixes (after asking you what to keep);
3. commits, pushes, and opens a pull request on GitHub, and gives you the link.

Then you or your friend clicks **Merge** on that page, or you tell Claude **"merge it"**.

What belongs in the brain:
- **Lessons**: a mistake that cost time, and its fix.
- **Models**: a good Creator Store model (its id and style), or a bad one with malware.
- **Modules**: code that another game could use too.
- **Genre notes**: what made this kind of game fun.
- **Skill fixes**: "next time, do this step differently".

## 4. Update the brain on your PC
When your friend added something (or after a merge), say **"update the brain"**, or type:
```powershell
cd "$HOME\Documents\RobloxGames\roblox-brain"
git pull
powershell -ExecutionPolicy Bypass -File .\install.ps1
```
Then close Claude and start it again, so it loads the new skills and rules.

## 5. Things you can say to Claude

| You say | Claude does |
|---|---|
| "We're making a new Roblox game: ..." | starts a new game (section 1) |
| "let's continue" | pulls, reads the plan, says what's next |
| "find a model of a (thing)" | searches, compares 2-3, scans for malware, shows one picture |
| "do a polish pass on the (room/area)" | checks facing, floating, collisions, lighting, walkability, fixes them |
| "playtest it" | runs the game in Studio, reads the errors, fixes them |
| "add a game pass / product for ..." | adds it the safe, fair way |
| "I'm done with (thing)" | commit, push, pull request |
| "merge it" | merges the pull request |
| "add what we learned to the brain" | section 3 |
| "update the brain" | section 4 |

## 6. If something goes wrong
- **Studio runs old code / my change doesn't show**: Rojo probably stopped. Start `rojo serve`
  again and click Connect in the Rojo plugin.
- **Claude doesn't use the Roblox skills**: run `install.ps1` (section 4) and restart Claude.
  Make sure you started Claude inside a folder in `RobloxGames`.
- **Claude can't see Studio**: Studio must be open (and in front for pictures). Type `/mcp` in
  Claude: `Roblox_Studio` should say connected.
- **Progress doesn't save in Studio**: publish the place, then Game Settings → Security → turn on
  "Enable Studio Access to API Services".
- **Never edit the installed copies** (`RobloxGames\CLAUDE.md`, `RobloxGames\GUIDE.md`,
  `.claude\skills\roblox-...`): `install.ps1` overwrites them. Change things in `roblox-brain`.
