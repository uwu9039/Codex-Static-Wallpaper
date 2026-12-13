param(
  [switch]$Yes,
  [string]$Lang = ""
)

$ErrorActionPreference = "Stop"
$srcDir = Split-Path -Parent $MyInvocation.MyCommand.Path
. (Join-Path $srcDir "WallpaperHelper.ps1")

$runtimeDir = Get-CodexWallpaperRuntimeDir
$manifestPath = Join-Path $runtimeDir "install-manifest.json"
$langCode = Resolve-UiLang $Lang $runtimeDir
$ui = Get-UiStrings $langCode

Write-Host $ui.UninstallBanner -ForegroundColor Cyan

# Safety guard: strictly refuse unexpected runtime targets (never drive root, Desktop, AppData, or source dir)
if ([IO.Path]::GetFileName($runtimeDir) -ne "CodexStaticWallpaper") {
  Write-Host ($ui.UninstallSafeAbort -f $runtimeDir) -ForegroundColor Red
  exit 1
}

if (-not $Yes) {
  $ans = Read-Host $ui.UninstallConfirm
  if ($ans -notin @("y", "Y", "yes", "YES")) {
    Write-Host $ui.UninstallCancelled
    exit 0
  }
}

$candidateFiles = [System.Collections.Generic.HashSet[string]]::new([StringComparer]::OrdinalIgnoreCase)
$candidateShortcuts = [System.Collections.Generic.HashSet[string]]::new([StringComparer]::OrdinalIgnoreCase)

foreach ($dir in (Get-CodexShortcutDirs)) {
  foreach ($sName in $ui.AllShortcutNames) {
    $null = $candidateShortcuts.Add((Join-Path $dir $sName))
  }
}

foreach ($knownName in @(
  "Launch-Codex.ps1", "Launch-Codex.vbs", "WallpaperHelper.ps1", "wallpaper.css",
  "wallpaper.webp", "wallpaper.png", "wallpaper.jpg", "wallpaper.jpeg",
  "codex.ico", "last-status.txt", "install-manifest.json"
)) {
  $null = $candidateFiles.Add((Join-Path $runtimeDir $knownName))
}

if (Test-Path -LiteralPath $manifestPath) {
  try {
    $manifest = [IO.File]::ReadAllText($manifestPath, [Text.Encoding]::UTF8) | ConvertFrom-Json
    if ($manifest -and $manifest.shortcuts) {
      foreach ($s in $manifest.shortcuts) {
        if ($s -and $s.ToString().EndsWith(".lnk", [StringComparison]::OrdinalIgnoreCase)) {
          $null = $candidateShortcuts.Add($s.ToString())
        }
      }
    }
    if ($manifest -and $manifest.files) {
      foreach ($f in $manifest.files) {
        if (-not $f) { continue }
        $fullFile = [IO.Path]::GetFullPath($f.ToString())
        if ($fullFile.StartsWith($runtimeDir + [IO.Path]::DirectorySeparatorChar, [StringComparison]::OrdinalIgnoreCase)) {
          $null = $candidateFiles.Add($fullFile)
        }
      }
    }
  } catch {
    Write-Host $ui.UninstallWarnManifest -ForegroundColor Yellow
  }
}

$removedCount = 0
foreach ($lnk in $candidateShortcuts) {
  if (Test-Path -LiteralPath $lnk) {
    Remove-Item -LiteralPath $lnk -Force
    Write-Host ($ui.UninstallRemovedLnk -f $lnk)
    $removedCount++
  }
}

foreach ($file in $candidateFiles) {
  if (Test-Path -LiteralPath $file) {
    Remove-Item -LiteralPath $file -Force
    Write-Host ($ui.UninstallRemovedFile -f $file)
    $removedCount++
  }
}

if (Test-Path -LiteralPath $runtimeDir) {
  $remaining = @(Get-ChildItem -LiteralPath $runtimeDir -Force -ErrorAction SilentlyContinue)
  if ($remaining.Count -eq 0) {
    Remove-Item -LiteralPath $runtimeDir -Force
    Write-Host ($ui.UninstallRemovedDir -f $runtimeDir)
  } else {
    Write-Host ($ui.UninstallKeptDir -f $runtimeDir) -ForegroundColor Yellow
  }
}

if ($removedCount -eq 0) {
  Write-Host $ui.UninstallNone -ForegroundColor Yellow
} else {
  Write-Host $ui.UninstallDone -ForegroundColor Green
  Write-Host $ui.UninstallCloseHint
}
exit 0
