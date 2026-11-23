<#
rival-stats.ps1: a Roblox game's public numbers, from its place id. No login, no key, nothing is sent but the id.

  powershell -ExecutionPolicy Bypass -File rival-stats.ps1 89352481582001 84561834629230

Prints for each game: name, creator (and the group's members), age, players now, visits, favourites, likes,
server size, genre, the description (codes live there), every game pass with its price, and the badges as a
funnel: how many players earned each one, all time and in the last day, as a % of the most-earned badge.
A rival's badges ("Welcome", "First Rebirth", "World 2"...) are the closest thing to its funnel we can see.
#>
param(
    [Parameter(Mandatory = $true, ValueFromRemainingArguments = $true)]
    [string[]]$PlaceIds
)

$ErrorActionPreference = 'Stop'
$rsCulture = [Globalization.CultureInfo]::InvariantCulture
$rsHeaders = @{ 'User-Agent' = 'rival-stats/1.0' }

function Get-RsJson([string]$rsUrl) {
    try {
        return Invoke-RestMethod -Headers $rsHeaders -Uri $rsUrl -TimeoutSec 30
    } catch {
        Write-Warning ("{0} : {1}" -f $rsUrl, $_.Exception.Message)
        return $null
    }
}

function Format-RsNum($rsValue) {
    return ([double]$rsValue).ToString('N0', $rsCulture)
}

function Format-RsPct([double]$rsPart, [double]$rsWhole) {
    if ($rsWhole -le 0.0) { return '-' }
    return [string]::Format($rsCulture, '{0:0.0}%', 100.0 * $rsPart / $rsWhole)
}

foreach ($rsPlace in $PlaceIds) {
    $rsUni = Get-RsJson "https://apis.roblox.com/universes/v1/places/$rsPlace/universe"
    if ($null -eq $rsUni -or $null -eq $rsUni.universeId) {
        Write-Output "== place $rsPlace : not found"
        continue
    }
    $rsUid = $rsUni.universeId
    $rsGame = @((Get-RsJson "https://games.roblox.com/v1/games?universeIds=$rsUid").data)[0]
    $rsVotes = @((Get-RsJson "https://games.roblox.com/v1/games/votes?universeIds=$rsUid").data)[0]

    $rsCreated = [datetime]::Parse($rsGame.created, $rsCulture).ToUniversalTime()
    $rsUpdated = [datetime]::Parse($rsGame.updated, $rsCulture).ToUniversalTime()
    $rsDays = [math]::Max([double]1.0, ((Get-Date).ToUniversalTime() - $rsCreated).TotalDays)
    $rsUp = [double]$rsVotes.upVotes
    $rsDown = [double]$rsVotes.downVotes

    Write-Output ''
    Write-Output ("==================== {0}" -f $rsGame.name)
    Write-Output ("place {0}, universe {1}" -f $rsPlace, $rsUid)
    $rsCreatorLine = "{0} ({1} {2})" -f $rsGame.creator.name, $rsGame.creator.type, $rsGame.creator.id
    if ($rsGame.creator.type -eq 'Group') {
        $rsGroup = Get-RsJson ("https://groups.roblox.com/v1/groups/{0}" -f $rsGame.creator.id)
        if ($rsGroup) { $rsCreatorLine += (", {0} members" -f (Format-RsNum $rsGroup.memberCount)) }
    }
    Write-Output ("creator    : {0}" -f $rsCreatorLine)
    Write-Output ("created    : {0:yyyy-MM-dd} ({1} days ago), updated {2:yyyy-MM-dd HH:mm} UTC" -f $rsCreated, [math]::Floor($rsDays), $rsUpdated)
    Write-Output ("playing now: {0}" -f (Format-RsNum $rsGame.playing))
    Write-Output ("visits     : {0} (about {1} a day since it was made)" -f (Format-RsNum $rsGame.visits), (Format-RsNum ([double]$rsGame.visits / $rsDays)))
    Write-Output ("favourites : {0} ({1} of visits)" -f (Format-RsNum $rsGame.favoritedCount), (Format-RsPct $rsGame.favoritedCount $rsGame.visits))
    Write-Output ("likes      : {0} up, {1} down ({2} liked; votes are {3} of visits)" -f (Format-RsNum $rsUp), (Format-RsNum $rsDown), (Format-RsPct $rsUp ($rsUp + $rsDown)), (Format-RsPct ($rsUp + $rsDown) $rsGame.visits))
    Write-Output ("server size: {0}, genre {1} > {2}" -f $rsGame.maxPlayers, $rsGame.genre_l1, $rsGame.genre_l2)
    Write-Output 'description:'
    foreach ($rsLine in @(($rsGame.description -split "`n"))) {
        if ($rsLine.Trim()) { Write-Output ("  | {0}" -f $rsLine.Trim()) }
    }

    $rsPasses = Get-RsJson "https://apis.roblox.com/game-passes/v1/universes/$rsUid/game-passes?passView=Full&pageSize=100"
    $rsPassList = @()
    if ($rsPasses -and $rsPasses.gamePasses) { $rsPassList = @($rsPasses.gamePasses) }
    Write-Output ("game passes ({0}):" -f $rsPassList.Count)
    foreach ($rsPass in @($rsPassList | Sort-Object { [double]$_.price })) {
        $rsPrice = if ($rsPass.isForSale) { "{0} R$" -f $rsPass.price } else { 'off sale' }
        Write-Output ("  {0,-10} {1}" -f $rsPrice, $rsPass.name)
    }

    $rsBadges = Get-RsJson "https://badges.roblox.com/v1/universes/$rsUid/badges?limit=100&sortOrder=Asc"
    $rsBadgeList = @()
    if ($rsBadges -and $rsBadges.data) { $rsBadgeList = @($rsBadges.data) }
    Write-Output ("badges ({0}), as a funnel (% of the most-earned badge):" -f $rsBadgeList.Count)
    if ($rsBadgeList.Count -gt 0) {
        $rsTopAll = [double](@($rsBadgeList | ForEach-Object { [double]$_.statistics.awardedCount } | Measure-Object -Maximum).Maximum)
        $rsTopDay = [double](@($rsBadgeList | ForEach-Object { [double]$_.statistics.pastDayAwardedCount } | Measure-Object -Maximum).Maximum)
        Write-Output ("  {0,-28} {1,12} {2,8}   {3,9} {4,8}   {5}" -f 'badge', 'all time', '%', 'past day', '%', 'made')
        foreach ($rsBadge in $rsBadgeList) {
            $rsAll = [double]$rsBadge.statistics.awardedCount
            $rsDay = [double]$rsBadge.statistics.pastDayAwardedCount
            $rsMade = [datetime]::Parse($rsBadge.created, $rsCulture).ToUniversalTime()
            $rsName = [string]$rsBadge.name
            if ($rsName.Length -gt 28) { $rsName = $rsName.Substring(0, 28) }
            Write-Output ("  {0,-28} {1,12} {2,8}   {3,9} {4,8}   {5:yyyy-MM-dd}" -f $rsName, (Format-RsNum $rsAll), (Format-RsPct $rsAll $rsTopAll), (Format-RsNum $rsDay), (Format-RsPct $rsDay $rsTopDay), $rsMade)
        }
        Write-Output '  (A badge made later has fewer "all time" players: read the "past day" column for the game as it is now.)'
    }
}
