$ErrorActionPreference = "Stop"
Add-Type -AssemblyName System.Drawing

# --- Esc Rebind: генерация иконки мода 512x512 ---
# Клавиша ESC перечёркнута красным, снизу зелёная DEL со стрелкой: меню переехало.
$size = 512
$out  = "C:\ERA 3.6\EscRebind\src\main\resources\assets\escrebind\icon.png"

$bmp = New-Object System.Drawing.Bitmap($size, $size)
$g   = [System.Drawing.Graphics]::FromImage($bmp)
$g.SmoothingMode    = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$g.PixelOffsetMode  = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
$g.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAliasGridFit

function Color([int]$r, [int]$gr, [int]$b, [int]$a = 255) {
    [System.Drawing.Color]::FromArgb($a, $r, $gr, $b)
}

function RoundPath([int]$x, [int]$y, [int]$w, [int]$h, [int]$r) {
    $p = New-Object System.Drawing.Drawing2D.GraphicsPath
    $d = 2 * $r
    $p.AddArc($x, $y, $d, $d, 180, 90)
    $p.AddArc(($x + $w - $d), $y, $d, $d, 270, 90)
    $p.AddArc(($x + $w - $d), ($y + $h - $d), $d, $d, 0, 90)
    $p.AddArc($x, ($y + $h - $d), $d, $d, 90, 90)
    $p.CloseFigure()
    return $p
}

function Glow([int]$cx, [int]$cy, [int]$rx, [int]$ry, [int]$step, [int]$count, [System.Drawing.Color]$base) {
    for ($i = $count; $i -ge 1; $i--) {
        $a = [int]($base.A * (1.0 - $i / ($count + 1.0)))
        if ($a -le 0) { continue }
        $b = New-Object System.Drawing.SolidBrush((Color $base.R $base.G $base.B $a))
        $w = 2 * ($rx + $i * $step)
        $h = 2 * ($ry + $i * $step)
        $g.FillEllipse($b, ($cx - $w / 2), ($cy - $h / 2), $w, $h)
        $b.Dispose()
    }
}

function Keycap([int]$x, [int]$y, [int]$w, [int]$h, [int]$r, [System.Drawing.Color]$top, [System.Drawing.Color]$bottom,
                [System.Drawing.Color]$edge, [string]$label, [System.Drawing.Color]$textColor, [int]$fontSize) {
    $path = RoundPath $x $y $w $h $r

    # тень под клавишей
    $shadow = RoundPath ($x + 6) ($y + 10) $w $h $r
    $shBrush = New-Object System.Drawing.SolidBrush((Color 0 0 0 150))
    $g.FillPath($shBrush, $shadow)
    $shBrush.Dispose(); $shadow.Dispose()

    $rect = New-Object System.Drawing.Rectangle($x, $y, $w, $h)
    $brush = New-Object System.Drawing.Drawing2D.LinearGradientBrush($rect, $top, $bottom, 90.0)
    $g.FillPath($brush, $path)
    $brush.Dispose()

    # верхний блик
    $hiPath = RoundPath ($x + 10) ($y + 8) ($w - 20) ([int]($h * 0.42)) ([int]($r * 0.7))
    $hiBrush = New-Object System.Drawing.SolidBrush((Color 255 255 255 26))
    $g.FillPath($hiBrush, $hiPath)
    $hiBrush.Dispose(); $hiPath.Dispose()

    $pen = New-Object System.Drawing.Pen($edge, 6)
    $g.DrawPath($pen, $path)
    $pen.Dispose()

    $font = New-Object System.Drawing.Font("Segoe UI", $fontSize, [System.Drawing.FontStyle]::Bold, [System.Drawing.GraphicsUnit]::Pixel)
    $fmt  = New-Object System.Drawing.StringFormat
    $fmt.Alignment     = [System.Drawing.StringAlignment]::Center
    $fmt.LineAlignment = [System.Drawing.StringAlignment]::Center
    $tb = New-Object System.Drawing.SolidBrush($textColor)
    $g.DrawString($label, $font, $tb, (New-Object System.Drawing.RectangleF($x, ($y - 2), $w, $h)), $fmt)
    $tb.Dispose(); $font.Dispose(); $path.Dispose()
}

# фон: тёмный графит с холодным градиентом
$rect = New-Object System.Drawing.Rectangle(0, 0, $size, $size)
$bg   = New-Object System.Drawing.Drawing2D.LinearGradientBrush($rect, (Color 22 28 38), (Color 4 6 10), 90.0)
$g.FillRectangle($bg, $rect)

# зелёное свечение под DEL
Glow 256 360 110 70 9 20 (Color 40 210 130 46)

# красное свечение под перечёркиванием
Glow 256 150 120 70 8 16 (Color 255 60 80 34)

# клавиша ESC
Keycap 96 64 320 170 40 (Color 62 72 88) (Color 33 40 52) (Color 96 112 138) "ESC" (Color 226 235 248) 96

# перечёркивание ESC
for ($i = 5; $i -ge 1; $i--) {
    $pen = New-Object System.Drawing.Pen((Color 255 60 78 ([int](18 + $i * 6))), (10 + $i * 5))
    $g.DrawLine($pen, 108, 218, 404, 78)
    $pen.Dispose()
}
$slash = New-Object System.Drawing.Pen((Color 255 78 96), 15)
$slash.StartCap = [System.Drawing.Drawing2D.LineCap]::Round
$slash.EndCap   = [System.Drawing.Drawing2D.LineCap]::Round
$g.DrawLine($slash, 108, 218, 404, 78)
$slash.Dispose()

# стрелка вниз
$arrowPen = New-Object System.Drawing.Pen((Color 70 226 148), 9)
$arrowPen.StartCap = [System.Drawing.Drawing2D.LineCap]::Round
$arrowPen.EndCap   = [System.Drawing.Drawing2D.LineCap]::Round
$g.DrawLine($arrowPen, 256, 240, 256, 276)
$arrowPen.Dispose()
$head = @(
    (New-Object System.Drawing.Point(256, 292)),
    (New-Object System.Drawing.Point(240, 268)),
    (New-Object System.Drawing.Point(272, 268))
)
$headBrush = New-Object System.Drawing.SolidBrush((Color 70 226 148))
$g.FillPolygon($headBrush, $head)
$headBrush.Dispose()

# клавиша DEL
Keycap 136 300 240 140 34 (Color 34 84 60) (Color 15 38 28) (Color 62 186 122) "DEL" (Color 138 250 186) 76

# виньетка
$vig = New-Object System.Drawing.Drawing2D.GraphicsPath
$vig.AddEllipse(-90, -90, ($size + 180), ($size + 180))
$vigBrush = New-Object System.Drawing.Drawing2D.PathGradientBrush($vig)
$vigBrush.CenterColor = (Color 0 0 0 0)
$vigBrush.SurroundColors = @((Color 0 0 0 200))
$g.FillRectangle($vigBrush, $rect)
$vigBrush.Dispose(); $vig.Dispose()

$g.Dispose()
$bmp.Save($out, [System.Drawing.Imaging.ImageFormat]::Png)
$bmp.Dispose()

"ICON: $out  ($([math]::Round((Get-Item $out).Length / 1KB, 1)) KB)"
