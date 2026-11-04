<#
.SYNOPSIS
    Gets a three.js / Blender .glb model ready for Studio's Import 3D (docs/ASSETS.md).

.DESCRIPTION
    Studio's importer drops plain material colours (roblox-brain lessons/glb-import-loses-colours),
    so this script writes the colour into each piece's name, for tools/ModelImport to paint back:
    - a piece with a glowing (emissive) material is named "<name>_Neon_rrggbb"
    - every other piece is named "<name>_C_rrggbb"
    - a piece coloured by vertex colours (COLOR_0, like Target 5's) is split into one piece per
      colour first ("<name>_1", "<name>_2", ...), each taking its vertex colour; grey vertex
      colours are only shading (Target 2's) and keep the material colour
    Colours are turned from the file's linear colours into normal (sRGB) hex, and snapped to the
    nearest Palette.luau colour when one is very close (-Palette, a Luau file with
    Name = hex("#rrggbb") lines; default src/shared/World/Palette.luau). Run it from the game folder.
    It also:
    - scales the model (default 0.5: one brick of 1 unit in the file becomes a 0.5-stud micro
      brick, like Target 1)
    - adds tiny "Point_<Name>" marker pieces: Point_Pivot at the origin (the bottom centre) and
      Point_HitPoint in the front middle of the glowing pieces (the bullseye), unless -Points sets
      them. An empty node in the file that is only moved (three.js's "HitPoint") becomes that
      marker too. ModelImport turns the markers into attachments and the pivot.
    The model's front must face +Z in the file (glTF's front): the importer turns it to -Z.

.EXAMPLE
    powershell -NoProfile -ExecutionPolicy Bypass -File scripts/prep_glb.ps1 models/src/target2.glb
    Writes models/out/target2/target2.glb. Then Import 3D it and run ModelImport.target("blue").

.EXAMPLE
    ... -File scripts/prep_glb.ps1 models/src/target3.glb -Scale 0.5 -Points "HitPoint=0,18,-1.8"
    Points are in the file's units (before scaling), "Name=x,y,z", several separated by ";".
#>
param(
	[Parameter(Mandatory = $true, Position = 0)][string]$In,
	[string]$Out = '',
	[double]$Scale = 0.5,
	[string]$Points = '',
	[switch]$NoAutoHitPoint,
	[string]$Palette = 'src/shared/World/Palette.luau'
)

$ErrorActionPreference = 'Stop'
$inv = [Globalization.CultureInfo]::InvariantCulture
# Run it from the game folder: the output and the palette are found from there.
$root = (Get-Location).Path

$inPath = (Resolve-Path $In).Path
$base = [IO.Path]::GetFileNameWithoutExtension($inPath)
if ($Out -eq '') { $Out = Join-Path $root "models/out/$base/$base.glb" }
$outDir = Split-Path -Parent $Out
if (-not (Test-Path $outDir)) { New-Item -ItemType Directory -Force $outDir | Out-Null }

# --- Read the .glb (12-byte header, JSON chunk, BIN chunk) ---------------------------------------
$bytes = [IO.File]::ReadAllBytes($inPath)
if ([BitConverter]::ToUInt32($bytes, 0) -ne 0x46546C67) { throw "$In is not a .glb file." }
$jsonLength = [BitConverter]::ToUInt32($bytes, 12)
$gltf = [Text.Encoding]::UTF8.GetString($bytes, 20, $jsonLength) | ConvertFrom-Json
$binHeader = 20 + $jsonLength
$binLength = [BitConverter]::ToUInt32($bytes, $binHeader)
$bin = New-Object byte[] $binLength
[Array]::Copy($bytes, $binHeader + 8, $bin, 0, $binLength)

function Get-Prop($object, [string]$name) {
	if ($null -eq $object) { return $null }
	$p = $object.PSObject.Properties[$name]
	if ($p) { return $p.Value }
	return $null
}
function Set-Prop($object, [string]$name, $value) {
	if ($object.PSObject.Properties[$name]) { $object.$name = $value }
	else { $object | Add-Member -NotePropertyName $name -NotePropertyValue $value }
}

foreach ($nodeIndex in @($gltf.scenes[[int](Get-Prop $gltf 'scene')].nodes)) {
	# A plain scale on the top node (three.js exports often have one, like 0.008) is dropped:
	# -Scale sets the size instead.
	$top = $gltf.nodes[[int]$nodeIndex]
	$matrix = Get-Prop $top 'matrix'
	if ($matrix) {
		$m = @($matrix | ForEach-Object { [double]$_ })
		$plain = ($m[0] -eq $m[5]) -and ($m[0] -eq $m[10]) -and ($m[15] -eq 1)
		foreach ($k in 1, 2, 3, 4, 6, 7, 8, 9, 11, 12, 13, 14) { if ($m[$k] -ne 0) { $plain = $false } }
		if (-not $plain) { throw "The top node '$($top.name)' is moved or turned. Apply its transform before exporting." }
		Write-Host "Dropped the file's own scale ($($m[0])) on '$($top.name)'; using -Scale $Scale."
		$top.PSObject.Properties.Remove('matrix')
	}
	$s = Get-Prop $top 'scale'
	if ($s) {
		Write-Host "Dropped the file's own scale ($($s -join ', ')) on '$($top.name)'; using -Scale $Scale."
		$top.PSObject.Properties.Remove('scale')
	}
}
# --- Bake moved/turned pieces -------------------------------------------------------------------
# three.js exports loose bricks (the splash) as pieces with their own move and turn, often sharing
# one mesh. Each such piece gets its own copy of the mesh with the move and turn built in.
function Get-NodeMatrix($node) {
	$matrix = Get-Prop $node 'matrix'
	if ($matrix) { return @($matrix | ForEach-Object { [double]$_ }) }
	$t = Get-Prop $node 'translation'; if (-not $t) { $t = @(0, 0, 0) }
	$q = Get-Prop $node 'rotation'; if (-not $q) { $q = @(0, 0, 0, 1) }
	$s = Get-Prop $node 'scale'; if (-not $s) { $s = @(1, 1, 1) }
	$x = [double]$q[0]; $y = [double]$q[1]; $z = [double]$q[2]; $w = [double]$q[3]
	$r = @(
		(1 - 2 * ($y * $y + $z * $z)), (2 * ($x * $y + $z * $w)), (2 * ($x * $z - $y * $w)),
		(2 * ($x * $y - $z * $w)), (1 - 2 * ($x * $x + $z * $z)), (2 * ($y * $z + $x * $w)),
		(2 * ($x * $z + $y * $w)), (2 * ($y * $z - $x * $w)), (1 - 2 * ($x * $x + $y * $y))
	)
	return @(
		($r[0] * $s[0]), ($r[1] * $s[0]), ($r[2] * $s[0]), 0,
		($r[3] * $s[1]), ($r[4] * $s[1]), ($r[5] * $s[1]), 0,
		($r[6] * $s[2]), ($r[7] * $s[2]), ($r[8] * $s[2]), 0,
		[double]$t[0], [double]$t[1], [double]$t[2], 1
	)
}
$extra = New-Object System.Collections.Generic.List[byte]
function Copy-Vec3([int]$accIndex, [double[]]$m, [bool]$isNormal) {
	# Copies a VEC3 float accessor through the matrix (normals: turned only, kept 1 long) and
	# returns the new accessor's index. The new data goes after the file's binary data.
	$acc = $gltf.accessors[$accIndex]
	$view = $gltf.bufferViews[[int]$acc.bufferView]
	$stride = Get-Prop $view 'byteStride'; if (-not $stride) { $stride = 12 }
	$start = [int](Get-Prop $view 'byteOffset') + [int](Get-Prop $acc 'byteOffset')
	while (($bin.Length + $extra.Count) % 4 -ne 0) { $extra.Add(0) }
	$offset = $bin.Length + $extra.Count
	$mn = @(1e30, 1e30, 1e30); $mx = @(-1e30, -1e30, -1e30)
	for ($i = 0; $i -lt [int]$acc.count; $i++) {
		$o = $start + $i * $stride
		$x = [BitConverter]::ToSingle($bin, $o); $y = [BitConverter]::ToSingle($bin, $o + 4); $z = [BitConverter]::ToSingle($bin, $o + 8)
		$v = @(($m[0] * $x + $m[4] * $y + $m[8] * $z), ($m[1] * $x + $m[5] * $y + $m[9] * $z), ($m[2] * $x + $m[6] * $y + $m[10] * $z))
		if ($isNormal) {
			$len = [math]::Sqrt($v[0] * $v[0] + $v[1] * $v[1] + $v[2] * $v[2]); if ($len -gt 0) { $v = @(($v[0] / $len), ($v[1] / $len), ($v[2] / $len)) }
		} else {
			$v = @(($v[0] + $m[12]), ($v[1] + $m[13]), ($v[2] + $m[14]))
		}
		for ($k = 0; $k -lt 3; $k++) {
			$extra.AddRange([BitConverter]::GetBytes([single]$v[$k]))
			$mn[$k] = [math]::Min($mn[$k], $v[$k]); $mx[$k] = [math]::Max($mx[$k], $v[$k])
		}
	}
	$gltf.bufferViews += [pscustomobject]@{ buffer = 0; byteOffset = $offset; byteLength = [int]$acc.count * 12; target = 34962 }
	$new = [pscustomobject]@{ bufferView = $gltf.bufferViews.Count - 1; componentType = 5126; count = [int]$acc.count; type = 'VEC3' }
	if (-not $isNormal) { $new | Add-Member -NotePropertyName min -NotePropertyValue $mn; $new | Add-Member -NotePropertyName max -NotePropertyValue $mx }
	$gltf.accessors += $new
	return $gltf.accessors.Count - 1
}
$baked = 0
foreach ($node in $gltf.nodes) {
	$mi = Get-Prop $node 'mesh'
	if ($null -eq $mi -or (Get-Prop $node 'children')) { continue }
	if (-not ((Get-Prop $node 'matrix') -or (Get-Prop $node 'translation') -or (Get-Prop $node 'rotation') -or (Get-Prop $node 'scale'))) { continue }
	$m = Get-NodeMatrix $node
	$det = $m[0] * ($m[5] * $m[10] - $m[9] * $m[6]) - $m[4] * ($m[1] * $m[10] - $m[9] * $m[2]) + $m[8] * ($m[1] * $m[6] - $m[5] * $m[2])
	if ($det -le 0) { throw "Node '$($node.name)' is mirrored. Apply its transform before exporting." }
	$prims = @()
	foreach ($prim in $gltf.meshes[[int]$mi].primitives) {
		$attrs = [pscustomobject]@{ POSITION = (Copy-Vec3 ([int]$prim.attributes.POSITION) $m $false) }
		$normal = Get-Prop $prim.attributes 'NORMAL'
		if ($null -ne $normal) { $attrs | Add-Member -NotePropertyName NORMAL -NotePropertyValue (Copy-Vec3 ([int]$normal) $m $true) }
		$copy = [pscustomobject]@{ attributes = $attrs }
		foreach ($key in 'indices', 'material', 'mode') { $val = Get-Prop $prim $key; if ($null -ne $val) { $copy | Add-Member -NotePropertyName $key -NotePropertyValue $val } }
		$prims += $copy
	}
	$gltf.meshes += [pscustomobject]@{ name = $node.name; primitives = $prims }
	$node.mesh = $gltf.meshes.Count - 1
	foreach ($key in 'matrix', 'translation', 'rotation', 'scale') { $node.PSObject.Properties.Remove($key) }
	$baked++
}
if ($baked -gt 0) {
	$bin = [byte[]]($bin + $extra.ToArray())
	Write-Host "Baked the move/turn of $baked pieces into their meshes."
}

# An empty node (no mesh) that is only moved, like three.js's "HitPoint", is a marker point: it
# becomes a Point_<Name> marker (below) and is taken out of the model.
$fileMarkers = [ordered]@{}
for ($ni = 0; $ni -lt $gltf.nodes.Count; $ni++) {
	$node = $gltf.nodes[$ni]
	if ($null -ne (Get-Prop $node 'mesh') -or (Get-Prop $node 'children')) { continue }
	$t = $null
	$matrix = Get-Prop $node 'matrix'
	if ($matrix) {
		$m = @($matrix | ForEach-Object { [double]$_ })
		$identity = @(1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0)
		$onlyMoved = $m[15] -eq 1
		for ($k = 0; $k -lt 12; $k++) { if ($m[$k] -ne $identity[$k]) { $onlyMoved = $false } }
		if ($onlyMoved) { $t = @($m[12], $m[13], $m[14]) }
	} elseif (-not (Get-Prop $node 'rotation') -and -not (Get-Prop $node 'scale')) {
		$t = Get-Prop $node 'translation'
		if (-not $t) { $t = @(0.0, 0.0, 0.0) }
	}
	if ($null -eq $t -or -not $node.name) { continue }
	$fileMarkers[[string]$node.name] = @($t | ForEach-Object { [double]$_ * $Scale })
	foreach ($key in 'matrix', 'translation') { $node.PSObject.Properties.Remove($key) }
	foreach ($other in $gltf.nodes) {
		$kids = Get-Prop $other 'children'
		if ($kids) { Set-Prop $other 'children' @($kids | Where-Object { [int]$_ -ne $ni }) }
	}
	foreach ($scene in $gltf.scenes) { $scene.nodes = @($scene.nodes | Where-Object { [int]$_ -ne $ni }) }
	Write-Host "Marker '$($node.name)' from the file."
}
foreach ($node in $gltf.nodes) {
	if ($fileMarkers.Contains([string]$node.name) -and $null -eq (Get-Prop $node 'mesh')) { continue }
	if ((Get-Prop $node 'rotation') -or (Get-Prop $node 'matrix') -or (Get-Prop $node 'scale') -or (Get-Prop $node 'translation')) {
		throw "Node '$($node.name)' has its own move/turn/scale. Apply the transforms before exporting (this script expects plain pieces)."
	}
}

# --- Colours ------------------------------------------------------------------------------------
function ConvertTo-Srgb([double]$c) {
	if ($c -le 0.0031308) { $v = 12.92 * $c } else { $v = 1.055 * [math]::Pow($c, 1 / 2.4) - 0.055 }
	# 0.0 and 1.0, not 0 and 1: with whole numbers PowerShell picks Math.Min(int, int) and rounds.
	return [int][math]::Round([math]::Max([double]0.0, [math]::Min([double]1.0, $v)) * 255)
}
$paletteColours = @() # not $palette: PowerShell names ignore case, so that would be -Palette
$palettePath = if ([IO.Path]::IsPathRooted($Palette)) { $Palette } else { Join-Path $root $Palette }
$paletteText = ''
if (Test-Path $palettePath) { $paletteText = Get-Content -Raw $palettePath }
else { Write-Host "No palette at ${palettePath}: colours are kept as they are, not snapped." }
foreach ($m in [regex]::Matches($paletteText,'(\w+)\s*=\s*hex\("#([0-9a-fA-F]{6})"\)')) {
	$h = $m.Groups[2].Value
	$paletteColours += [pscustomobject]@{ Name = $m.Groups[1].Value; R = [Convert]::ToInt32($h.Substring(0, 2), 16); G = [Convert]::ToInt32($h.Substring(2, 2), 16); B = [Convert]::ToInt32($h.Substring(4, 2), 16) }
}
function Get-Hex([double[]]$linear) {
	$r = ConvertTo-Srgb $linear[0]; $g = ConvertTo-Srgb $linear[1]; $b = ConvertTo-Srgb $linear[2]
	$best = $null; $bestDistance = 13
	foreach ($p in $paletteColours) {
		$d = [math]::Abs($p.R - $r) + [math]::Abs($p.G - $g) + [math]::Abs($p.B - $b)
		if ($d -lt $bestDistance) { $best = $p; $bestDistance = $d }
	}
	if ($best) { $r = $best.R; $g = $best.G; $b = $best.B }
	return [pscustomobject]@{ Hex = ('{0:x2}{1:x2}{2:x2}' -f $r, $g, $b); Palette = $(if ($best) { $best.Name } else { '(not in Palette)' }) }
}

# --- Split pieces that keep their colours per corner (vertex colours) -----------------------------
# Some files (Target 5) colour one piece with several colours through COLOR_0 instead of materials.
# Studio keeps those in the wrong colour space (almost black) and a Neon part glows in one colour
# only, so each colour becomes its own piece (named after it below), without COLOR_0. Grey vertex
# colours are only shading (Target 2's) and are left alone.
$componentCount = @{ SCALAR = 1; VEC2 = 2; VEC3 = 3; VEC4 = 4 }
function Read-Accessor([int]$accIndex) {
	# Every value of an accessor, flat (element i, component k is at i * components + k).
	$acc = $gltf.accessors[$accIndex]
	$view = $gltf.bufferViews[[int]$acc.bufferView]
	$n = $componentCount[[string]$acc.type]
	$type = [int]$acc.componentType
	$size = switch ($type) { 5126 { 4 } 5125 { 4 } 5123 { 2 } 5121 { 1 } default { throw "Accessor $accIndex has an unknown component type $type." } }
	$stride = Get-Prop $view 'byteStride'; if (-not $stride) { $stride = $n * $size }
	$start = [int](Get-Prop $view 'byteOffset') + [int](Get-Prop $acc 'byteOffset')
	$count = [int]$acc.count * $n
	if ($type -eq 5126 -and $stride -eq $n * 4) {
		$floats = New-Object single[] $count
		[Buffer]::BlockCopy($bin, $start, $floats, 0, $count * 4)
		return , $floats
	}
	$normalized = [bool](Get-Prop $acc 'normalized')
	$values = New-Object double[] $count
	for ($i = 0; $i -lt [int]$acc.count; $i++) {
		for ($k = 0; $k -lt $n; $k++) {
			$o = $start + $i * $stride + $k * $size
			$v = switch ($type) { 5126 { [BitConverter]::ToSingle($bin, $o) } 5125 { [BitConverter]::ToUInt32($bin, $o) } 5123 { [BitConverter]::ToUInt16($bin, $o) } 5121 { $bin[$o] } }
			if ($normalized -and $type -eq 5123) { $v = $v / 65535 } elseif ($normalized -and $type -eq 5121) { $v = $v / 255 }
			$values[$i * $n + $k] = $v
		}
	}
	return , $values
}
$splitBytes = New-Object System.Collections.Generic.List[byte]
function Add-SplitFloats([System.Collections.Generic.List[single]]$values) {
	while (($bin.Length + $splitBytes.Count) % 4 -ne 0) { $splitBytes.Add(0) }
	$offset = $bin.Length + $splitBytes.Count
	$array = $values.ToArray()
	$bytes = New-Object byte[] ($array.Length * 4)
	[Buffer]::BlockCopy($array, 0, $bytes, 0, $bytes.Length)
	$splitBytes.AddRange($bytes)
	return $offset
}
$vertexColourOf = @{} # node index -> its colour (Get-Hex), for the naming below
$hexCache = @{}
$nodeCount = $gltf.nodes.Count
for ($ni = 0; $ni -lt $nodeCount; $ni++) {
	$node = $gltf.nodes[$ni]
	$mi = Get-Prop $node 'mesh'
	if ($null -eq $mi) { continue }
	$prims = @($gltf.meshes[[int]$mi].primitives)
	if ($prims.Count -ne 1 -or $null -eq (Get-Prop $prims[0].attributes 'COLOR_0')) { continue }
	$prim = $prims[0]
	$colourAcc = [int]$prim.attributes.COLOR_0
	$cn = $componentCount[[string]$gltf.accessors[$colourAcc].type]
	$colours = Read-Accessor $colourAcc
	$coloured = $false
	for ($i = 0; $i -lt $colours.Length; $i += $cn) {
		if ([math]::Abs($colours[$i] - $colours[$i + 1]) -gt 0.002 -or [math]::Abs($colours[$i + 1] - $colours[$i + 2]) -gt 0.002) { $coloured = $true; break }
	}
	if (-not $coloured) { continue }
	$pieceName = [string]$node.name
	$mode = Get-Prop $prim 'mode'
	if ($null -ne $mode -and [int]$mode -ne 4) { throw "Piece '$($node.name)' isn't made of triangles (mode $mode)." }
	$positions = Read-Accessor ([int]$prim.attributes.POSITION)
	$normalAcc = Get-Prop $prim.attributes 'NORMAL'
	$normals = if ($null -ne $normalAcc) { Read-Accessor ([int]$normalAcc) } else { $null }
	$vertexCount = [int]$gltf.accessors[[int]$prim.attributes.POSITION].count
	$indexAcc = Get-Prop $prim 'indices'
	$order = if ($null -ne $indexAcc) { Read-Accessor ([int]$indexAcc) } else { 0..($vertexCount - 1) }
	$material = Get-Prop $prim 'material'
	$base = @(1.0, 1.0, 1.0)
	if ($null -ne $material) {
		$factor = Get-Prop (Get-Prop $gltf.materials[[int]$material] 'pbrMetallicRoughness') 'baseColorFactor'
		if ($factor) { $base = @([double]$factor[0], [double]$factor[1], [double]$factor[2]) }
	}
	# Each triangle takes the colour of its first corner (bricks are one colour per face).
	$groups = [ordered]@{}
	for ($t = 0; $t -lt $order.Length; $t += 3) {
		$c = [int]$order[$t] * $cn
		$key = "{0}|{1}|{2}" -f $colours[$c], $colours[$c + 1], $colours[$c + 2]
		if (-not $hexCache.ContainsKey($key)) { $hexCache[$key] = Get-Hex @(($colours[$c] * $base[0]), ($colours[$c + 1] * $base[1]), ($colours[$c + 2] * $base[2])) }
		$colour = $hexCache[$key]
		if (-not $groups.Contains($colour.Hex)) { $groups[$colour.Hex] = [pscustomobject]@{ Colour = $colour; Triangles = (New-Object System.Collections.Generic.List[int]) } }
		$groups[$colour.Hex].Triangles.Add($t)
	}
	$newIndices = @()
	$k = 0
	foreach ($group in $groups.Values) {
		$k++
		$p = New-Object System.Collections.Generic.List[single]
		$nrm = New-Object System.Collections.Generic.List[single]
		$mn = @(1e30, 1e30, 1e30); $mx = @(-1e30, -1e30, -1e30)
		foreach ($t in $group.Triangles) {
			for ($corner = 0; $corner -lt 3; $corner++) {
				$v = [int]$order[$t + $corner] * 3
				for ($a = 0; $a -lt 3; $a++) {
					$value = [double]$positions[$v + $a]
					$p.Add([single]$value)
					if ($value -lt $mn[$a]) { $mn[$a] = $value }
					if ($value -gt $mx[$a]) { $mx[$a] = $value }
					if ($null -ne $normals) { $nrm.Add([single]$normals[$v + $a]) }
				}
			}
		}
		$pView = $gltf.bufferViews.Count
		$gltf.bufferViews += [pscustomobject]@{ buffer = 0; byteOffset = (Add-SplitFloats $p); byteLength = $p.Count * 4; target = 34962 }
		$gltf.accessors += [pscustomobject]@{ bufferView = $pView; componentType = 5126; count = [int]($p.Count / 3); type = 'VEC3'; min = $mn; max = $mx }
		$attrs = [pscustomobject]@{ POSITION = $gltf.accessors.Count - 1 }
		if ($null -ne $normals) {
			$gltf.bufferViews += [pscustomobject]@{ buffer = 0; byteOffset = (Add-SplitFloats $nrm); byteLength = $nrm.Count * 4; target = 34962 }
			$gltf.accessors += [pscustomobject]@{ bufferView = $gltf.bufferViews.Count - 1; componentType = 5126; count = [int]($nrm.Count / 3); type = 'VEC3' }
			$attrs | Add-Member -NotePropertyName NORMAL -NotePropertyValue ($gltf.accessors.Count - 1)
		}
		$newPrim = [pscustomobject]@{ attributes = $attrs }
		if ($null -ne $material) { $newPrim | Add-Member -NotePropertyName material -NotePropertyValue $material }
		$name = if ($groups.Count -gt 1) { "${pieceName}_$k" } else { $pieceName }
		$gltf.meshes += [pscustomobject]@{ name = $name; primitives = @($newPrim) }
		if ($k -eq 1) {
			$node.mesh = $gltf.meshes.Count - 1
			$node.name = $name
			$vertexColourOf[$ni] = $group.Colour
		} else {
			$gltf.nodes += [pscustomobject]@{ name = $name; mesh = $gltf.meshes.Count - 1 }
			$vertexColourOf[$gltf.nodes.Count - 1] = $group.Colour
			$newIndices += $gltf.nodes.Count - 1
		}
	}
	if ($newIndices.Count -gt 0) {
		# The new pieces sit next to the first one (same parent, or the scene).
		foreach ($other in $gltf.nodes) {
			$kids = Get-Prop $other 'children'
			if ($kids -and (@($kids | ForEach-Object { [int]$_ }) -contains $ni)) { Set-Prop $other 'children' (@($kids) + $newIndices) }
		}
		foreach ($scene in $gltf.scenes) {
			if (@($scene.nodes | ForEach-Object { [int]$_ }) -contains $ni) { $scene.nodes = @($scene.nodes) + $newIndices }
		}
	}
	Write-Host "Split '$pieceName' by its vertex colours into $($groups.Count) pieces: $(($groups.Keys | ForEach-Object { "#$_" }) -join ', ')."
}
if ($splitBytes.Count -gt 0) {
	$joined = New-Object byte[] ($bin.Length + $splitBytes.Count)
	[Array]::Copy($bin, $joined, $bin.Length)
	$splitBytes.CopyTo($joined, $bin.Length)
	$bin = $joined
}

# --- Scale every position (and its min/max) -------------------------------------------------------
$scaled = @{}
$glowBox = $null
$report = @()
for ($mi = 0; $mi -lt $gltf.meshes.Count; $mi++) {
	$mesh = $gltf.meshes[$mi]
	foreach ($prim in $mesh.primitives) {
		$ai = [int]$prim.attributes.POSITION
		if ($scaled.ContainsKey($ai)) { continue }
		$scaled[$ai] = $true
		$acc = $gltf.accessors[$ai]
		$view = $gltf.bufferViews[[int]$acc.bufferView]
		$stride = Get-Prop $view 'byteStride'; if (-not $stride) { $stride = 12 }
		$start = [int](Get-Prop $view 'byteOffset') + [int](Get-Prop $acc 'byteOffset')
		for ($i = 0; $i -lt [int]$acc.count; $i++) {
			for ($k = 0; $k -lt 3; $k++) {
				$o = $start + $i * $stride + $k * 4
				$v = [BitConverter]::ToSingle($bin, $o) * $Scale
				[Array]::Copy([BitConverter]::GetBytes([single]$v), 0, $bin, $o, 4)
			}
		}
		$acc.min = @($acc.min | ForEach-Object { [double]$_ * $Scale })
		$acc.max = @($acc.max | ForEach-Object { [double]$_ * $Scale })
	}
}
$binList = New-Object System.Collections.Generic.List[byte]
$binList.AddRange($bin)

# --- Name the pieces after their colours --------------------------------------------------------
for ($ni = 0; $ni -lt $gltf.nodes.Count; $ni++) {
	$node = $gltf.nodes[$ni]
	$mi = Get-Prop $node 'mesh'
	if ($null -eq $mi) { continue }
	$mesh = $gltf.meshes[[int]$mi]
	$split = $vertexColourOf[$ni] # a piece split by its vertex colours takes that colour
	$materials = @($mesh.primitives | ForEach-Object { Get-Prop $_ 'material' } | Sort-Object -Unique)
	if ($materials.Count -gt 1) { Write-Warning "Piece '$($node.name)' has $($materials.Count) colours: it gets the first one only." }
	$tris = 0
	foreach ($prim in $mesh.primitives) {
		$idx = Get-Prop $prim 'indices'
		if ($null -ne $idx) { $tris += [int]$gltf.accessors[[int]$idx].count / 3 }
		else { $tris += [int]$gltf.accessors[[int]$prim.attributes.POSITION].count / 3 }
	}
	$name = if ($node.name) { $node.name } else { "piece$mi" }
	$tag = 'C_ffffff'; $colourName = '(no material)'
	if ($null -ne $materials[0]) {
		$mat = $gltf.materials[[int]$materials[0]]
		$baseColour = Get-Prop (Get-Prop $mat 'pbrMetallicRoughness') 'baseColorFactor'
		if (-not $baseColour) { $baseColour = @(1, 1, 1, 1) }
		$emissive = Get-Prop $mat 'emissiveFactor'
		$glows = $emissive -and (([double]$emissive[0] + [double]$emissive[1] + [double]$emissive[2]) -gt 0.05)
		$colour = if ($split) { $split } elseif ($glows) { Get-Hex $emissive } else { Get-Hex $baseColour }
		$tag = $(if ($glows) { 'Neon_' } else { 'C_' }) + $colour.Hex
		$colourName = "$($mat.name)$(if ($split) { ' (vertex colour)' }) -> $($colour.Palette)"
		if ($glows) {
			foreach ($prim in $mesh.primitives) {
				$acc = $gltf.accessors[[int]$prim.attributes.POSITION]
				if (-not $glowBox) { $glowBox = @{ Min = @($acc.min); Max = @($acc.max) } }
				else { for ($k = 0; $k -lt 3; $k++) { $glowBox.Min[$k] = [math]::Min($glowBox.Min[$k], $acc.min[$k]); $glowBox.Max[$k] = [math]::Max($glowBox.Max[$k], $acc.max[$k]) } }
			}
		}
	} elseif ($split) {
		$tag = 'C_' + $split.Hex
		$colourName = "(vertex colour) -> $($split.Palette)"
	}
	$node.name = "${name}_$tag"
	Set-Prop $mesh 'name' $node.name
	$report += [pscustomobject]@{ Piece = $node.name; Triangles = $tris; Colour = $colourName }
}

# --- Marker points ------------------------------------------------------------------------------
$markers = [ordered]@{ Pivot = @(0.0, 0.0, 0.0) }
if ($glowBox -and -not $NoAutoHitPoint) {
	# The front (+Z) middle of the glowing pieces: the bullseye's centre.
	$markers.HitPoint = @((($glowBox.Min[0] + $glowBox.Max[0]) / 2), (($glowBox.Min[1] + $glowBox.Max[1]) / 2), $glowBox.Max[2])
}
foreach ($name in $fileMarkers.Keys) { $markers[$name] = $fileMarkers[$name] } # the file's own markers win
if ($Points -ne '') {
	foreach ($entry in $Points.Split(';')) {
		$pair = $entry.Split('=')
		$xyz = $pair[1].Split(',') | ForEach-Object { [double]::Parse($_.Trim(), $inv) * $Scale }
		$markers[$pair[0].Trim()] = @($xyz)
	}
}

function Add-Bytes([single[]]$values) {
	while ($binList.Count % 4 -ne 0) { $binList.Add(0) }
	$offset = $binList.Count
	foreach ($v in $values) { $binList.AddRange([BitConverter]::GetBytes($v)) }
	return $offset
}
$sceneRoots = @($gltf.scenes[[int](Get-Prop $gltf 'scene')].nodes)
$parentNode = if ($sceneRoots.Count -eq 1) { $gltf.nodes[[int]$sceneRoots[0]] } else { $null }
$half = 0.05
$faces = @(
	@(@(1, 0, 0), @(@(1, -1, -1), @(1, 1, -1), @(1, 1, 1), @(1, -1, 1))),
	@(@(-1, 0, 0), @(@(-1, -1, 1), @(-1, 1, 1), @(-1, 1, -1), @(-1, -1, -1))),
	@(@(0, 1, 0), @(@(-1, 1, -1), @(-1, 1, 1), @(1, 1, 1), @(1, 1, -1))),
	@(@(0, -1, 0), @(@(-1, -1, 1), @(-1, -1, -1), @(1, -1, -1), @(1, -1, 1))),
	@(@(0, 0, 1), @(@(-1, -1, 1), @(1, -1, 1), @(1, 1, 1), @(-1, 1, 1))),
	@(@(0, 0, -1), @(@(1, -1, -1), @(-1, -1, -1), @(-1, 1, -1), @(1, 1, -1)))
)
foreach ($name in $markers.Keys) {
	$c = $markers[$name]
	$positions = New-Object System.Collections.Generic.List[single]
	$normals = New-Object System.Collections.Generic.List[single]
	foreach ($face in $faces) {
		foreach ($corner in @(0, 1, 2, 0, 2, 3)) {
			$p = $face[1][$corner]
			for ($k = 0; $k -lt 3; $k++) { $positions.Add([single]($c[$k] + $p[$k] * $half)); $normals.Add([single]$face[0][$k]) }
		}
	}
	$pOffset = Add-Bytes $positions.ToArray()
	$nOffset = Add-Bytes $normals.ToArray()
	$pView = $gltf.bufferViews.Count
	$gltf.bufferViews += [pscustomobject]@{ buffer = 0; byteOffset = $pOffset; byteLength = 36 * 12; target = 34962 }
	$gltf.bufferViews += [pscustomobject]@{ buffer = 0; byteOffset = $nOffset; byteLength = 36 * 12; target = 34962 }
	$pAcc = $gltf.accessors.Count
	$gltf.accessors += [pscustomobject]@{ bufferView = $pView; componentType = 5126; count = 36; type = 'VEC3'; min = @(($c[0] - $half), ($c[1] - $half), ($c[2] - $half)); max = @(($c[0] + $half), ($c[1] + $half), ($c[2] + $half)) }
	$gltf.accessors += [pscustomobject]@{ bufferView = $pView + 1; componentType = 5126; count = 36; type = 'VEC3' }
	$meshIndex = $gltf.meshes.Count
	$gltf.meshes += [pscustomobject]@{ name = "Point_$name"; primitives = @([pscustomobject]@{ attributes = [pscustomobject]@{ POSITION = $pAcc; NORMAL = $pAcc + 1 } }) }
	$nodeIndex = $gltf.nodes.Count
	$gltf.nodes += [pscustomobject]@{ name = "Point_$name"; mesh = $meshIndex }
	if ($parentNode) {
		$children = @(Get-Prop $parentNode 'children') + $nodeIndex
		Set-Prop $parentNode 'children' $children
	} else {
		$gltf.scenes[[int](Get-Prop $gltf 'scene')].nodes += $nodeIndex
	}
}
while ($binList.Count % 4 -ne 0) { $binList.Add(0) }
$gltf.buffers[0].byteLength = $binList.Count

# --- Write the new .glb -------------------------------------------------------------------------
$jsonText = $gltf | ConvertTo-Json -Depth 32 -Compress
$jsonBytes = New-Object System.Collections.Generic.List[byte]
$jsonBytes.AddRange([Text.Encoding]::UTF8.GetBytes($jsonText))
while ($jsonBytes.Count % 4 -ne 0) { $jsonBytes.Add(0x20) }
$total = 12 + 8 + $jsonBytes.Count + 8 + $binList.Count
$stream = [IO.File]::Create($Out)
try {
	$writer = New-Object IO.BinaryWriter($stream)
	$writer.Write([uint32]0x46546C67); $writer.Write([uint32]2); $writer.Write([uint32]$total)
	$writer.Write([uint32]$jsonBytes.Count); $writer.Write([uint32]0x4E4F534A); $writer.Write($jsonBytes.ToArray())
	$writer.Write([uint32]$binList.Count); $writer.Write([uint32]0x004E4942); $writer.Write($binList.ToArray())
	$writer.Flush()
} finally { $stream.Dispose() }

# --- Report -------------------------------------------------------------------------------------
$report | Format-Table -AutoSize | Out-String -Width 200 | Write-Host
$sum = ($report | Measure-Object Triangles -Sum).Sum
Write-Host "Triangles: $sum in $($report.Count) pieces (Roblox allows 20,000 per piece)."
foreach ($r in $report) { if ($r.Triangles -gt 20000) { Write-Warning "$($r.Piece) has $($r.Triangles) triangles: too many for one MeshPart." } }
foreach ($name in $markers.Keys) {
	$c = $markers[$name]
	Write-Host ("Point_{0} at {1:0.##}, {2:0.##}, {3:0.##} (studs)" -f $name, $c[0], $c[1], $c[2])
}
Write-Host "Scale $Scale. Wrote $Out"
Write-Host "Next: Studio, Edit mode: Home -> Import 3D -> pick that file -> Insert. Then run ModelImport (docs/ASSETS.md)."
