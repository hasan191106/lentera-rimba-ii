# Generate the NSIS UI resources from the game's bundled art.
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
$art = Join-Path $PSScriptRoot '..\game\art'
function New-PixelSurface([int]$w, [int]$h) {
    $bmp = [Drawing.Bitmap]::new($w, $h, [Drawing.Imaging.PixelFormat]::Format24bppRgb)
    $ctx = [Drawing.Graphics]::FromImage($bmp)
    $ctx.InterpolationMode = [Drawing.Drawing2D.InterpolationMode]::NearestNeighbor
    $ctx.PixelOffsetMode = [Drawing.Drawing2D.PixelOffsetMode]::Half
    $ctx.Clear([Drawing.ColorTranslator]::FromHtml('#17172D'))
    return $bmp, $ctx
}
function Draw-GameAsset([string]$name, [int]$x, [int]$y, [int]$w, [int]$h) {
    $im = [Drawing.Image]::FromFile((Join-Path $art ($name + '.png')))
    try { $ctx.DrawImage($im, $x, $y, $w, $h) } finally { $im.Dispose() }
}
$bmp, $ctx = New-PixelSurface 328 628
Draw-GameAsset senja -608 53 960 540
Draw-GameAsset logo 11 45 306 128
$gold = [Drawing.SolidBrush]::new([Drawing.ColorTranslator]::FromHtml('#FFCD74'))
$ctx.FillRectangle($gold,24,193,105,3)
$ctx.FillRectangle($gold,199,193,105,3)
$ctx.FillRectangle($gold,150,178,9,31)
$ctx.FillRectangle($gold,169,178,9,31)
$ctx.FillRectangle($gold,145,178,38,4)
$ctx.FillRectangle($gold,145,206,38,4)
$gold.Dispose()
$ctx.Dispose()
$bmp.Save((Join-Path $PSScriptRoot 'wizard.bmp'),[Drawing.Imaging.ImageFormat]::Bmp)
$bmp.Dispose()
$bmp,$ctx = New-PixelSurface 300 114
$ctx.Clear([Drawing.Color]::White)
foreach ($i in 0..3) { Draw-GameAsset ('wajah' + $i) (2+73*$i) 11 80 87 }
$ctx.Dispose()
$bmp.Save((Join-Path $PSScriptRoot 'banner.bmp'),[Drawing.Imaging.ImageFormat]::Bmp)
$bmp.Dispose()
# Use one multi-size icon for the setup, installed shortcut and uninstaller.
$icon = [IO.BinaryWriter]::new([IO.File]::Create((Join-Path $PSScriptRoot 'Lentera.ico')))
$sizes = @(16,24,32,48,64,128,256)
$offset = 6 + 16 * $sizes.Count
$icon.Write([uint16]0)
$icon.Write([uint16]1)
$icon.Write([uint16]$sizes.Count)
$payload = @()
foreach ($size in $sizes) {
    $bmp,$ctx = New-PixelSurface $size $size
    Draw-GameAsset relik7 0 0 $size $size
    $ctx.Dispose()
    $stream = [IO.MemoryStream]::new()
    $bmp.Save($stream,[Drawing.Imaging.ImageFormat]::Png)
    $bmp.Dispose()
    $icon.Write([byte]($size % 256))
    $icon.Write([byte]($size % 256))
    $icon.Write([uint16]0)
    $icon.Write([uint16]1)
    $icon.Write([uint16]24)
    $icon.Write([uint32]$stream.Length)
    $icon.Write([uint32]$offset)
    $offset += $stream.Length
    $payload += ,$stream.ToArray()
    $stream.Dispose()
}
foreach ($part in $payload) { $icon.Write([byte[]]$part) }
$icon.Dispose()
