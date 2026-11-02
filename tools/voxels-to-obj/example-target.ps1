# Example layout: the Airplanes Target 1 (a tier 1 Brick Toon target) as a micro-brick voxel
# layout, after the game's style drawing References/target-1.png: a wood frame and two posts with tan rope bands, a
# round red-and-white bullseye, grey bolts on the corners, and a grass base with tufts and
# flowers inside a splash of loose bricks. No glow (tier 1).
#
# 1 voxel = 1 micro brick = 0.5 studs. Y is up, the bullseye faces -Z, the bottom centre is
# (0, 0, 0). About 12 studs wide and 16.5 studs tall, like the placeholder.
#
# Make the mesh (writes out/example-target/ next to this file):
#   powershell -NoProfile -ExecutionPolicy Bypass -File voxels_to_obj.ps1 example-target.ps1

$rng = New-Object System.Random 7 # same "random" splash every time
$out = New-Object System.Collections.Generic.List[string]
function Put([string]$line) { $out.Add($line) }

# Colours: the Brick Toon palette (Airplanes docs/ART_STYLE.md)
Put 'color lime #9be22d'
Put 'color green #2fc94a'
Put 'color soil #7a4a26'
Put 'color brown #b0662d'
Put 'color tan #f5d58a'
Put 'color red #f2382c'
Put 'color white #fafaf5'
Put 'color grey #9aa3b2'
Put 'color pink #ff4fb0'
Put 'color yellow #ffd60a'
Put 'color cyan #27c8f5'

# --- Base plate: two soil layers (the lower one tucked in) and a studded grass top -----------
$X0 = -12; $X1 = 11; $Z0 = -8; $Z1 = 7
Put "box $($X0 + 1) 0 $($Z0 + 1) $($X1 - 1) 0 $($Z1 - 1) soil"
Put "box $X0 1 $Z0 $X1 1 $Z1 soil"
Put "box $X0 2 $Z0 $X1 2 $Z1 lime"
for ($x = $X0; $x -le $X1; $x++) {
	for ($z = $Z0; $z -le $Z1; $z++) {
		if ($rng.NextDouble() -lt 0.15) { Put "voxel $x 2 $z green" } # darker grass speckles
	}
}
foreach ($corner in @(@($X0, $Z0), @($X1, $Z0), @($X0, $Z1), @($X1, $Z1))) {
	Put "clear $($corner[0]) 1 $($corner[1]) $($corner[0]) 2 $($corner[1])" # round the corners
}

# --- Splash: loose bricks on the ground around the base, fewer further out --------------------
$splash = @('lime', 'green', 'soil', 'lime', 'green')
for ($x = $X0 - 3; $x -le $X1 + 3; $x++) {
	for ($z = $Z0 - 3; $z -le $Z1 + 3; $z++) {
		$dx = [math]::Max(0, [math]::Max($X0 - $x, $x - $X1))
		$dz = [math]::Max(0, [math]::Max($Z0 - $z, $z - $Z1))
		$edge = [math]::Max($dx, $dz)
		if ($edge -eq 0) { continue }
		$chance = @(0, 0.4, 0.18, 0.07)[$edge]
		if ($rng.NextDouble() -lt $chance) {
			Put "voxel $x 0 $z $($splash[$rng.Next($splash.Count)])"
		}
	}
}

# --- Posts with rope bands ---------------------------------------------------------------------
$BoardY = 11 # bottom of the board
foreach ($px in @(-6, 4)) {
	Put "box $px 3 0 $($px + 1) $($BoardY - 1) 1 brown"
	foreach ($y in @(3, 8)) {
		Put "box $($px - 1) $y -1 $($px + 2) $y 2 tan"
	}
}

# --- Board: a wood frame two bricks wide with tan rope wraps, and the bullseye -----------------
$BX0 = -11; $BX1 = 10; $BY1 = $BoardY + 21
Put "box $BX0 $BoardY -1 $BX1 $BY1 1 brown"
Put "box -1 $BoardY -1 0 $($BoardY + 1) 1 tan" # bottom
Put "box -1 $($BY1 - 1) -1 0 $BY1 1 tan" # top
Put "box $BX0 21 -1 $($BX0 + 1) 22 1 tan" # left
Put "box $($BX1 - 1) 21 -1 $BX1 22 1 tan" # right

# Rings (from the centre out): red, white, red, white, red, and red in the corners.
$CenterY = $BoardY + 11
for ($x = $BX0 + 2; $x -le $BX1 - 2; $x++) {
	for ($y = $BoardY + 2; $y -le $BY1 - 2; $y++) {
		$d = [math]::Sqrt([math]::Pow($x + 0.5, 2) + [math]::Pow($y + 0.5 - $CenterY, 2))
		$band = [math]::Floor($d / 1.8)
		$color = if ($band -lt 5 -and $band % 2 -eq 1) { 'white' } else { 'red' }
		Put "voxel $x $y -1 $color"
	}
}

# Grey bolts on the frame corners, sticking out in front.
foreach ($x in @(($BX0 + 1), ($BX1 - 1))) {
	foreach ($y in @(($BoardY + 1), ($BY1 - 1))) {
		Put "voxel $x $y -2 grey"
	}
}

# --- Grass tufts and flowers on the base --------------------------------------------------------
foreach ($tuft in @(@(-10, -6, 2), @(-9, 4, 3), @(8, 5, 2), @(9, -5, 3), @(-3, 6, 2), @(2, -7, 2))) {
	Put "box $($tuft[0]) 3 $($tuft[1]) $($tuft[0]) $(2 + $tuft[2]) $($tuft[1]) green"
}
foreach ($flower in @(@(-7, -5, 'pink'), @(6, -6, 'yellow'), @(-1, 4, 'cyan'), @(9, 2, 'pink'))) {
	Put "voxel $($flower[0]) 3 $($flower[1]) $($flower[2])"
}

# Where thrown planes aim: the middle of the bullseye, just in front of it.
Put "point HitPoint 0 $CenterY -1.4"

$out
