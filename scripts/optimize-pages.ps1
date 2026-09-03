param()

$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path -Parent $PSScriptRoot

$htmlFiles = Get-ChildItem -Path $projectRoot -Filter *.html -Recurse | Where-Object {
    $_.FullName -notmatch "node_modules|dist"
}

Write-Host "Iniciando optimización de $($htmlFiles.Count) páginas HTML..."

foreach ($f in $htmlFiles) {
    $file = $f.FullName
    $c = Get-Content -LiteralPath $file -Raw
    $orig = $c

    # 1. Eliminar scripts obsoletos de cookieadmin que ya no se usan
    $c = [regex]::Replace($c, '(?i)<script[^>]*consent\.js[^>]*>\s*</script>', '')

    # 2. Agregar defer a scripts externos que no lo tengan para evitar bloqueo del renderizado
    $c = [regex]::Replace($c, '(?i)<script\b(?![^>]*(?:\bdefer\b|\basync\b|type=["'']module["'']))([^>]*\bsrc=["''][^"'']+["''][^>]*)>', {
        param($m)
        return "<script defer$($m.Groups[1].Value)>"
    })

    # 3. Optimizar carga de imágenes: agregar loading="lazy" y decoding="async" a las imágenes que no lo tengan
    # (respetando logos y elementos críticos de cabecera)
    $c = [regex]::Replace($c, '(?i)<img\b(?![^>]*(?:\bloading=|\bcustom-logo\b))([^>]*)>', {
        param($m)
        $attrs = $m.Groups[1].Value
        if ($attrs -notmatch 'decoding=') {
            $attrs = ' decoding="async"' + $attrs
        }
        return "<img loading=""lazy""$attrs>"
    })

    # 4. Asegurar que las imágenes con loading="lazy" tengan decoding="async"
    $c = [regex]::Replace($c, '(?i)<img\b([^>]*\bloading=["'']lazy["''][^>]*)>', {
        param($m)
        $attrs = $m.Groups[1].Value
        if ($attrs -notmatch 'decoding=') {
            return "<img decoding=""async"" $attrs>"
        }
        return $m.Value
    })

    # 5. Agregar preconnect para fuentes si no existe
    if ($c -notmatch 'rel="preconnect" href="https://fonts.googleapis.com"') {
        $preconnect = @"
  <link rel="preconnect" href="https://fonts.googleapis.com">
  <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
"@
        $c = $c.Replace('</head>', "$preconnect`n</head>")
    }

    if ($c -ne $orig) {
        Set-Content -LiteralPath $file -Value $c -Encoding utf8
        Write-Host "Optimizado: $($f.Name) ($($f.Directory.Name))"
    }
}

Write-Host "Optimización completa en todas las páginas."
