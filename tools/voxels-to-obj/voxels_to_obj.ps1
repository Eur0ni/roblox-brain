<#
.SYNOPSIS
  Turns a voxel layout into one low-poly Brick Toon mesh for Roblox Studio's 3D Importer:
  an .obj + .mtl and a small palette .png that holds the colours (roblox-brain tools/voxels-to-obj).

.DESCRIPTION
  Input (-Path) is one of:
    - a MagicaVoxel .vox file; emissive (_emit) colours become Neon
    - a voxel list .txt (the format below)
    - a generator .ps1 that outputs voxel-list lines (see example-target.ps1)

  Voxel list format, one command per line, "--" starts a comment. Y is up, the model's front
  faces -Z, and voxel (x, y, z) fills the cube from (x, y, z) to (x+1, y+1, z+1):
    color <name> <#rrggbb> [neon]
    voxel <x> <y> <z> <color>
    box   <x0> <y0> <z0> <x1> <y1> <z1> <color>     filled, both corners included
    clear <x0> <y0> <z0> <x1> <y1> <z1>             removes voxels
    point <Name> <x> <y> <z>                        an attachment point (HitPoint, Grip, TrailLeft...)
  Put the model's bottom centre at (0, 0, 0): that becomes the pivot.

  What it does:
    - drops faces hidden between bricks and merges flat faces of one colour (greedy meshing)
    - adds a cheap stud (6 sides, no bottom) on every open top
    - puts Neon colours in their own objects ("Neon_rrggbb"), so they import as separate MeshParts
    - adds tiny "Point_<Name>" marker objects (and Point_Pivot at the origin)
    - splits any object over -MaxTriangles (Roblox allows 20,000 per mesh)
    - turns the model 180 degrees in the .obj: Studio's 3D Importer turns it 180 degrees back,
      so the front ends up facing -Z (lessons/glb-import-faces-backwards.md: Airplanes' Target 1
      faced away from its pad without this). -NoImporterTurn skips it.
  After importing, run ModelImport.luau in Studio to finish the model (README.md).

.EXAMPLE
  powershell -NoProfile -ExecutionPolicy Bypass -File scripts/voxels_to_obj.ps1 models/src/target1.ps1
  (writes models/out/target1/; an input outside a 'src' folder writes <its folder>/out/<name>/)
#>
param(
	[Parameter(Mandatory = $true, Position = 0)][string]$Path,
	[string]$OutDir = '',
	[double]$BrickSize = 0.5, # studs per micro brick
	[double]$HeightRatio = 1.0, # brick height / width
	[int]$MaxTriangles = 20000,
	[switch]$NoStuds,
	[switch]$NoImporterTurn
)

$ErrorActionPreference = 'Stop'
$Inv = [Globalization.CultureInfo]::InvariantCulture
$StudRadius = 0.3 # in bricks
$StudHeight = 0.18

$Path = (Resolve-Path $Path).Path
$ModelName = [IO.Path]::GetFileNameWithoutExtension($Path)
if (-not $OutDir) {
	# models/src/x.ps1 -> models/out/x/; anything else -> <its folder>/out/x/
	$inputDir = Split-Path $Path -Parent
	$outBase = if ((Split-Path $inputDir -Leaf) -eq 'src') { Join-Path (Split-Path $inputDir -Parent) 'out' } else { Join-Path $inputDir 'out' }
	$OutDir = Join-Path $outBase $ModelName
}
New-Item -ItemType Directory -Force -Path $OutDir | Out-Null

# ------------------------------------------------------------------------------------------
# Reading the layout

$Colors = New-Object System.Collections.Generic.List[object] # { Name, Hex, Neon }
$ColorIndex = @{}
$Voxels = New-Object 'System.Collections.Generic.Dictionary[string,int]'
$Points = New-Object System.Collections.Generic.List[object] # { Name, X, Y, Z }

function Add-Color([string]$name, [string]$hex, [bool]$neon) {
	$hex = $hex.TrimStart('#').ToLower()
	if ($hex -notmatch '^[0-9a-f]{6}$') { throw "Colour '$name' needs a #rrggbb value, got '$hex'" }
	$ColorIndex[$name] = $Colors.Count
	$Colors.Add([pscustomobject]@{ Name = $name; Hex = $hex; Neon = $neon })
}

function Set-Voxel([int]$x, [int]$y, [int]$z, [int]$color) {
	$Voxels["$x,$y,$z"] = $color
}

function Get-ColorId([string]$name, [string]$line) {
	if (-not $ColorIndex.ContainsKey($name)) { throw "Unknown colour '$name' in: $line" }
	return [int]$ColorIndex[$name]
}

function Read-VoxelList([string[]]$lines) {
	foreach ($raw in $lines) {
		$line = ($raw -replace '--.*$', '').Trim()
		if (-not $line) { continue }
		$p = $line -split '\s+'
		switch ($p[0]) {
			'color' { Add-Color $p[1] $p[2] ($p.Count -gt 3 -and $p[3] -eq 'neon') }
			'voxel' { Set-Voxel ([int]$p[1]) ([int]$p[2]) ([int]$p[3]) (Get-ColorId $p[4] $raw) }
			'box' {
				$c = Get-ColorId $p[7] $raw
				$x0 = [math]::Min([int]$p[1], [int]$p[4]); $x1 = [math]::Max([int]$p[1], [int]$p[4])
				$y0 = [math]::Min([int]$p[2], [int]$p[5]); $y1 = [math]::Max([int]$p[2], [int]$p[5])
				$z0 = [math]::Min([int]$p[3], [int]$p[6]); $z1 = [math]::Max([int]$p[3], [int]$p[6])
				for ($x = $x0; $x -le $x1; $x++) { for ($y = $y0; $y -le $y1; $y++) { for ($z = $z0; $z -le $z1; $z++) { Set-Voxel $x $y $z $c } } }
			}
			'clear' {
				$x0 = [math]::Min([int]$p[1], [int]$p[4]); $x1 = [math]::Max([int]$p[1], [int]$p[4])
				$y0 = [math]::Min([int]$p[2], [int]$p[5]); $y1 = [math]::Max([int]$p[2], [int]$p[5])
				$z0 = [math]::Min([int]$p[3], [int]$p[6]); $z1 = [math]::Max([int]$p[3], [int]$p[6])
				for ($x = $x0; $x -le $x1; $x++) { for ($y = $y0; $y -le $y1; $y++) { for ($z = $z0; $z -le $z1; $z++) { [void]$Voxels.Remove("$x,$y,$z") } } }
			}
			'point' {
				$Points.Add([pscustomobject]@{ Name = $p[1]; X = [double]::Parse($p[2], $Inv); Y = [double]::Parse($p[3], $Inv); Z = [double]::Parse($p[4], $Inv) })
			}
			default { throw "Line not understood: $raw" }
		}
	}
}

function Read-Vox([string]$file) {
	$reader = New-Object IO.BinaryReader([IO.File]::OpenRead($file))
	try {
		$magic = [Text.Encoding]::ASCII.GetString($reader.ReadBytes(4))
		if ($magic -ne 'VOX ') { throw "$file is not a MagicaVoxel .vox file" }
		[void]$reader.ReadInt32() # version
		$models = New-Object System.Collections.Generic.List[object]
		$rgba = $null
		$emit = @{}
		while ($reader.BaseStream.Position -lt $reader.BaseStream.Length) {
			$id = [Text.Encoding]::ASCII.GetString($reader.ReadBytes(4))
			$content = $reader.ReadInt32()
			[void]$reader.ReadInt32() # children size: children follow as normal chunks
			$start = $reader.BaseStream.Position
			switch ($id) {
				'XYZI' {
					$n = $reader.ReadInt32()
					$list = New-Object 'System.Collections.Generic.List[byte[]]'
					for ($i = 0; $i -lt $n; $i++) { $list.Add($reader.ReadBytes(4)) }
					$models.Add($list)
				}
				'RGBA' { $rgba = $reader.ReadBytes(1024) }
				'MATL' {
					$matId = $reader.ReadInt32()
					$count = $reader.ReadInt32()
					for ($i = 0; $i -lt $count; $i++) {
						$key = [Text.Encoding]::ASCII.GetString($reader.ReadBytes($reader.ReadInt32()))
						$value = [Text.Encoding]::ASCII.GetString($reader.ReadBytes($reader.ReadInt32()))
						if ($key -eq '_type' -and $value -eq '_emit') { $emit[$matId] = $true }
					}
				}
			}
			$reader.BaseStream.Position = $start + $content
		}
	} finally {
		$reader.Close()
	}
	if ($models.Count -eq 0) { throw "$file has no voxels" }
	if ($models.Count -gt 1) { Write-Warning "$file has $($models.Count) models; only the first one is used" }
	if (-not $rgba) { throw "$file has no colour palette (save it again in MagicaVoxel)" }

	# MagicaVoxel is Z-up; Roblox is Y-up. (x, y, z) -> (x, z, -y-1) keeps the shape un-mirrored.
	$cells = foreach ($v in $models[0]) { , @([int]$v[0], [int]$v[2], (-[int]$v[1] - 1), [int]$v[3]) }
	$xs = $cells | ForEach-Object { $_[0] }; $ys = $cells | ForEach-Object { $_[1] }; $zs = $cells | ForEach-Object { $_[2] }
	$dx = - [math]::Floor((($xs | Measure-Object -Minimum).Minimum + ($xs | Measure-Object -Maximum).Maximum + 1) / 2)
	$dy = - ($ys | Measure-Object -Minimum).Minimum
	$dz = - [math]::Floor((($zs | Measure-Object -Minimum).Minimum + ($zs | Measure-Object -Maximum).Maximum + 1) / 2)
	foreach ($c in $cells) {
		$index = $c[3]
		$name = "c$index"
		if (-not $ColorIndex.ContainsKey($name)) {
			$o = ($index - 1) * 4
			Add-Color $name ('{0:x2}{1:x2}{2:x2}' -f $rgba[$o], $rgba[$o + 1], $rgba[$o + 2]) ([bool]$emit[$index])
		}
		Set-Voxel ($c[0] + $dx) ($c[1] + $dy) ($c[2] + $dz) $ColorIndex[$name]
	}
}

switch ([IO.Path]::GetExtension($Path).ToLower()) {
	'.vox' { Read-Vox $Path }
	'.ps1' { Read-VoxelList ([string[]](& $Path)) }
	default { Read-VoxelList ([string[]](Get-Content $Path)) }
}
if ($Voxels.Count -eq 0) { throw 'The layout has no voxels.' }
Write-Host ("{0}: {1} bricks, {2} colours" -f $ModelName, $Voxels.Count, $Colors.Count)

# ------------------------------------------------------------------------------------------
# A dense grid, so neighbour checks are fast

$min = @([int]::MaxValue, [int]::MaxValue, [int]::MaxValue)
$max = @([int]::MinValue, [int]::MinValue, [int]::MinValue)
$parsed = New-Object System.Collections.Generic.List[int[]]
foreach ($entry in $Voxels.GetEnumerator()) {
	$k = $entry.Key.Split(',')
	$cell = [int[]]@([int]$k[0], [int]$k[1], [int]$k[2], $entry.Value)
	$parsed.Add($cell)
	for ($a = 0; $a -lt 3; $a++) {
		if ($cell[$a] -lt $min[$a]) { $min[$a] = $cell[$a] }
		if ($cell[$a] -gt $max[$a]) { $max[$a] = $cell[$a] }
	}
}
$dims = @(($max[0] - $min[0] + 1), ($max[1] - $min[1] + 1), ($max[2] - $min[2] + 1))
$stride = @(($dims[1] * $dims[2]), $dims[2], 1)
$grid = New-Object 'int[]' ($dims[0] * $dims[1] * $dims[2])
foreach ($cell in $parsed) {
	$grid[($cell[0] - $min[0]) * $stride[0] + ($cell[1] - $min[1]) * $stride[1] + ($cell[2] - $min[2])] = $cell[3] + 1
}

# ------------------------------------------------------------------------------------------
# Building the faces

# One primitive = a flat polygon (3-6 corners, in bricks) in one colour, facing `Normal`.
$Prims = New-Object System.Collections.Generic.List[object]

function Get-ObjectName([int]$color) {
	$c = $Colors[$color]
	if ($c.Neon) { return 'Neon_' + $c.Hex }
	return 'Body'
}

function Add-Prim([double[][]]$corners, [double[]]$normal, [int]$color) {
	# Make the corners go round counter-clockwise when seen from the front.
	$a = $corners[0]; $b = $corners[1]; $c = $corners[2]
	$u = @(($b[0] - $a[0]), ($b[1] - $a[1]), ($b[2] - $a[2]))
	$v = @(($c[0] - $a[0]), ($c[1] - $a[1]), ($c[2] - $a[2]))
	$cross = @(($u[1] * $v[2] - $u[2] * $v[1]), ($u[2] * $v[0] - $u[0] * $v[2]), ($u[0] * $v[1] - $u[1] * $v[0]))
	if ($cross[0] * $normal[0] + $cross[1] * $normal[1] + $cross[2] * $normal[2] -lt 0) {
		[array]::Reverse($corners)
	}
	$sum = 0.0
	foreach ($p in $corners) { $sum += $p[0] }
	$Prims.Add([pscustomobject]@{
			Object = (Get-ObjectName $color)
			Corners = $corners
			Normal = $normal
			Color = $color
			SortX = $sum / $corners.Count
		})
}

# Greedy meshing: for each of the 6 directions and each slice, find the visible faces and merge
# same-coloured neighbours into big rectangles.
for ($d = 0; $d -lt 3; $d++) {
	$u = ($d + 1) % 3
	$v = ($d + 2) % 3
	$du = $dims[$u]; $dv = $dims[$v]; $dd = $dims[$d]
	$su = $stride[$u]; $sv = $stride[$v]; $sd = $stride[$d]
	foreach ($s in @(-1, 1)) {
		$normal = [double[]]@(0, 0, 0); $normal[$d] = $s
		for ($i = 0; $i -lt $dd; $i++) {
			$mask = New-Object 'int[]' ($du * $dv)
			$hasNeighbourSlice = ($i + $s -ge 0) -and ($i + $s -lt $dd)
			$any = $false
			for ($a = 0; $a -lt $du; $a++) {
				for ($b = 0; $b -lt $dv; $b++) {
					$index = $a * $su + $b * $sv + $i * $sd
					$c = $grid[$index]
					if ($c -ne 0) {
						if (-not $hasNeighbourSlice -or $grid[$index + $s * $sd] -eq 0) {
							$mask[$a * $dv + $b] = $c
							$any = $true
						}
					}
				}
			}
			if (-not $any) { continue }
			$plane = $i + $min[$d] + $(if ($s -gt 0) { 1 } else { 0 })
			for ($a = 0; $a -lt $du; $a++) {
				for ($b = 0; $b -lt $dv; $b++) {
					$c = $mask[$a * $dv + $b]
					if ($c -eq 0) { continue }
					$h = 1
					while ($b + $h -lt $dv -and $mask[$a * $dv + $b + $h] -eq $c) { $h++ }
					$w = 1
					:grow while ($a + $w -lt $du) {
						for ($k = 0; $k -lt $h; $k++) {
							if ($mask[($a + $w) * $dv + $b + $k] -ne $c) { break grow }
						}
						$w++
					}
					for ($x = 0; $x -lt $w; $x++) { for ($y = 0; $y -lt $h; $y++) { $mask[($a + $x) * $dv + $b + $y] = 0 } }
					$corners = foreach ($pair in @(@(0, 0), @($w, 0), @($w, $h), @(0, $h))) {
						$p = [double[]]@(0, 0, 0)
						$p[$d] = $plane
						$p[$u] = $a + $pair[0] + $min[$u]
						$p[$v] = $b + $pair[1] + $min[$v]
						, $p
					}
					Add-Prim ([double[][]]$corners) $normal ($c - 1)
				}
			}
		}
	}
}
$faceCount = $Prims.Count

# Studs: a low six-sided stud (no bottom) on every brick whose top is open.
$studCount = 0
if (-not $NoStuds) {
	$angles = 0..5 | ForEach-Object { $_ * [math]::PI / 3 }
	foreach ($cell in $parsed) {
		$gx = $cell[0] - $min[0]; $gy = $cell[1] - $min[1]; $gz = $cell[2] - $min[2]
		if ($gy + 1 -lt $dims[1] -and $grid[$gx * $stride[0] + ($gy + 1) * $stride[1] + $gz] -ne 0) { continue }
		$cx = $cell[0] + 0.5; $cz = $cell[2] + 0.5; $y0 = $cell[1] + 1; $y1 = $y0 + $StudHeight
		$ring = foreach ($t in $angles) { , @(($cx + $StudRadius * [math]::Cos($t)), ($cz + $StudRadius * [math]::Sin($t))) }
		for ($k = 0; $k -lt 6; $k++) {
			$p = $ring[$k]; $q = $ring[($k + 1) % 6]
			$mid = ($k + 0.5) * [math]::PI / 3
			Add-Prim ([double[][]]@(@($p[0], $y0, $p[1]), @($q[0], $y0, $q[1]), @($q[0], $y1, $q[1]), @($p[0], $y1, $p[1]))) ([double[]]@([math]::Cos($mid), 0, [math]::Sin($mid))) $cell[3]
		}
		Add-Prim ([double[][]]($ring | ForEach-Object { , @($_[0], $y1, $_[1]) })) ([double[]]@(0, 1, 0)) $cell[3]
		$studCount++
	}
}

# Marker points (Point_Pivot at the origin unless the layout sets one).
if (-not ($Points | Where-Object { $_.Name -eq 'Pivot' })) {
	$Points.Insert(0, [pscustomobject]@{ Name = 'Pivot'; X = 0.0; Y = 0.0; Z = 0.0 })
}

# ------------------------------------------------------------------------------------------
# Grouping into objects (and splitting big ones)

function Get-Triangles($prim) { return $prim.Corners.Count - 2 }

$objects = [ordered]@{}
foreach ($group in ($Prims | Group-Object Object | Sort-Object { if ($_.Name -eq 'Body') { 0 } else { 1 } }, Name)) {
	$total = 0
	foreach ($prim in $group.Group) { $total += Get-Triangles $prim }
	if ($total -le $MaxTriangles) {
		$objects[$group.Name] = $group.Group
		continue
	}
	# Too big for one Roblox mesh: cut it into slices from left to right.
	$parts = [math]::Ceiling($total / ($MaxTriangles * 0.95))
	$target = $total / $parts
	$index = 1; $count = 0
	$current = New-Object System.Collections.Generic.List[object]
	foreach ($prim in ($group.Group | Sort-Object SortX)) {
		if ($count -ge $target -and $index -lt $parts) {
			$objects["$($group.Name)_$index"] = $current
			$current = New-Object System.Collections.Generic.List[object]
			$index++; $count = 0
		}
		$current.Add($prim); $count += Get-Triangles $prim
	}
	$objects["$($group.Name)_$index"] = $current
	Write-Warning "$($group.Name) has $total triangles; split into $parts meshes"
}

# ------------------------------------------------------------------------------------------
# Writing the palette PNG, the .mtl and the .obj

Add-Type -AssemblyName System.Drawing
$Block = 16 # pixels per colour
$Columns = 16
$rows = [math]::Ceiling($Colors.Count / $Columns)
$width = $Block * $Columns
$height = $Block * $rows
$bitmap = New-Object System.Drawing.Bitmap($width, $height)
$graphics = [System.Drawing.Graphics]::FromImage($bitmap)
for ($i = 0; $i -lt $Colors.Count; $i++) {
	$hex = $Colors[$i].Hex
	$color = [System.Drawing.Color]::FromArgb([Convert]::ToInt32($hex.Substring(0, 2), 16), [Convert]::ToInt32($hex.Substring(2, 2), 16), [Convert]::ToInt32($hex.Substring(4, 2), 16))
	$brush = New-Object System.Drawing.SolidBrush($color)
	$graphics.FillRectangle($brush, ($i % $Columns) * $Block, [math]::Floor($i / $Columns) * $Block, $Block, $Block)
	$brush.Dispose()
}
$graphics.Dispose()
$pngName = "$ModelName`_palette.png"
$bitmap.Save((Join-Path $OutDir $pngName), [System.Drawing.Imaging.ImageFormat]::Png)
$bitmap.Dispose()

function F([double]$value) { return $value.ToString('0.#####', $Inv) }

$mtl = New-Object System.Text.StringBuilder
[void]$mtl.AppendLine("# Made by scripts/voxels_to_obj.ps1")
[void]$mtl.AppendLine("newmtl Bricks")
[void]$mtl.AppendLine("Kd 1 1 1")
[void]$mtl.AppendLine("map_Kd $pngName")
foreach ($c in ($Colors | Where-Object Neon)) {
	$r = [Convert]::ToInt32($c.Hex.Substring(0, 2), 16) / 255; $g = [Convert]::ToInt32($c.Hex.Substring(2, 2), 16) / 255; $b = [Convert]::ToInt32($c.Hex.Substring(4, 2), 16) / 255
	[void]$mtl.AppendLine("newmtl Neon_$($c.Hex)")
	[void]$mtl.AppendLine("Kd $(F $r) $(F $g) $(F $b)")
	[void]$mtl.AppendLine("map_Kd $pngName")
}
[IO.File]::WriteAllText((Join-Path $OutDir "$ModelName.mtl"), $mtl.ToString())

$obj = New-Object System.Text.StringBuilder
[void]$obj.AppendLine("# $ModelName, made by scripts/voxels_to_obj.ps1 from $([IO.Path]::GetFileName($Path))")
[void]$obj.AppendLine("# 1 brick = $(F $BrickSize) studs. Import with Studio's 3D Importer (scale unit: studs).")
[void]$obj.AppendLine("mtllib $ModelName.mtl")
for ($i = 0; $i -lt $Colors.Count; $i++) {
	$uu = (($i % $Columns) * $Block + $Block / 2) / $width
	$vv = 1 - (([math]::Floor($i / $Columns)) * $Block + $Block / 2) / $height
	[void]$obj.AppendLine("vt $(F $uu) $(F $vv)")
}
$normalIndex = @{}
$normalCount = 0
# 180 degrees around Y for the importer (see the top): x -> -x, z -> -z, for points and normals.
$Turn = if ($NoImporterTurn) { 1.0 } else { -1.0 }
function Get-NormalIndex([double[]]$n) {
	$n = [double[]]@(($n[0] * $Turn), $n[1], ($n[2] * $Turn))
	$key = '{0},{1},{2}' -f (F $n[0]), (F $n[1]), (F $n[2])
	if (-not $normalIndex.ContainsKey($key)) {
		$script:normalCount++
		$normalIndex[$key] = $script:normalCount
		[void]$obj.AppendLine("vn $(F $n[0]) $(F $n[1]) $(F $n[2])")
	}
	return $normalIndex[$key]
}

$vertexBase = 0
$scaleY = $BrickSize * $HeightRatio
$report = New-Object System.Collections.Generic.List[string]
$totalTriangles = 0
function Write-Object([string]$name, [string]$material, $faces) {
	$vertexKeys = @{}
	$vertexLines = New-Object System.Text.StringBuilder
	$faceLines = New-Object System.Text.StringBuilder
	$count = 0
	$triangles = 0
	foreach ($prim in $faces) {
		$ids = foreach ($p in $prim.Corners) {
			$key = '{0},{1},{2}' -f (F ($p[0] * $BrickSize * $Turn)), (F ($p[1] * $scaleY)), (F ($p[2] * $BrickSize * $Turn))
			if (-not $vertexKeys.ContainsKey($key)) {
				$count++
				$vertexKeys[$key] = $script:vertexBase + $count
				[void]$vertexLines.AppendLine("v " + $key.Replace(',', ' '))
			}
			$vertexKeys[$key]
		}
		$t = $prim.Color + 1
		$n = Get-NormalIndex $prim.Normal
		for ($k = 1; $k -lt $ids.Count - 1; $k++) {
			[void]$faceLines.AppendLine("f $($ids[0])/$t/$n $($ids[$k])/$t/$n $($ids[$k + 1])/$t/$n")
			$triangles++
		}
	}
	[void]$obj.AppendLine("o $name")
	[void]$obj.AppendLine("g $name")
	[void]$obj.Append($vertexLines.ToString())
	[void]$obj.AppendLine("usemtl $material")
	[void]$obj.Append($faceLines.ToString())
	$script:vertexBase += $count
	$script:totalTriangles += $triangles
	$report.Add(('  {0,-22} {1,6} triangles' -f $name, $triangles))
}

foreach ($name in $objects.Keys) {
	$material = if ($name -like 'Neon_*') { ($name -replace '_\d+$', '') } else { 'Bricks' }
	Write-Object $name $material $objects[$name]
}
# Marker points: tiny cubes (0.1 studs) that tools/ModelImport turns into attachments.
$half = 0.05 / $BrickSize
foreach ($point in $Points) {
	# (Not "$prims": PowerShell names ignore case, so that would replace the $Prims list.)
	$markerFaces = foreach ($axis in 0..2) {
		foreach ($sign in @(-1, 1)) {
			$u = ($axis + 1) % 3; $v = ($axis + 2) % 3
			$corners = foreach ($pair in @(@(-1, -1), @(1, -1), @(1, 1), @(-1, 1))) {
				$p = [double[]]@($point.X, $point.Y, $point.Z)
				$p[$axis] += $sign * $half
				$p[$u] += $pair[0] * $half
				$p[$v] += $pair[1] * $half
				, $p
			}
			$normal = [double[]]@(0, 0, 0); $normal[$axis] = $sign
			$before = $Prims.Count
			Add-Prim ([double[][]]$corners) $normal 0
			$Prims[$before]
		}
	}
	Write-Object "Point_$($point.Name)" 'Bricks' $markerFaces
}

$objPath = Join-Path $OutDir "$ModelName.obj"
[IO.File]::WriteAllText($objPath, $obj.ToString())

Write-Host ("  {0} merged faces, {1} studs" -f $faceCount, $studCount)
$report | ForEach-Object { Write-Host $_ }
Write-Host ("  total {0} triangles (Roblox allows {1} per mesh)" -f $totalTriangles, $MaxTriangles)
$size = @((($max[0] - $min[0] + 1) * $BrickSize), (($max[1] - $min[1] + 1) * $scaleY), (($max[2] - $min[2] + 1) * $BrickSize))
Write-Host ("  size {0} x {1} x {2} studs" -f (F $size[0]), (F $size[1]), (F $size[2]))
Write-Host "Wrote $objPath (+ .mtl and $pngName)"
