# Installs or updates the shared Roblox setup from this roblox-brain folder:
#   skills\<name>     ->  $HOME\.claude\skills\<name>   (the Roblox-only Claude skills)
#   rules\CLAUDE.md   ->  the RobloxGames folder        (the folder that holds roblox-brain)
#   GUIDE.md          ->  the RobloxGames folder        (our everyday how-to)
# Run it again after every "git pull" of roblox-brain: it replaces the old copies.
#
# Usage, in PowerShell inside the roblox-brain folder:
#   powershell -ExecutionPolicy Bypass -File .\install.ps1

$ErrorActionPreference = 'Stop'

$Brain = $PSScriptRoot
$RobloxGames = Split-Path $Brain -Parent
$SkillsTarget = Join-Path $HOME '.claude\skills'
$Marker = '.from-roblox-brain' # marks skill folders this script installed (and may replace)

if ((Split-Path $RobloxGames -Leaf) -ne 'RobloxGames') {
    Write-Warning "roblox-brain should be inside a folder called RobloxGames, but it is in: $RobloxGames"
    Write-Warning "The rules (CLAUDE.md) only apply to games inside the folder that holds roblox-brain."
}

# 1. Skills
New-Item -ItemType Directory -Force -Path $SkillsTarget | Out-Null
$installed = @()
foreach ($skill in Get-ChildItem -Path (Join-Path $Brain 'skills') -Directory) {
    $target = Join-Path $SkillsTarget $skill.Name
    if (Test-Path $target) {
        if (-not (Test-Path (Join-Path $target $Marker))) {
            Write-Warning "Skipped skill '$($skill.Name)': $target already exists and was not installed by roblox-brain."
            continue
        }
        Remove-Item -Path $target -Recurse -Force
    }
    Copy-Item -Path $skill.FullName -Destination $target -Recurse
    Set-Content -Path (Join-Path $target $Marker) -Encoding ASCII -Value 'Installed by roblox-brain\install.ps1. Edit the skill in roblox-brain, not here.'
    $installed += $skill.Name
}

# Skills this script installed earlier that are no longer in the brain: remove them.
foreach ($dir in Get-ChildItem -Path $SkillsTarget -Directory) {
    $fromBrain = Test-Path (Join-Path $dir.FullName $Marker)
    $stillThere = Test-Path (Join-Path (Join-Path $Brain 'skills') $dir.Name)
    if ($fromBrain -and -not $stillThere) {
        Remove-Item -Path $dir.FullName -Recurse -Force
        Write-Host "Removed old skill: $($dir.Name)"
    }
}

# 2. The Roblox rules for every game in the RobloxGames folder, and our everyday guide
Copy-Item -Path (Join-Path $Brain 'rules\CLAUDE.md') -Destination (Join-Path $RobloxGames 'CLAUDE.md') -Force
Copy-Item -Path (Join-Path $Brain 'GUIDE.md') -Destination (Join-Path $RobloxGames 'GUIDE.md') -Force

Write-Host ''
Write-Host "Skills installed in ${SkillsTarget}:"
foreach ($name in $installed) { Write-Host "  - $name" }
Write-Host "Roblox rules installed: $(Join-Path $RobloxGames 'CLAUDE.md')"
Write-Host "Guide installed: $(Join-Path $RobloxGames 'GUIDE.md')"
Write-Host ''
Write-Host 'Done. Restart Claude Code so it loads the new skills.'
