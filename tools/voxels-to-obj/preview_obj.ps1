<#
.SYNOPSIS
  Draws an .obj from voxels_to_obj.ps1 as a PNG (a 3/4 view from the upper right, like the
  style drawings), so a model can be checked without Studio. Flat shading, back faces skipped,
  triangles painted far to near. Marker objects (Point_*) are left out.
  voxels_to_obj.ps1 stores the model turned 180 degrees (for Studio's importer), so it's turned
  back here before drawing; pass -NoImporterTurn for an .obj made with -NoImporterTurn.

.EXAMPLE
  powershell -NoProfile -ExecutionPolicy Bypass -File preview_obj.ps1 out/example-target/example-target.obj
#>
param(
	[Parameter(Mandatory = $true, Position = 0)][string]$Obj,
	[string]$Out = '', # default: <name>_preview.png next to the .obj
	[int]$Width = 900,
	[int]$Height = 1000,
	[double]$ViewX = 1, [double]$ViewY = 0.9, [double]$ViewZ = -1.1, # towards the viewer (front is -Z)
	[switch]$NoImporterTurn
)
$Turn = if ($NoImporterTurn) { 1.0 } else { -1.0 } # undo voxels_to_obj's turn: x -> -x, z -> -z
$ErrorActionPreference = 'Stop'
$inv = [Globalization.CultureInfo]::InvariantCulture
Add-Type -AssemblyName System.Drawing

$Obj = (Resolve-Path $Obj).Path
$dir = Split-Path $Obj -Parent
if (-not $Out) { $Out = Join-Path $dir ([IO.Path]::GetFileNameWithoutExtension($Obj) + '_preview.png') }
# The palette image comes from the .mtl next to the .obj.
$mtl = Get-ChildItem $dir -Filter *.mtl | Select-Object -First 1
$pngName = (Select-String -Path $mtl.FullName -Pattern '^map_Kd (.+)$' | Select-Object -First 1).Matches[0].Groups[1].Value
$palette = New-Object System.Drawing.Bitmap((Join-Path $dir $pngName))

$verts = New-Object System.Collections.Generic.List[double[]]
$uvs = New-Object System.Collections.Generic.List[double[]]
$norms = New-Object System.Collections.Generic.List[double[]]
$tris = New-Object System.Collections.Generic.List[int[]]
$skip = $false
foreach ($line in [IO.File]::ReadLines($Obj)) {
	$p = $line.Split(' ')
	switch ($p[0]) {
		'v' { $verts.Add([double[]]@(([double]::Parse($p[1], $inv) * $Turn), [double]::Parse($p[2], $inv), ([double]::Parse($p[3], $inv) * $Turn))) }
		'vt' { $uvs.Add([double[]]@([double]::Parse($p[1], $inv), [double]::Parse($p[2], $inv))) }
		'vn' { $norms.Add([double[]]@(([double]::Parse($p[1], $inv) * $Turn), [double]::Parse($p[2], $inv), ([double]::Parse($p[3], $inv) * $Turn))) }
		'o' { $skip = $p[1] -like 'Point_*' }
		'f' {
			if ($skip) { continue }
			$a = $p[1].Split('/'); $b = $p[2].Split('/'); $c = $p[3].Split('/')
			$tris.Add([int[]]@([int]$a[0], [int]$b[0], [int]$c[0], [int]$a[1], [int]$a[2]))
		}
	}
}

function Norm([double[]]$v) { $l = [math]::Sqrt($v[0] * $v[0] + $v[1] * $v[1] + $v[2] * $v[2]); return [double[]]@(($v[0] / $l), ($v[1] / $l), ($v[2] / $l)) }
$V = Norm @($ViewX, $ViewY, $ViewZ)
$F = @(-$V[0], -$V[1], -$V[2])
$R = Norm @((-$F[2]), 0, $F[0])
$U = @(($R[1] * $F[2] - $R[2] * $F[1]), ($R[2] * $F[0] - $R[0] * $F[2]), ($R[0] * $F[1] - $R[1] * $F[0]))
$L = Norm @(-0.4, 1, -0.7) # light from the upper left front: right sides come out darker

# Fit the model into the picture.
$sx = New-Object 'double[]' $verts.Count; $sy = New-Object 'double[]' $verts.Count
for ($i = 0; $i -lt $verts.Count; $i++) {
	$q = $verts[$i]
	$sx[$i] = $q[0] * $R[0] + $q[1] * $R[1] + $q[2] * $R[2]
	$sy[$i] = $q[0] * $U[0] + $q[1] * $U[1] + $q[2] * $U[2]
}
$minX = ($sx | Measure-Object -Minimum).Minimum; $maxX = ($sx | Measure-Object -Maximum).Maximum
$minY = ($sy | Measure-Object -Minimum).Minimum; $maxY = ($sy | Measure-Object -Maximum).Maximum
$scale = [math]::Min(($Width - 80) / ($maxX - $minX), ($Height - 80) / ($maxY - $minY))
$ox = $Width / 2 - $scale * ($minX + $maxX) / 2
$oy = $Height / 2 + $scale * ($minY + $maxY) / 2

$bmp = New-Object System.Drawing.Bitmap($Width, $Height)
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.SmoothingMode = 'AntiAlias'
$g.Clear([System.Drawing.Color]::FromArgb(52, 50, 72))
$visible = foreach ($t in $tris) {
	$n = $norms[$t[4] - 1]
	if ($n[0] * $V[0] + $n[1] * $V[1] + $n[2] * $V[2] -le 0) { continue }
	$depth = 0.0
	foreach ($k in 0..2) { $q = $verts[$t[$k] - 1]; $depth += $q[0] * $V[0] + $q[1] * $V[1] + $q[2] * $V[2] }
	[pscustomobject]@{ T = $t; D = $depth; N = $n }
}
foreach ($item in ($visible | Sort-Object D)) {
	$t = $item.T
	$uv = $uvs[$t[3] - 1]
	$base = $palette.GetPixel([math]::Min($palette.Width - 1, [int]($uv[0] * $palette.Width)), [math]::Min($palette.Height - 1, [int]((1 - $uv[1]) * $palette.Height)))
	$n = $item.N
	$shade = 0.62 + 0.38 * [math]::Max(0, $n[0] * $L[0] + $n[1] * $L[1] + $n[2] * $L[2])
	$brush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb([int]($base.R * $shade), [int]($base.G * $shade), [int]($base.B * $shade)))
	$pts = foreach ($k in 0..2) { New-Object System.Drawing.PointF(($ox + $scale * $sx[$t[$k] - 1]), ($oy - $scale * $sy[$t[$k] - 1])) }
	$g.FillPolygon($brush, [System.Drawing.PointF[]]$pts)
	$brush.Dispose()
}
$g.Dispose()
$bmp.Save($Out, [System.Drawing.Imaging.ImageFormat]::Png)
$bmp.Dispose(); $palette.Dispose()
Write-Host "Drew $($visible.Count) of $($tris.Count) triangles -> $Out"
