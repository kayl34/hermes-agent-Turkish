<#
 Hermes Agent Türkçe Dil Paketi 1.0.6 - Windows kaldırma. Kaldir.bat'a çift tıklamanız yeterlidir.
 Dil paketini kaldırır, bu paketin uyguladığı Desktop yamalarını geri alır, varsa önceki tr.desktop.yaml'ı geri koyar.
 Sohbetlere, hafızaya, ayarlara, anahtarlara ve skill'lere dokunmaz.
   -Build   Yamalar geri alındıysa Desktop'ı yeniden derler (node + pnpm gerekir)
#>
[CmdletBinding()]
param([string]$HermesHome = '', [string]$Checkout = '', [switch]$Build)
$ErrorActionPreference = 'Stop'
try { [Console]::OutputEncoding = [System.Text.Encoding]::UTF8 } catch {}
function Say($t) { Write-Host $t }
function Test-Git { param([string[]]$GitArgs) $old = $ErrorActionPreference; $ErrorActionPreference = 'Continue'; & git @GitArgs *> $null; $ok = ($LASTEXITCODE -eq 0); $ErrorActionPreference = $old; $ok }
Say ''
Say '=== Hermes Agent Türkçe Dil Paketi 1.0.6 - Kaldırma ==='
$cands = @(); if ($HermesHome) { $cands += $HermesHome }; if ($env:HERMES_HOME) { $cands += $env:HERMES_HOME }; $cands += (Join-Path $env:LOCALAPPDATA 'hermes')
$HermesHome = $cands | Where-Object { $_ -and (Test-Path (Join-Path $_ 'locales\.hermes-agent-turkish.json')) } | Select-Object -First 1
if (-not $HermesHome) { Say 'Bu paketin kurulu olduğu bir Hermes bulunamadı; yapılacak bir şey yok.'; exit 0 }
Say "Hermes konumu: $HermesHome"
$Locales = Join-Path $HermesHome 'locales'
$Target = Join-Path $Locales 'tr.desktop.yaml'
$Marker = Join-Path $Locales '.hermes-agent-turkish.json'
$m = Get-Content $Marker -Raw | ConvertFrom-Json
$exe = Join-Path $HermesHome 'bin\hermes.exe'
if ($m.languageChanged -and (Test-Path $exe)) {
  $lang = if ($m.previousLanguage -and $m.previousLanguage -ne 'tr') { $m.previousLanguage } else { 'en' }
  $old = $ErrorActionPreference; $ErrorActionPreference = 'Continue'; & $exe config set display.language $lang *> $null; $ErrorActionPreference = $old
  Say "Dil ayarı geri alındı: $lang"
}
if (-not $Checkout) { $Checkout = $m.checkout }
$list = @($m.patches | Where-Object { $_ }); [array]::Reverse($list)
$reversed = 0
foreach ($name in $list) {
  $p = Join-Path (Join-Path $PSScriptRoot 'patches') $name
  if ($Checkout -and (Test-Path $p) -and (Test-Git @('-C', $Checkout, 'apply', '--reverse', '--check', $p))) { & git -C $Checkout apply --reverse $p; $reversed++; Say "  yama geri alındı: $name" }
  else { Say "  yama atlandı (uygulanmamış ya da değişmiş): $name" }
}
Remove-Item $Target -Force -ErrorAction SilentlyContinue
if ($m.backup -and (Test-Path $m.backup)) { Move-Item $m.backup $Target -Force; Say '  önceki tr.desktop.yaml geri konuldu' }
Remove-Item $Marker -Force
if ($Build -and $reversed -gt 0) { Push-Location (Join-Path $Checkout 'apps\desktop'); try { & pnpm run pack } finally { Pop-Location } }
Say ''
Say 'KALDIRMA TAMAMLANDI. Hermes''i tamamen kapatıp yeniden açın.'
Say 'Sohbetleriniz, hafızanız ve ayarlarınız değiştirilmedi.'
exit 0
