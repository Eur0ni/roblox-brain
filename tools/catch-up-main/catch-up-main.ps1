<#
catch-up-main.ps1: bring the current branch up to date with origin/main while `rojo serve` runs,
without crashing Rojo (lessons/rojo-crashes-on-checkout.md).

Git's own merge or checkout replaces files in ways that can crash Rojo. This script merges in a
separate scratch folder (a git worktree), copies each changed file into the game folder by
rewriting it in place (never a rename), deletes removed files one at a time, and then lets Git
fast-forward: Git skips every file that already matches, so it only writes files Rojo doesn't
watch.

Use, from the game folder, on your branch, with everything committed:
  powershell -ExecutionPolicy Bypass -File ..\roblox-brain\tools\catch-up-main\catch-up-main.ps1
If the merge has conflicts, the script stops and prints the scratch folder: fix the files there,
run `git -C <scratch> add -A` and `git -C <scratch> commit --no-edit`, then run the script again
with -Scratch <scratch>.
#>
param(
    [string]$Target = "origin/main", # what to merge in
    [string]$Scratch = ""            # a scratch folder whose merge you finished by hand
)

function Git-Lines([string[]]$GitArgs) {
    $out = & git -c core.quotePath=false @GitArgs
    if ($LASTEXITCODE -ne 0) { throw "git $($GitArgs -join ' ') failed" }
    return @($out | Where-Object { $_ -ne "" })
}

# Always @(...) round a call: PowerShell hands back a one-item list as the item itself, and [0] of a
# string is its first letter.
$repo = @(Git-Lines @("rev-parse", "--show-toplevel"))[0]
if (@(Git-Lines @("-C", $repo, "status", "--porcelain", "--untracked-files=no")).Count -gt 0) {
    throw "Commit or stash your changes first."
}

if ($Scratch -eq "") {
    & git -C $repo fetch -q
    $Scratch = Join-Path ([IO.Path]::GetTempPath()) ("catch-up-" + [Guid]::NewGuid().ToString("N").Substring(0, 8))
    & git -C $repo worktree add -q --detach $Scratch HEAD
    if ($LASTEXITCODE -ne 0) { throw "Could not make the scratch folder." }
    $branch = @(Git-Lines @("-C", $repo, "branch", "--show-current"))[0]
    & git -C $Scratch merge -q --no-edit -m "Merge $Target into $branch" $Target
    if ($LASTEXITCODE -ne 0) {
        Write-Host "Merge conflicts. Fix them in: $Scratch"
        Write-Host "Then: git -C `"$Scratch`" add -A; git -C `"$Scratch`" commit --no-edit"
        Write-Host "Then run this script again with -Scratch `"$Scratch`""
        exit 1
    }
}

& git -C $Scratch rev-parse -q --verify MERGE_HEAD | Out-Null
if ($LASTEXITCODE -eq 0) { throw "The merge in $Scratch isn't committed yet." }
$merge = @(Git-Lines @("-C", $Scratch, "rev-parse", "HEAD"))[0]
& git -C $repo merge-base --is-ancestor HEAD $merge
if ($LASTEXITCODE -ne 0) { throw "$merge doesn't build on this branch's HEAD." }

$changed = @(Git-Lines @("-C", $repo, "diff", "--no-renames", "--name-only", "--diff-filter=AMT", "HEAD", $merge))
$removed = @(Git-Lines @("-C", $repo, "diff", "--no-renames", "--name-only", "--diff-filter=D", "HEAD", $merge))

foreach ($f in $changed) {
    $dst = Join-Path $repo $f
    $dir = Split-Path $dst
    if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Force -Path $dir | Out-Null }
    # WriteAllBytes truncates and rewrites the same file: Rojo sees a normal edit.
    [IO.File]::WriteAllBytes($dst, [IO.File]::ReadAllBytes((Join-Path $Scratch $f)))
}
foreach ($f in $removed) {
    Remove-Item -LiteralPath (Join-Path $repo $f)
}
$paths = $changed + $removed
if ($paths.Count -gt 0) {
    & git -C $repo add -A -- @paths
    if ($LASTEXITCODE -ne 0) { throw "git add failed" }
}
& git -C $repo merge -q --ff-only $merge
if ($LASTEXITCODE -ne 0) { throw "The fast-forward failed. The scratch folder is still at $Scratch" }
& git -C $repo worktree remove --force $Scratch
Write-Host "Up to date with $Target`: $($changed.Count) files written in place, $($removed.Count) deleted."
