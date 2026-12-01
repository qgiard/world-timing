Add-Type -AssemblyName System.Drawing

$out = "C:\Users\qgiar\OneDrive\Documents\Default Project\msci-timing-ios\Brand\icon-1024.png"
New-Item -ItemType Directory -Force -Path (Split-Path $out) | Out-Null

$bmp = New-Object System.Drawing.Bitmap 1024, 1024, ([System.Drawing.Imaging.PixelFormat]::Format24bppRgb)
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$g.Clear([System.Drawing.Color]::FromArgb(5, 5, 6))

# --- courbe blanche descendante puis cassure ---
$white = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(255, 255, 255)), 34
$white.StartCap = [System.Drawing.Drawing2D.LineCap]::Round
$white.EndCap = [System.Drawing.Drawing2D.LineCap]::Round
$white.LineJoin = [System.Drawing.Drawing2D.LineJoin]::Round

$pts = @(
    [System.Drawing.PointF]::new(150, 310),
    [System.Drawing.PointF]::new(272, 432),
    [System.Drawing.PointF]::new(382, 390),
    [System.Drawing.PointF]::new(492, 528),
    [System.Drawing.PointF]::new(586, 484),
    [System.Drawing.PointF]::new(660, 580)
)
$g.DrawLines($white, [System.Drawing.PointF[]]$pts)

# --- flèche verte montante ---
$green = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(18, 209, 142)), 46
$green.StartCap = [System.Drawing.Drawing2D.LineCap]::Round
$green.EndCap = [System.Drawing.Drawing2D.LineCap]::Round

$ax = 596.0; $ay = 626.0
$bx = 878.0; $by = 322.0
$g.DrawLine($green, [single]$ax, [single]$ay, [single]($bx - 22), [single]($by + 18))

# tête de flèche
$tip = [System.Drawing.PointF]::new([single]$bx, [single]$by)
$p1 = [System.Drawing.PointF]::new(856, 464)
$p2 = [System.Drawing.PointF]::new(737, 360)
$brush = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(18, 209, 142))
$g.FillPolygon($brush, [System.Drawing.PointF[]]@($tip, $p1, $p2))

$g.Dispose()
$bmp.Save($out, [System.Drawing.Imaging.ImageFormat]::Png)
$bmp.Dispose()

$check = [System.Drawing.Image]::FromFile($out)
"$($check.Width)x$($check.Height) pixel-format=$($check.PixelFormat) octets=$((Get-Item $out).Length)"
$check.Dispose()
