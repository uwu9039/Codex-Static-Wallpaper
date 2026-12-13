$ErrorActionPreference = "Stop"

function Get-CodexWallpaperRuntimeDir {
  return [IO.Path]::GetFullPath((Join-Path $env:LOCALAPPDATA "CodexStaticWallpaper"))
}

function Resolve-UiLang([string]$PreferredLang = "", [string]$RuntimeDir = "") {
  if ($PreferredLang -match '^(?i)(zh|en)') {
    return $Matches[1].ToLowerInvariant()
  }
  if (-not [string]::IsNullOrWhiteSpace($RuntimeDir)) {
    $manifestPath = Join-Path $RuntimeDir "install-manifest.json"
    if (Test-Path -LiteralPath $manifestPath) {
      try {
        $manifest = [IO.File]::ReadAllText($manifestPath, [Text.Encoding]::UTF8) | ConvertFrom-Json
        if ($manifest -and $manifest.lang -match '^(?i)(zh|en)$') {
          return $manifest.lang.ToLowerInvariant()
        }
      } catch {}
    }
  }
  if ([System.Globalization.CultureInfo]::CurrentUICulture.Name -like "zh*" -or
      [System.Globalization.CultureInfo]::CurrentCulture.Name -like "zh*") {
    return "zh"
  }
  try {
    $firstLang = (Get-WinUserLanguageList -ErrorAction SilentlyContinue | Select-Object -First 1).LanguageTag
    if ($firstLang -like "zh*") {
      return "zh"
    }
  } catch {}
  return "en"
}

function Get-UiStrings([string]$Lang) {
  if ($Lang -eq "zh") {
    return @{
      ShortcutName              = "Codex (静态壁纸).lnk"
      ShortcutDesc              = "启动 Codex（纯静态壁纸 · 零后台低功耗）"
      AllShortcutNames          = @("Codex (静态壁纸).lnk", "Codex (Wallpaper).lnk")
      WinTitle                  = "Codex 静态壁纸"
      LauncherTitle             = "Codex 静态壁纸启动器"
      ErrMissingAssets          = "未找到壁纸文件或 wallpaper.css，请重新运行安装程序或更换壁纸。"
      ErrMissingCodex           = "未检测到微软商店版 Codex (chatgpt-desktop.exe)。请先安装官方 Codex 客户端。"
      ErrBadSource              = "壁纸文件不存在: {0}"
      ErrBadExt                 = "不支持的图片格式 ({0})，请使用 .webp / .png / .jpg / .jpeg。"
      PromptRestartPlain        = "检测到 Codex 正在以普通模式运行（未开启静态壁纸本地端口）。`r`n`r`n是否重启 Codex 以加载低功耗静态壁纸？（请先确认没有正在执行中的对话任务）"
      InstallBanner             = "=== Codex 静态低功耗壁纸 安装程序 ==="
      InstallErrMissingStore    = "[错误] 未检测到微软商店版 Codex (OpenAI.Codex)。请先从 Microsoft Store 安装官方 Codex 后再运行安装。"
      InstallErrMissingDefault  = "[错误] 未找到默认壁纸: {0}"
      InstallStep1              = "[1/4] 正在处理静态壁纸..."
      InstallStep2              = "[2/4] 正在提取高清官方图标..."
      InstallStep3              = "[3/4] 正在创建桌面与开始菜单快捷方式..."
      InstallStep4              = "[4/4] 正在写入安装清单..."
      InstallDone               = "安装完成！运行目录: {0}"
      InstallUsageHdr           = "使用方式："
      InstallUsage1             = "  1. 双击桌面或开始菜单中的 [Codex (静态壁纸)] 启动即可（也可右键固定到任务栏）。"
      InstallUsage2             = "  2. 如需更换壁纸，双击 Change-Wallpaper.bat 或直接拖图到它上面（个人推荐选择带有磨砂/柔焦质感的图片）。"
      InstallUsage3             = "  3. 完全退出 Codex 全部后台进程请按 Ctrl + Q（点右上角 X 为官方默认的后台隐藏）。"
      ChangeNotInstalled        = "[提示] 尚未安装 Codex 静态壁纸，请先运行 Install.bat。"
      ChangeTipFrosted          = "[个人推荐] 本工具为极简低功耗不开启实时 GPU 毛玻璃模糊，建议优先选用带有磨砂/柔焦质感、背景干净柔和的图片，文字更清晰更省电。"
      ChangePickerTitle         = "选择 Codex 静态壁纸（个人推荐磨砂/柔焦质感图片）"
      ChangePickerFilter        = "图片文件 (*.webp;*.png;*.jpg;*.jpeg)|*.webp;*.png;*.jpg;*.jpeg"
      ChangeCancelled           = "已取消更换壁纸。"
      ChangeDone                = "壁纸已更新为: {0}"
      ChangeAppliedHint         = "若 Codex 当前正在壁纸模式下运行，新壁纸已即时生效；若尚未开启，请用 [Codex (静态壁纸)] 快捷方式启动。"
      UninstallBanner           = "=== Codex 静态低功耗壁纸 安全卸载程序 ==="
      UninstallSafeAbort        = "[安全中止] 检测到异常运行目录名: {0}"
      UninstallConfirm          = "确认卸载 Codex 静态壁纸并移除快捷方式吗？（不会删除你的源码目录与图片原图）[Y/N]"
      UninstallCancelled        = "已取消卸载。"
      UninstallWarnManifest     = "[警告] 读取 install-manifest.json 失败，仅按白名单安全清理。"
      UninstallRemovedLnk       = "已移除快捷方式: {0}"
      UninstallRemovedFile      = "已移除运行文件: {0}"
      UninstallRemovedDir       = "已清理空目录: {0}"
      UninstallKeptDir          = "[安全保留] 目录内存在非本工具生成的其他文件，已保留目录: {0}"
      UninstallNone             = "未检测到已安装的运行文件或快捷方式。"
      UninstallDone             = "卸载完成！你的个人文件与安装包目录均未受任何影响。"
      UninstallCloseHint        = "提示：如果当前 Codex 正在运行壁纸模式，关闭后用原版入口打开即可恢复默认外观。"
    }
  }
  return @{
    ShortcutName              = "Codex (Wallpaper).lnk"
    ShortcutDesc              = "Launch Codex (Static Wallpaper, Zero Daemon, Low Power)"
    AllShortcutNames          = @("Codex (Wallpaper).lnk", "Codex (静态壁纸).lnk")
    WinTitle                  = "Codex Static Wallpaper"
    LauncherTitle             = "Codex Wallpaper Launcher"
    ErrMissingAssets          = "Wallpaper file or wallpaper.css not found. Please re-run Install.bat or Change-Wallpaper.bat."
    ErrMissingCodex           = "Microsoft Store Codex (chatgpt-desktop.exe) was not found. Please install official Codex first."
    ErrBadSource              = "Wallpaper file not found: {0}"
    ErrBadExt                 = "Unsupported image format ({0}). Please use .webp, .png, .jpg, or .jpeg."
    PromptRestartPlain        = "Codex is currently running in standard mode without the local wallpaper debug port.`r`n`r`nRestart Codex to load the low-power static wallpaper? (Ensure no active task is running first.)"
    InstallBanner             = "=== Codex Static Low-Power Wallpaper Installer ==="
    InstallErrMissingStore    = "[Error] Microsoft Store Codex (OpenAI.Codex) was not found. Please install official Codex from Microsoft Store first."
    InstallErrMissingDefault  = "[Error] Default wallpaper not found: {0}"
    InstallStep1              = "[1/4] Preparing static wallpaper..."
    InstallStep2              = "[2/4] Extracting high-resolution official icon..."
    InstallStep3              = "[3/4] Creating Desktop and Start Menu shortcuts..."
    InstallStep4              = "[4/4] Writing install manifest..."
    InstallDone               = "Installation complete! Runtime folder: {0}"
    InstallUsageHdr           = "Next steps:"
    InstallUsage1             = "  1. Launch [Codex (Wallpaper)] from Desktop or Start Menu (right-click to Pin to taskbar)."
    InstallUsage2             = "  2. Run Change-Wallpaper.bat (or drop an image onto it) anytime. (Tip: frosted / soft-focus textures are personally recommended.)"
    InstallUsage3             = "  3. Press Ctrl + Q inside Codex to quit all background processes (clicking X hides the window)."
    ChangeNotInstalled        = "[Info] Codex Static Wallpaper is not installed yet. Please run Install.bat first."
    ChangeTipFrosted          = "[Tip] Real-time GPU blur is disabled for a minimalist, ultra-low-power footprint. Personally recommended: choose an image with a frosted / soft-focus texture for crisp text legibility."
    ChangePickerTitle         = "Select a Codex Static Wallpaper (Frosted / Soft Texture Recommended)"
    ChangePickerFilter        = "Images (*.webp;*.png;*.jpg;*.jpeg)|*.webp;*.png;*.jpg;*.jpeg"
    ChangeCancelled           = "Wallpaper change cancelled."
    ChangeDone                = "Wallpaper updated: {0}"
    ChangeAppliedHint         = "If Codex is already running in wallpaper mode, the new image is live now; otherwise launch via [Codex (Wallpaper)]."
    UninstallBanner           = "=== Codex Static Wallpaper Safe Uninstaller ==="
    UninstallSafeAbort        = "[Safety Abort] Unexpected runtime directory name: {0}"
    UninstallConfirm          = "Uninstall Codex Static Wallpaper and remove its shortcuts? (Your repo folder and source images will NOT be deleted) [Y/N]"
    UninstallCancelled        = "Uninstall cancelled."
    UninstallWarnManifest     = "[Warning] Failed to parse install-manifest.json; falling back to strict whitelist."
    UninstallRemovedLnk       = "Removed shortcut: {0}"
    UninstallRemovedFile      = "Removed runtime file: {0}"
    UninstallRemovedDir       = "Removed empty directory: {0}"
    UninstallKeptDir          = "[Preserved] Non-tool files found; keeping directory: {0}"
    UninstallNone             = "No installed runtime files or shortcuts were found."
    UninstallDone             = "Uninstall complete! Your personal files and source directory are untouched."
    UninstallCloseHint        = "Tip: If Codex is currently running with the wallpaper applied, quit and reopen it normally to restore the default look."
  }
}

function Get-CodexShortcutDirs {
  return @(
    [Environment]::GetFolderPath("Desktop"),
    (Join-Path $env:APPDATA "Microsoft\Windows\Start Menu\Programs")
  )
}

function Get-CodexShortcutPaths([string]$Lang) {
  $ui = Get-UiStrings $Lang
  $list = @()
  foreach ($dir in (Get-CodexShortcutDirs)) {
    $list += (Join-Path $dir $ui.ShortcutName)
  }
  return $list
}

function Clear-OldWallpaperImages([string]$runtimeDir) {
  foreach ($ext in @("webp", "png", "jpg", "jpeg")) {
    $p = Join-Path $runtimeDir "wallpaper.$ext"
    if (Test-Path -LiteralPath $p) {
      Remove-Item -LiteralPath $p -Force
    }
  }
}

function Install-WallpaperImage([string]$sourcePath, [string]$runtimeDir, [string]$Lang = "en") {
  $ui = Get-UiStrings $Lang
  if (-not (Test-Path -LiteralPath $sourcePath)) {
    throw ($ui.ErrBadSource -f $sourcePath)
  }
  $ext = [IO.Path]::GetExtension($sourcePath).ToLowerInvariant()
  if ($ext -notin @(".webp", ".png", ".jpg", ".jpeg")) {
    throw ($ui.ErrBadExt -f $ext)
  }

  Clear-OldWallpaperImages $runtimeDir

  if ($ext -eq ".webp") {
    $dest = Join-Path $runtimeDir "wallpaper.webp"
    Copy-Item -LiteralPath $sourcePath -Destination $dest -Force
    return $dest
  }

  Add-Type -AssemblyName System.Drawing
  $srcImg = [System.Drawing.Image]::FromFile($sourcePath)
  try {
    $maxEdge = 1920
    if ($srcImg.Width -le $maxEdge -and $srcImg.Height -le $maxEdge) {
      $dest = Join-Path $runtimeDir ("wallpaper" + $ext)
      $srcImg.Dispose()
      Copy-Item -LiteralPath $sourcePath -Destination $dest -Force
      return $dest
    }

    $scale = [Math]::Min($maxEdge / [double]$srcImg.Width, $maxEdge / [double]$srcImg.Height)
    $w = [Math]::Max(1, [int][Math]::Round($srcImg.Width * $scale))
    $h = [Math]::Max(1, [int][Math]::Round($srcImg.Height * $scale))
    $bmp = [System.Drawing.Bitmap]::new($w, $h)
    try {
      $g = [System.Drawing.Graphics]::FromImage($bmp)
      try {
        $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
        $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
        $g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
        $g.DrawImage($srcImg, 0, 0, $w, $h)
      } finally {
        $g.Dispose()
      }
      if ($ext -eq ".png") {
        $dest = Join-Path $runtimeDir "wallpaper.png"
        $bmp.Save($dest, [System.Drawing.Imaging.ImageFormat]::Png)
      } else {
        $dest = Join-Path $runtimeDir "wallpaper.jpg"
        $jpegCodec = [System.Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() | Where-Object { $_.MimeType -eq "image/jpeg" } | Select-Object -First 1
        $encParams = [System.Drawing.Imaging.EncoderParameters]::new(1)
        $encParams.Param[0] = [System.Drawing.Imaging.EncoderParameter]::new([System.Drawing.Imaging.Encoder]::Quality, [long]92)
        $bmp.Save($dest, $jpegCodec, $encParams)
      }
      return $dest
    } finally {
      $bmp.Dispose()
    }
  } finally {
    if ($srcImg) { try { $srcImg.Dispose() } catch {} }
  }
}

function Save-InstallManifest([string]$runtimeDir, [string[]]$runtimeFiles, [string[]]$shortcuts, [string]$Lang = "en") {
  $manifestPath = Join-Path $runtimeDir "install-manifest.json"
  $fileList = [System.Collections.Generic.List[string]]::new()
  foreach ($item in ($runtimeFiles + @($manifestPath))) {
    $s = [string]$item
    if (-not [string]::IsNullOrWhiteSpace($s) -and -not $fileList.Contains($s)) {
      $fileList.Add($s)
    }
  }
  $shortcutList = [System.Collections.Generic.List[string]]::new()
  foreach ($s in $shortcuts) {
    $str = [string]$s
    if (-not [string]::IsNullOrWhiteSpace($str) -and -not $shortcutList.Contains($str)) {
      $shortcutList.Add($str)
    }
  }
  $data = [ordered]@{
    schemaVersion = 1
    lang          = [string]$Lang
    runtimeDir    = [string]$runtimeDir
    files         = $fileList.ToArray()
    shortcuts     = $shortcutList.ToArray()
    installedAt   = (Get-Date -Format "o")
  }
  $json = $data | ConvertTo-Json -Depth 4
  [IO.File]::WriteAllText($manifestPath, $json, [System.Text.UTF8Encoding]::new($false))
}
