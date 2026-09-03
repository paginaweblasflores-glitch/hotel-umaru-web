$ErrorActionPreference = 'Stop'

# Public routes that form the guest-facing Hotel Umaru site. The script uses the
# existing public site only as a source for assets owned by the hotel.
$routes = @(
  'https://hotelumaru.com/es/',
  'https://hotelumaru.com/es/habitaciones/',
  'https://hotelumaru.com/es/experiencias/',
  'https://hotelumaru.com/es/nosotros/',
  'https://hotelumaru.com/es/contacto/',
  'https://hotelumaru.com/es/galeria/',
  'https://hotelumaru.com/es/destinos/',
  'https://hotelumaru.com/es/arte-y-cultura/',
  'https://hotelumaru.com/es/festividades-2/',
  'https://hotelumaru.com/es/naturaleza-andina/',
  'https://hotelumaru.com/es/ruta-gastronomica/',
  'https://hotelumaru.com/es/experiencias-umaru/',
  'https://hotelumaru.com/es/accommodation/habitacion-king-con-vista-al-valle/',
  'https://hotelumaru.com/es/accommodation/matrimonial-superior-con-balcon/',
  'https://hotelumaru.com/es/accommodation/matrimonial-estandar/',
  'https://hotelumaru.com/es/accommodation/habitacion-triple-familiar/',
  'https://hotelumaru.com/es/accommodation/habitacion-doble/'
)

$destination = Join-Path $PSScriptRoot '..\public\assets\original'
New-Item -ItemType Directory -Path $destination -Force | Out-Null
$allUrls = [System.Collections.Generic.HashSet[string]]::new()

foreach ($route in $routes) {
  Write-Host "Leyendo $route"
  $html = (Invoke-WebRequest -Uri $route -UseBasicParsing).Content
  $matches = [regex]::Matches($html, 'https?://hotelumaru\.com/wp-content/uploads/[^"''\s)]+')
  foreach ($match in $matches) {
    $url = $match.Value -replace '&amp;', '&'
    [void]$allUrls.Add($url)
  }
}

$manifest = @()
foreach ($url in $allUrls) {
  $uri = [Uri]$url
  $filename = [IO.Path]::GetFileName($uri.LocalPath)
  if ([string]::IsNullOrWhiteSpace($filename)) { continue }
  $hash = [BitConverter]::ToString((New-Object Security.Cryptography.SHA1Managed).ComputeHash([Text.Encoding]::UTF8.GetBytes($url))).Replace('-','').Substring(0,8)
  $safeName = ('{0}-{1}' -f $hash, $filename)
  $path = Join-Path $destination $safeName
  try {
    if (!(Test-Path $path)) { Invoke-WebRequest -Uri $url -OutFile $path -UseBasicParsing }
    $manifest += [pscustomobject]@{ source = $url; file = "original/$safeName" }
  } catch { Write-Warning "No se pudo descargar $url" }
}

$manifest | ConvertTo-Json -Depth 3 | Set-Content -Path (Join-Path $destination 'manifest.json') -Encoding utf8
Write-Host "Recursos descargados: $($manifest.Count)"
