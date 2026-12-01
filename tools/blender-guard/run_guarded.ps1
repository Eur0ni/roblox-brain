# Runs headless Blender at low priority with 2 threads, and stops it if the PC's free commit memory gets low
# (so it can never take Studio or a game down with it). Output goes to a log; prints the peak memory it used.
param([string]$BlendArgs, [string]$Log, [int]$MinFreeMB = 450)
$exe = "C:\Program Files\Blender Foundation\Blender 5.2\blender.exe"
$p = Start-Process -FilePath $exe -ArgumentList $BlendArgs -RedirectStandardOutput $Log -RedirectStandardError ($Log + ".err") -PassThru -WindowStyle Hidden
Start-Sleep -Milliseconds 300
try { $p.PriorityClass = "BelowNormal" } catch {}
$peak = 0; $minFree = 999999; $killed = $false
while (-not $p.HasExited) {
    $os = Get-CimInstance Win32_OperatingSystem
    $free = [int]($os.FreeVirtualMemory / 1KB)
    if ($free -lt $minFree) { $minFree = $free }
    try { $p.Refresh(); $ws = [int]($p.PrivateMemorySize64 / 1MB); if ($ws -gt $peak) { $peak = $ws } } catch {}
    if ($free -lt $MinFreeMB) { Stop-Process -Id $p.Id -Force; $killed = $true; break }
    Start-Sleep -Milliseconds 400
}
"EXIT killed=$killed peak_private_MB=$peak min_free_commit_MB=$minFree"
