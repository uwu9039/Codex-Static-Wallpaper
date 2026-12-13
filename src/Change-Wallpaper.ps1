param(
  [Parameter(Position = 0)]
  [string]$ImagePath = "",
  [string]$Lang = ""
)

$ErrorActionPreference = "Stop"
$srcDir = Split-Path -Parent $MyInvocation.MyCommand.Path
. (Join-Path $srcDir "WallpaperHelper.ps1")

$runtimeDir = Get-CodexWallpaperRuntimeDir
$langCode = Resolve-UiLang $Lang $runtimeDir
$ui = Get-UiStrings $langCode

if (-not (Test-Path -LiteralPath $runtimeDir)) {
  Write-Host $ui.ChangeNotInstalled -ForegroundColor Yellow
  exit 1
}

Write-Host $ui.ChangeTipFrosted -ForegroundColor Cyan

if ([string]::IsNullOrWhiteSpace($ImagePath)) {
  Add-Type -AssemblyName System.Windows.Forms
  $dlg = [System.Windows.Forms.OpenFileDialog]::new()
  $dlg.Title = $ui.ChangePickerTitle
  $dlg.Filter = $ui.ChangePickerFilter
  if ($dlg.ShowDialog() -ne [System.Windows.Forms.DialogResult]::OK) {
    Write-Host $ui.ChangeCancelled
    exit 0
  }
  $ImagePath = $dlg.FileName
}

$newWallpaper = Install-WallpaperImage $ImagePath $runtimeDir $langCode

$trackedFiles = @(
  (Join-Path $runtimeDir "Launch-Codex.ps1"),
  (Join-Path $runtimeDir "Launch-Codex.vbs"),
  (Join-Path $runtimeDir "WallpaperHelper.ps1"),
  (Join-Path $runtimeDir "wallpaper.css"),
  $newWallpaper,
  (Join-Path $runtimeDir "codex.ico")
)
Save-InstallManifest $runtimeDir $trackedFiles (Get-CodexShortcutPaths $langCode) $langCode

Write-Host ($ui.ChangeDone -f $newWallpaper) -ForegroundColor Green

$launchScript = Join-Path $runtimeDir "Launch-Codex.ps1"
& powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File $launchScript -ApplyOnly -Lang $langCode | Out-Null

Write-Host $ui.ChangeAppliedHint
exit 0
