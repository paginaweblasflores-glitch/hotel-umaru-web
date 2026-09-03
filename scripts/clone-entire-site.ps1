param(
  [string]$BaseDomain = 'https://hotelumaru.com'
)

$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path -Parent $PSScriptRoot
$assetFolder = Join-Path $projectRoot 'public\wp-clone'
New-Item -ItemType Directory -Force -Path $assetFolder | Out-Null

$pages = @(
  @{ Route = '/'; SourceUrl = "$BaseDomain/es/"; RelPath = 'index.html' },
  @{ Route = '/nosotros/'; SourceUrl = "$BaseDomain/es/nosotros/"; RelPath = 'nosotros/index.html' },
  @{ Route = '/habitaciones/'; SourceUrl = "$BaseDomain/es/habitaciones/"; RelPath = 'habitaciones/index.html' },
  @{ Route = '/experiencias/'; SourceUrl = "$BaseDomain/es/experiencias/"; RelPath = 'experiencias/index.html' },
  @{ Route = '/galeria/'; SourceUrl = "$BaseDomain/es/galeria/"; RelPath = 'galeria/index.html' },
  @{ Route = '/contacto/'; SourceUrl = "$BaseDomain/es/contacto/"; RelPath = 'contacto/index.html' },
  @{ Route = '/destinos/'; SourceUrl = "$BaseDomain/es/destinos/"; RelPath = 'destinos/index.html' },
  @{ Route = '/arte-y-cultura/'; SourceUrl = "$BaseDomain/es/arte-y-cultura/"; RelPath = 'arte-y-cultura/index.html' },
  @{ Route = '/festividades-2/'; SourceUrl = "$BaseDomain/es/festividades-2/"; RelPath = 'festividades-2/index.html' },
  @{ Route = '/naturaleza-andina/'; SourceUrl = "$BaseDomain/es/naturaleza-andina/"; RelPath = 'naturaleza-andina/index.html' },
  @{ Route = '/ruta-gastronomica/'; SourceUrl = "$BaseDomain/es/ruta-gastronomica/"; RelPath = 'ruta-gastronomica/index.html' },
  @{ Route = '/experiencias-umaru/'; SourceUrl = "$BaseDomain/es/experiencias-umaru/"; RelPath = 'experiencias-umaru/index.html' },
  @{ Route = '/producto/habitacion-king-con-vista-al-valle/'; SourceUrl = "$BaseDomain/es/producto/habitacion-king-con-vista-al-valle/"; RelPath = 'producto/habitacion-king-con-vista-al-valle/index.html' },
  @{ Route = '/producto/matrimonial-superior-con-balcon/'; SourceUrl = "$BaseDomain/es/producto/matrimonial-superior-con-balcon/"; RelPath = 'producto/matrimonial-superior-con-balcon/index.html' },
  @{ Route = '/producto/matrimonial-estandar/'; SourceUrl = "$BaseDomain/es/producto/matrimonial-estandar/"; RelPath = 'producto/matrimonial-estandar/index.html' },
  @{ Route = '/producto/habitacion-triple-familiar/'; SourceUrl = "$BaseDomain/es/producto/habitacion-triple-familiar/"; RelPath = 'producto/habitacion-triple-familiar/index.html' },
  @{ Route = '/producto/habitacion-doble/'; SourceUrl = "$BaseDomain/es/producto/habitacion-doble/"; RelPath = 'producto/habitacion-doble/index.html' },
  @{ Route = '/terminos-y-condiciones-de-uso-y-reserva/'; SourceUrl = "$BaseDomain/es/terminos-y-condiciones-de-uso-y-reserva/"; RelPath = 'terminos-y-condiciones-de-uso-y-reserva/index.html' },
  @{ Route = '/libro-de-reclamaciones/'; SourceUrl = "$BaseDomain/es/libro-de-reclamaciones/"; RelPath = 'libro-de-reclamaciones/index.html' }
)

$mapping = @{}
$manifestPath = Join-Path $assetFolder 'manifest.json'
if (Test-Path -LiteralPath $manifestPath) {
  try {
    $existing = Get-Content -LiteralPath $manifestPath -Raw | ConvertFrom-Json
    foreach ($prop in $existing.PSObject.Properties) {
      $mapping[$prop.Name] = $prop.Value
    }
  } catch {}
}

$queue = [System.Collections.Generic.Queue[string]]::new()
$queued = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)

$uaHeaders = @{
  'User-Agent' = 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/128.0.0.0 Safari/537.36'
  'Accept' = 'text/html,application/xhtml+xml,application/xml;q=0.9,image/avif,image/webp,*/*;q=0.8'
  'Accept-Language' = 'es-ES,es;q=0.9,en;q=0.8'
}

function Resolve-CloneUri([string]$candidate, [Uri]$base) {
  if ([string]::IsNullOrWhiteSpace($candidate) -or $candidate -match '^(data:|#|mailto:|tel:|javascript:)' -or $candidate.Contains('*')) { return $null }
  if ($candidate.StartsWith('//')) { $candidate = "https:$candidate" }
  try { return [Uri]::new($base, $candidate) } catch { return $null }
}

function Is-CloneAsset([Uri]$uri) {
  if ($uri.Scheme -notin @('http', 'https')) { return $false }
  $path = $uri.AbsolutePath.ToLowerInvariant()
  if ([string]::IsNullOrWhiteSpace([IO.Path]::GetExtension($path))) { return $false }
  return $uri.Host -eq 'hotelumaru.com' -and (
    $path.StartsWith('/wp-content/') -or $path.StartsWith('/wp-includes/')
  )
}

function Enqueue-Asset([string]$candidate, [Uri]$base) {
  $uri = Resolve-CloneUri $candidate $base
  if ($null -eq $uri -or -not (Is-CloneAsset $uri)) { return }
  $key = $uri.AbsoluteUri
  if ($candidate.Contains('hotelumaru.com') -and $candidate -ne $key) {
    $mapping[$candidate] = Get-CloneName $uri
  }
  if ($queued.Add($key)) { $queue.Enqueue($key) }
}

function Get-CloneName([Uri]$uri) {
  $fileName = [IO.Path]::GetFileName($uri.AbsolutePath)
  if ([string]::IsNullOrWhiteSpace($fileName)) { $fileName = 'asset' }
  $sha = [Security.Cryptography.SHA256]::Create()
  try { $hash = [BitConverter]::ToString($sha.ComputeHash([Text.Encoding]::UTF8.GetBytes($uri.AbsoluteUri))).Replace('-', '').Substring(0, 16) } finally { $sha.Dispose() }
  return "$hash-$fileName"
}

function Local-CloneUrl([string]$absoluteUri) {
  if ($mapping.ContainsKey($absoluteUri)) { return "/wp-clone/$($mapping[$absoluteUri])" }
  return $absoluteUri
}

function Find-AssetUrls([string]$text, [Uri]$base) {
  $pattern = '(?i)(?:https?:)?//[^\s"''<>]+|(?:\.\.?/|/)(?:wp-content|wp-includes)/[^\s"''<>)]+'
  foreach ($match in [regex]::Matches($text, $pattern)) { Enqueue-Asset $match.Value $base }
  foreach ($match in [regex]::Matches($text, '(?i)url\(\s*["'']?(?<url>[^"'')]+)')) { Enqueue-Asset $match.Groups['url'].Value.Trim() $base }
}

# 1. Descargar HTML de todas las páginas y encolar sus assets
$downloadedPages = @{}
foreach ($page in $pages) {
  Write-Host "Procesando página: $($page.Route) -> $($page.SourceUrl)"
  try {
    $sourceUri = [Uri]$page.SourceUrl
    $html = (Invoke-WebRequest -Uri $sourceUri -UseBasicParsing -TimeoutSec 35 -Headers $uaHeaders).Content
    $downloadedPages[$page.RelPath] = @{
      Html = $html
      SourceUri = $sourceUri
      Route = $page.Route
    }
    $decodedMarkup = [System.Net.WebUtility]::HtmlDecode($html) -replace '\\/', '/'
    Find-AssetUrls $decodedMarkup $sourceUri
  } catch {
    Write-Warning "No se pudo descargar $($page.SourceUrl): $($_.Exception.Message)"
  }
}

# 2. Descargar todos los recursos (CSS, imágenes, fuentes, scripts)
$downloadedAssets = 0
while ($queue.Count -gt 0) {
  $absoluteUri = $queue.Dequeue()
  $uri = [Uri]$absoluteUri
  $name = Get-CloneName $uri
  $destination = Join-Path $assetFolder $name
  $mapping[$absoluteUri] = $name
  if (!(Test-Path -LiteralPath $destination)) {
    try {
      Invoke-WebRequest -Uri $uri -OutFile $destination -UseBasicParsing -TimeoutSec 35 -Headers $uaHeaders
      $downloadedAssets++
      Write-Host "[$downloadedAssets] $($uri.AbsolutePath)"
    } catch {
      Write-Warning "No se pudo guardar $absoluteUri : $($_.Exception.Message)"
      continue
    }
  }
  if ([IO.Path]::GetExtension($destination).ToLowerInvariant() -eq '.css') {
    try {
      $css = Get-Content -LiteralPath $destination -Raw
      Find-AssetUrls $css $uri
    } catch {}
  }
}

# 3. Reescribir URLs en hojas de estilo capturadas
$fileToSource = @{}
foreach ($entry in $mapping.GetEnumerator()) { $fileToSource[$entry.Value] = $entry.Key }
Get-ChildItem -LiteralPath $assetFolder -Filter '*.css' -File | ForEach-Object {
  if (!$fileToSource.ContainsKey($_.Name)) { return }
  $cssSource = [Uri]$fileToSource[$_.Name]
  $css = Get-Content -LiteralPath $_.FullName -Raw
  if ($null -eq $css) { return }
  $rewritten = [regex]::Replace($css, '(?i)url\(\s*(?<quote>["'']?)(?<url>[^"'')]+)\k<quote>\s*\)', {
    param($match)
    $assetUri = Resolve-CloneUri $match.Groups['url'].Value.Trim() $cssSource
    if ($null -ne $assetUri -and $mapping.ContainsKey($assetUri.AbsoluteUri)) {
      return "url('/wp-clone/$($mapping[$assetUri.AbsoluteUri])')"
    }
    return $match.Value
  })
  if ($rewritten -ne $css) { $rewritten | Set-Content -LiteralPath $_.FullName -Encoding utf8 }
}

# 4. Lista de mapeos de enlaces internos para navegación 100% local
$linkReplacements = @(
  @{ From = 'https://hotelumaru.com/es/'; To = '/' },
  @{ From = 'https://hotelumaru.com/es'; To = '/' },
  @{ From = 'https://hotelumaru.com/'; To = '/' },
  @{ From = 'https://hotelumaru.com/nosotros/'; To = '/nosotros/' },
  @{ From = 'https://hotelumaru.com/es/nosotros/'; To = '/nosotros/' },
  @{ From = 'https://hotelumaru.com/habitaciones/'; To = '/habitaciones/' },
  @{ From = 'https://hotelumaru.com/es/habitaciones/'; To = '/habitaciones/' },
  @{ From = 'https://hotelumaru.com/experiencias/'; To = '/experiencias/' },
  @{ From = 'https://hotelumaru.com/es/experiencias/'; To = '/experiencias/' },
  @{ From = 'https://hotelumaru.com/galeria/'; To = '/galeria/' },
  @{ From = 'https://hotelumaru.com/galeria'; To = '/galeria/' },
  @{ From = 'https://hotelumaru.com/es/galeria/'; To = '/galeria/' },
  @{ From = 'https://hotelumaru.com/contacto/'; To = '/contacto/' },
  @{ From = 'https://hotelumaru.com/es/contacto/'; To = '/contacto/' },
  @{ From = 'https://hotelumaru.com/destinos/'; To = '/destinos/' },
  @{ From = 'https://hotelumaru.com/es/destinos/'; To = '/destinos/' },
  @{ From = 'https://hotelumaru.com/arte-y-cultura/'; To = '/arte-y-cultura/' },
  @{ From = 'https://hotelumaru.com/es/arte-y-cultura/'; To = '/arte-y-cultura/' },
  @{ From = 'https://hotelumaru.com/festividades-2/'; To = '/festividades-2/' },
  @{ From = 'https://hotelumaru.com/festividades-2'; To = '/festividades-2/' },
  @{ From = 'https://hotelumaru.com/es/festividades-2/'; To = '/festividades-2/' },
  @{ From = 'https://hotelumaru.com/naturaleza-andina/'; To = '/naturaleza-andina/' },
  @{ From = 'https://hotelumaru.com/es/naturaleza-andina/'; To = '/naturaleza-andina/' },
  @{ From = 'https://hotelumaru.com/ruta-gastronomica/'; To = '/ruta-gastronomica/' },
  @{ From = 'https://hotelumaru.com/es/ruta-gastronomica/'; To = '/ruta-gastronomica/' },
  @{ From = 'https://hotelumaru.com/experiencias-umaru/'; To = '/experiencias-umaru/' },
  @{ From = 'https://hotelumaru.com/es/experiencias-umaru/'; To = '/experiencias-umaru/' },
  @{ From = 'https://hotelumaru.com/terminos-y-condiciones-de-uso-y-reserva/'; To = '/terminos-y-condiciones-de-uso-y-reserva/' },
  @{ From = 'https://hotelumaru.com/es/terminos-y-condiciones-de-uso-y-reserva/'; To = '/terminos-y-condiciones-de-uso-y-reserva/' },
  @{ From = 'https://hotelumaru.com/libro-de-reclamaciones/'; To = '/libro-de-reclamaciones/' },
  @{ From = 'https://hotelumaru.com/es/libro-de-reclamaciones/'; To = '/libro-de-reclamaciones/' },
  @{ From = 'https://hotelumaru.com/producto/habitacion-king-con-vista-al-valle/'; To = '/producto/habitacion-king-con-vista-al-valle/' },
  @{ From = 'https://hotelumaru.com/es/producto/habitacion-king-con-vista-al-valle/'; To = '/producto/habitacion-king-con-vista-al-valle/' },
  @{ From = 'https://hotelumaru.com/producto/matrimonial-superior-con-balcon/'; To = '/producto/matrimonial-superior-con-balcon/' },
  @{ From = 'https://hotelumaru.com/es/producto/matrimonial-superior-con-balcon/'; To = '/producto/matrimonial-superior-con-balcon/' },
  @{ From = 'https://hotelumaru.com/producto/matrimonial-estandar/'; To = '/producto/matrimonial-estandar/' },
  @{ From = 'https://hotelumaru.com/es/producto/matrimonial-estandar/'; To = '/producto/matrimonial-estandar/' },
  @{ From = 'https://hotelumaru.com/producto/habitacion-triple-familiar/'; To = '/producto/habitacion-triple-familiar/' },
  @{ From = 'https://hotelumaru.com/es/producto/habitacion-triple-familiar/'; To = '/producto/habitacion-triple-familiar/' },
  @{ From = 'https://hotelumaru.com/producto/habitacion-doble/'; To = '/producto/habitacion-doble/' },
  @{ From = 'https://hotelumaru.com/es/producto/habitacion-doble/'; To = '/producto/habitacion-doble/' }
)

# 5. Reescribir y guardar cada página localmente
$orderedMap = $mapping.GetEnumerator() | Sort-Object { $_.Key.Length } -Descending

foreach ($entry in $downloadedPages.GetEnumerator()) {
  $relPath = $entry.Key
  $pageData = $entry.Value
  $html = $pageData.Html

  # Reemplazar recursos estáticos por copias locales en /wp-clone/
  foreach ($m in $orderedMap) {
    $html = $html.Replace($m.Key, (Local-CloneUrl $m.Key))
    $html = $html.Replace($m.Key.Replace('https://', '//'), (Local-CloneUrl $m.Key))
    $html = $html.Replace($m.Key.Replace('/', '\/'), (Local-CloneUrl $m.Key).Replace('/', '\/'))
  }

  # Reemplazar enlaces internos para navegación local fluida
  foreach ($rep in $linkReplacements) {
    $html = $html.Replace("href=""$($rep.From)""", "href=""$($rep.To)""")
    $html = $html.Replace("href='$($rep.From)'", "href='$($rep.To)'")
    $html = $html.Replace("href=\""$($rep.From)\""", "href=\""$($rep.To)\""")
  }

  # Optimización: Reproducir video de fondo automáticamente en caso de estar presente
  $html = $html.Replace('<video class="elementor-background-video-hosted" role="presentation" autoplay muted playsinline loop></video>', '<video class="elementor-background-video-hosted" role="presentation" autoplay muted playsinline loop src="/wp-clone/FD8A7C6F9D6A1516-Pagina-web-1.mp4"></video>')

  # Guardar archivo destino
  $outFilePath = Join-Path $projectRoot $relPath
  $outDir = Split-Path -Parent $outFilePath
  if (!(Test-Path -LiteralPath $outDir)) {
    New-Item -ItemType Directory -Force -Path $outDir | Out-Null
  }
  $html | Set-Content -LiteralPath $outFilePath -Encoding utf8
  Write-Host "Generada página local: $relPath"

  # También generar alias bajo /es/<sección> para compatibilidad de rutas
  if ($pageData.Route -ne '/') {
    $esRelPath = "es" + $pageData.Route + "index.html"
    $esFilePath = Join-Path $projectRoot $esRelPath
    $esDir = Split-Path -Parent $esFilePath
    if (!(Test-Path -LiteralPath $esDir)) {
      New-Item -ItemType Directory -Force -Path $esDir | Out-Null
    }
    $html | Set-Content -LiteralPath $esFilePath -Encoding utf8
  }
}

$mapping | ConvertTo-Json | Set-Content -LiteralPath $manifestPath -Encoding utf8
Write-Host "Sitio completo clonado con éxito. Total recursos locales: $($mapping.Count)"
