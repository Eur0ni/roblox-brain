# Tutorial: get the Roblox brain on your computer

The **roblox-brain** is our shared memory for making Roblox games: the rules Claude follows, the
skills (step-by-step guides for Claude, like "start a new game"), lessons from our mistakes,
ready-made code modules and our model library. You install it once, and then you and Claude use
it in every new game. You already have Git, Claude Code and Rokit, so this takes about 5 minutes.
(No Rokit, Rojo or Luau on this computer yet? `lessons/new-computer-setup.md` has the steps.)

Type the commands below in **PowerShell** (Start menu → type `PowerShell`).

## a) GitHub CLI (skip if `gh auth status` already says "Logged in")
```powershell
winget install GitHub.cli
```
Close PowerShell and open it again, then:
```powershell
gh auth login
```
Pick **GitHub.com** → **HTTPS** → **Login with a web browser**, and follow the steps.

## b) Accept the invite
You'll get an email from GitHub: "invited you to roblox-brain". Click **View invitation** →
**Accept invitation**. (No email? Open https://github.com/Eur0ni/roblox-brain/invitations.)

## c) Download the brain and install it
```powershell
New-Item -ItemType Directory -Force "$HOME\Documents\RobloxGames" | Out-Null
cd "$HOME\Documents\RobloxGames"
git clone https://github.com/Eur0ni/roblox-brain.git
cd roblox-brain
powershell -ExecutionPolicy Bypass -File .\install.ps1
```
It prints the 5 skills it installed and where it put the Roblox rules. If your Documents folder
lives in OneDrive, use `$HOME\OneDrive\Documents\RobloxGames` instead in the first two lines.

What it did:
- copied the skills into `%USERPROFILE%\.claude\skills` (only Roblox ones, named `roblox-...`),
- copied the Roblox rules to `Documents\RobloxGames\CLAUDE.md`. Claude follows them in every game
  folder inside `RobloxGames`, and nowhere else (so your other projects aren't affected),
- copied our everyday guide to `Documents\RobloxGames\GUIDE.md`. Read it: it explains starting a
  game, working on it, and saving what we learn to the brain.

## d) Start a new game
```powershell
cd "$HOME\Documents\RobloxGames"
claude
```
Then tell Claude something like:

> We're making a new Roblox game: a cozy farming simulator where you grow magic plants.

Claude will:
1. ask you a few questions (genre, vibe, players per server, how to make money),
2. look in the brain for lessons, code and models that fit,
3. make the game folder (`RobloxGames\<GameName>`) with Rojo set up,
4. research the most successful games of that genre,
5. write `docs\DESIGN.md` (the plan, with numbered phases),
6. make a private GitHub repo for the game,
7. copy the ready-made modules in,
8. tell you to restart Claude inside the new folder and connect Rojo and Studio,
9. **stop**, so you can read the design and say what to change before anything is built.

Working on a game together: one of you starts it, then invites the other on GitHub (repo →
Settings → Collaborators). The other clones it into `Documents\RobloxGames` too.

## e) Keeping the brain in sync
When the other person adds something to the brain, get it with:
```powershell
cd "$HOME\Documents\RobloxGames\roblox-brain"
git pull
powershell -ExecutionPolicy Bypass -File .\install.ps1
```
Then restart Claude. Always run `install.ps1` after a pull: Claude uses the installed copies,
not the files in the repo.

**Adding lessons, models or skills:** at the end of a big task Claude adds what we learned to the
brain by itself, without asking: a branch in `roblox-brain`, small commits, a pull request that it
merges, then `install.ps1`. It tells you what it added; the other person pulls and runs
`install.ps1` too.

Never edit the installed copies (`.claude\skills\roblox-...` or `RobloxGames\CLAUDE.md`):
`install.ps1` overwrites them. Change the files inside `roblox-brain` instead.
