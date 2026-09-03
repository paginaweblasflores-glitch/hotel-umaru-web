param(
  [string]$SourceUrl = 'https://hotelumaru.com/es/'
)

$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path -Parent $PSScriptRoot
$assetFolder = Join-Path $projectRoot 'public\wp-clone'
$outputPage = Join-Path $projectRoot 'index.html'
New-Item -ItemType Directory -Force -Path $assetFolder | Out-Null

$mapping = @{}
$queue = [System.Collections.Generic.Queue[string]]::new()
$queued = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)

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

Write-Host "Descargando la fuente de $SourceUrl"
$sourceUri = [Uri]$SourceUrl
$html = (Invoke-WebRequest -Uri $sourceUri -UseBasicParsing).Content
$decodedMarkup = [System.Net.WebUtility]::HtmlDecode($html) -replace '\\/', '/'
Find-AssetUrls $decodedMarkup $sourceUri

$downloaded = 0
while ($queue.Count -gt 0) {
  $absoluteUri = $queue.Dequeue()
  $uri = [Uri]$absoluteUri
  $name = Get-CloneName $uri
  $destination = Join-Path $assetFolder $name
  $mapping[$absoluteUri] = $name
  if (!(Test-Path -LiteralPath $destination)) {
    try {
      Write-Host "Obteniendo $($uri.AbsoluteUri)"
      Invoke-WebRequest -Uri $uri -OutFile $destination -UseBasicParsing -TimeoutSec 25
      $downloaded++
      Write-Host "[$downloaded] $($uri.AbsolutePath)"
    } catch {
      Write-Warning "No se pudo guardar $absoluteUri"
      continue
    }
  }
  if ([IO.Path]::GetExtension($destination).ToLowerInvariant() -eq '.css') {
    $css = Get-Content -LiteralPath $destination -Raw
    Find-AssetUrls $css $uri
  }
}

# Rewrite every captured source URL to a local static copy. Longest matches first
# prevents the srcset variants from being partially replaced.
$orderedMap = $mapping.GetEnumerator() | Sort-Object { $_.Key.Length } -Descending
foreach ($entry in $orderedMap) {
  $html = $html.Replace($entry.Key, (Local-CloneUrl $entry.Key))
  $html = $html.Replace($entry.Key.Replace('https://', '//'), (Local-CloneUrl $entry.Key))
  $html = $html.Replace($entry.Key.Replace('/', '\/'), (Local-CloneUrl $entry.Key).Replace('/', '\/'))
}

# Rewrite URLs inside captured stylesheets too. Elementor icon fonts use relative
# paths, so this makes the local page retain its original iconography.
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

# The live WordPress app injects telemetry, REST interactions and popups. This
# small local layer keeps the visual source intact and makes the main navigation
# usable without depending on WordPress.
$html = $html.Replace('<video class="elementor-background-video-hosted" role="presentation" autoplay muted playsinline loop></video>', '<video class="elementor-background-video-hosted" role="presentation" autoplay muted playsinline loop src="/wp-clone/FD8A7C6F9D6A1516-Pagina-web-1.mp4"></video>')
$html | Set-Content -LiteralPath $outputPage -Encoding utf8
$mapping | ConvertTo-Json | Set-Content -LiteralPath (Join-Path $assetFolder 'manifest.json') -Encoding utf8
Write-Host "Réplica generada: $outputPage. Recursos locales: $($mapping.Count)"
