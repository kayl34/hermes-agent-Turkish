<#
 Hermes Agent Türkçe Dil Paketi 1.0.6 - Windows kurulumu (Hermes Agent v1.0.6)
 Çoğu kullanıcı için Kur.bat'a çift tıklamak yeterlidir. Python, Node.js veya geliştirme aracı gerekmez.

 Varsayılan: yalnızca dil paketi (hazır Hermes Desktop kurulumu için). Sohbetlere, hafızaya,
 config.yaml'a, anahtarlara ve skill'lere dokunmaz; yalnızca <Hermes>\locales içine bir dosya yazar.

 İleri düzey (Hermes'i kaynak koddan kuranlar için):
   -Patches   Desktop kaynak yamalarını da uygular (git deposu gerekir)
   -Build     Yamalardan sonra Desktop'ı derler (node + pnpm gerekir)
   -Check     Hiçbir şey değiştirmeden denetler
   -Force     Sürüm uyuşmazlığını yok say (önerilmez)
   -Interactive  Sonunda dili Türkçe yapmayı sorar (Kur.bat bunu kullanır)
#>
[CmdletBinding()]
param(
  [string]$HermesHome = '', [string]$Checkout = '',
  [switch]$Patches, [switch]$Build, [switch]$Check, [switch]$Force, [switch]$Interactive
)
$ErrorActionPreference = 'Stop'
$Here = $PSScriptRoot
$Want = 'v1.0.6'
try { [Console]::OutputEncoding = [System.Text.Encoding]::UTF8 } catch {}
function Say($t) { Write-Host $t }
function Fail($t) { Write-Host ''; Write-Host "HATA: $t" -ForegroundColor Red; Write-Host 'Hiçbir şey değiştirilmedi.'; exit 1 }
function Test-Git { param([string[]]$GitArgs) $old = $ErrorActionPreference; $ErrorActionPreference = 'Continue'; & git @GitArgs *> $null; $ok = ($LASTEXITCODE -eq 0); $ErrorActionPreference = $old; $ok }

Say ''
Say '=== Hermes Agent Türkçe Dil Paketi 1.0.6 - Kurulum ==='
Say 'Çeviri ve geliştirme: İlkay Engin — Kayl Turkish (ücretsiz topluluk çalışması)'
Say ''

# 1. Hermes'i bul
$cands = @()
if ($HermesHome) { $cands += $HermesHome }
if ($env:HERMES_HOME) { $cands += $env:HERMES_HOME }
$cands += (Join-Path $env:LOCALAPPDATA 'hermes')
$HermesHome = $cands | Where-Object { $_ -and (Test-Path (Join-Path $_ 'bin\hermes.exe')) } | Select-Object -First 1
if (-not $HermesHome) { $HermesHome = $cands | Where-Object { $_ -and (Test-Path (Join-Path $_ 'config.yaml')) } | Select-Object -First 1 }
if (-not $HermesHome) { Fail 'Hermes Agent bulunamadı. Önce Hermes Agent v1.0.6 kurulu olmalı (aranan yer: %LOCALAPPDATA%\hermes).' }
Say "Hermes konumu : $HermesHome"

# 2. Sürümü bul
$exe = Join-Path $HermesHome 'bin\hermes.exe'
$ver = $null
if (Test-Path $exe) {
  $old = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
  $out = (& $exe --version 2>&1 | Out-String)
  $ErrorActionPreference = $old
  if ($out -match 'Hermes Agent (v\d+\.\d+\.\d+)') { $ver = $Matches[1] }
}
if (-not $ver) { Fail 'Hermes sürümü okunamadı (hermes.exe --version).' }
Say "Hermes sürümü: $ver"
if ($ver -ne $Want -and -not $Force) { Fail "Bu paket yalnızca Hermes $Want içindir; sizde $ver var. Hermes'in sürümünüze uygun bir dil paketi çıkmasını bekleyin." }

# 3. Kaynak yamaları (isteğe bağlı)
$todo = @()
if ($Patches -or $Build) {
  if (-not $Checkout) { $Checkout = Join-Path $HermesHome 'hermes-agent' }
  if (-not (Test-Path (Join-Path $Checkout '.git'))) { Fail "Kaynak yamaları için Hermes git klasörü bulunamadı: $Checkout" }
  foreach ($p in (Get-ChildItem (Join-Path $Here 'patches') -Filter '000*.patch' | Sort-Object Name)) {
    if (Test-Git @('-C', $Checkout, 'apply', '--reverse', '--check', $p.FullName)) { Say "  yama zaten uygulanmış: $($p.Name)"; continue }
    if (-not (Test-Git @('-C', $Checkout, 'apply', '--check', $p.FullName))) { Fail "Yama uygulanamıyor: $($p.Name)" }
    $todo += $p
  }
}
if ($Check) { Say ''; Say 'Denetim tamam: kurulum yapılabilir.'; exit 0 }

$running = Get-Process -Name 'Hermes' -ErrorAction SilentlyContinue
$Locales = Join-Path $HermesHome 'locales'
$Target = Join-Path $Locales 'tr.desktop.yaml'
$Marker = Join-Path $Locales '.hermes-agent-turkish.json'
New-Item -ItemType Directory -Force $Locales | Out-Null
$backup = $null
if ((Test-Path $Target) -and -not (Test-Path $Marker)) { $backup = "$Target.bak-$(Get-Date -Format yyyyMMddHHmmss)"; Copy-Item $Target $backup }
Copy-Item (Join-Path $Here 'pack\tr.desktop.yaml') $Target -Force
Say "Dil paketi kuruldu: $Target"
$applied = @()
foreach ($p in $todo) { & git -C $Checkout apply $p.FullName; if ($LASTEXITCODE -ne 0) { Fail "Yama uygulanamadı: $($p.Name)" }; $applied += $p.Name; Say "  yama uygulandı: $($p.Name)" }
if ($Build) { Push-Location (Join-Path $Checkout 'apps\desktop'); try { & pnpm run pack; if ($LASTEXITCODE -ne 0) { Fail 'Desktop derlenemedi (pnpm run pack).' } } finally { Pop-Location } }

# 4. İsteğe bağlı: dili Türkçe yap
$prevLang = $null; $langChanged = $false
if ($Interactive -and (Test-Path $exe)) {
  $a = Read-Host "Hermes'in dilini şimdi Türkçe yapayım mı? (E/H)"
  if ($a -match '^[eEyY]') {
    $old = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
    $prevLang = ((& $exe config get display.language 2>$null | Out-String).Trim() -split "\s+" | Select-Object -Last 1)
    & $exe config set display.language tr *> $null
    $ok = ($LASTEXITCODE -eq 0); $ErrorActionPreference = $old
    if ($ok) { $langChanged = ($prevLang -ne 'tr'); Say 'Dil ayarı Türkçe yapıldı.' } else { Say 'Dil ayarı değiştirilemedi; Ayarlar > Görünüm > Dil bölümünden seçebilirsiniz.' }
  }
}
$prev = if (Test-Path $Marker) { Get-Content $Marker -Raw | ConvertFrom-Json } else { $null }
$pl = @(); if ($prev) { $pl += @($prev.patches) }; $pl += $applied
@{ version = '1.0.6'; hermes = $Want; checkout = $(if ($Checkout) { $Checkout } else { '' }); backup = $(if ($backup) { $backup } elseif ($prev) { $prev.backup } else { $null });
   patches = $pl; languageChanged = ($langChanged -or ($prev -and $prev.languageChanged)); previousLanguage = $(if ($prevLang) { $prevLang } elseif ($prev) { $prev.previousLanguage } else { $null }) } |
  ConvertTo-Json | Set-Content $Marker -Encoding utf8

Say ''
Say 'KURULUM TAMAMLANDI.'
if ($running) { Say 'Hermes Desktop şu an açık: dil paketini görmek için Hermes''i tamamen kapatıp yeniden açın.' }
Say "Hermes'i (arka uç dahil) yeniden başlattıktan sonra: Ayarlar > Görünüm > Dil > Türkçe."
Say 'Sohbetleriniz, hafızanız ve ayarlarınız değiştirilmedi.'
if ($todo.Count -gt 0 -and -not $Build) { Say 'Not: Kaynak yamaları Desktop''ın yeniden derlenmesiyle görünür (-Build).' }
exit 0
