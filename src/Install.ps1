param(
  [Parameter(Position = 0)]
  [string]$ImagePath = "",
  [string]$Lang = ""
)

$ErrorActionPreference = "Stop"
$srcDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$repoRoot = Split-Path -Parent $srcDir
. (Join-Path $srcDir "WallpaperHelper.ps1")

$langCode = Resolve-UiLang $Lang
$ui = Get-UiStrings $langCode

Write-Host $ui.InstallBanner -ForegroundColor Cyan

$pkg = Get-AppxPackage -Name "OpenAI.Codex" -ErrorAction SilentlyContinue | Select-Object -First 1
$aliasExe = Join-Path $env:LOCALAPPDATA "Microsoft\WindowsApps\chatgpt-desktop.exe"
if (-not $pkg -or -not (Test-Path -LiteralPath $aliasExe)) {
  Write-Host $ui.InstallErrMissingStore -ForegroundColor Red
  exit 1
}

if ([string]::IsNullOrWhiteSpace($ImagePath)) {
  $ImagePath = Join-Path $repoRoot "assets\wallpaper.webp"
}
if (-not (Test-Path -LiteralPath $ImagePath)) {
  Write-Host ($ui.InstallErrMissingDefault -f $ImagePath) -ForegroundColor Red
  exit 1
}

$runtimeDir = Get-CodexWallpaperRuntimeDir
New-Item -ItemType Directory -Path $runtimeDir -Force | Out-Null

$filesToCopy = @("Launch-Codex.ps1", "Launch-Codex.vbs", "WallpaperHelper.ps1", "wallpaper.css")
$deployedFiles = [System.Collections.Generic.List[string]]::new()
foreach ($f in $filesToCopy) {
  $srcFile = Join-Path $srcDir $f
  $dstFile = Join-Path $runtimeDir $f
  Copy-Item -LiteralPath $srcFile -Destination $dstFile -Force
  $deployedFiles.Add($dstFile)
}

Write-Host $ui.InstallStep1
$deployedWallpaper = Install-WallpaperImage $ImagePath $runtimeDir $langCode
$deployedFiles.Add($deployedWallpaper)

Write-Host $ui.InstallStep2
$icoDest = Join-Path $runtimeDir "codex.ico"
$highResCandidates = @(
  (Join-Path $pkg.InstallLocation "app\resources\icon-chatgpt.ico"),
  (Join-Path $pkg.InstallLocation "app\resources\chatgpt-app-light.ico"),
  (Join-Path $pkg.InstallLocation "app\resources\chatgpt-app-dark.ico")
)
$copiedIcon = $false
foreach ($cand in $highResCandidates) {
  if (Test-Path -LiteralPath $cand) {
    Copy-Item -LiteralPath $cand -Destination $icoDest -Force
    $copiedIcon = $true
    break
  }
}
if (-not $copiedIcon) {
  Add-Type -AssemblyName System.Drawing
  $chatExe = Join-Path $pkg.InstallLocation "app\ChatGPT.exe"
  $icon = [System.Drawing.Icon]::ExtractAssociatedIcon($chatExe)
  $fs = [IO.FileStream]::new($icoDest, [IO.FileMode]::Create)
  try { $icon.Save($fs) } finally { $fs.Dispose(); $icon.Dispose() }
}
$deployedFiles.Add($icoDest)

Write-Host $ui.InstallStep3
# Clean up opposite-locale shortcut if reinstalling with another language
foreach ($dir in (Get-CodexShortcutDirs)) {
  foreach ($altName in $ui.AllShortcutNames) {
    if ($altName -ne $ui.ShortcutName) {
      $altPath = Join-Path $dir $altName
      if (Test-Path -LiteralPath $altPath) {
        Remove-Item -LiteralPath $altPath -Force
      }
    }
  }
}

$shortcuts = Get-CodexShortcutPaths $langCode
$wsh = New-Object -ComObject WScript.Shell
$vbsRuntime = Join-Path $runtimeDir "Launch-Codex.vbs"
foreach ($lnkPath in $shortcuts) {
  $parentDir = Split-Path -Parent $lnkPath
  if (-not (Test-Path -LiteralPath $parentDir)) {
    New-Item -ItemType Directory -Path $parentDir -Force | Out-Null
  }
  $sc = $wsh.CreateShortcut($lnkPath)
  $sc.TargetPath = "$env:SystemRoot\System32\wscript.exe"
  $sc.Arguments = "`"$vbsRuntime`""
  $sc.WorkingDirectory = $runtimeDir
  $sc.IconLocation = "$icoDest,0"
  $sc.Description = $ui.ShortcutDesc
  $sc.Save()
}

Write-Host $ui.InstallStep4
Save-InstallManifest $runtimeDir $deployedFiles.ToArray() $shortcuts $langCode

$launchScript = Join-Path $runtimeDir "Launch-Codex.ps1"
& powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File $launchScript -ApplyOnly -Lang $langCode | Out-Null

Write-Host ""
Write-Host ($ui.InstallDone -f $runtimeDir) -ForegroundColor Green
Write-Host $ui.InstallUsageHdr -ForegroundColor Yellow
Write-Host $ui.InstallUsage1
Write-Host $ui.InstallUsage2
Write-Host $ui.InstallUsage3
exit 0
