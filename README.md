# Codex Static Wallpaper

[English](README.md) | [简体中文](README.zh-CN.md)

A lightweight, **zero-daemon, zero-blur** static custom wallpaper solution for the Windows Microsoft Store edition of **OpenAI Codex (`OpenAI.Codex`)**.

![Default Original Sample Wallpaper](assets/wallpaper.webp)

## Features
- **Non-invasive**: Never modifies or unpacks signed files inside `WindowsApps`. Official Microsoft Store updates continue working cleanly.
- **Ultra-low power & resource usage**: The launcher exits immediately once CSS is injected—no background polling agents, no `setInterval` timers, no `MutationObserver` loops, and no GPU-heavy `backdrop-filter` blur passes.
- **Automatic Light / Dark adaptation**: Switching between Light and Dark appearance in Codex Settings updates the wallpaper opacity and surface colors automatically via pure CSS.
- **Manifest-guarded safe uninstall**: Runtime files live exclusively inside `%LOCALAPPDATA%\CodexStaticWallpaper`. Even if you extract this repo to a drive root (e.g. `D:\`), `Uninstall.bat` never uses blind recursive deletion—it removes only its own tracked files and shortcuts.
- **Bilingual UI (EN / 简体中文)**: Automatically follows your Windows display language (or accepts `-Lang en` / `-Lang zh`).

---

## Quick Start

### 1. Install
1. Make sure **OpenAI Codex** (Microsoft Store edition) is installed.
2. Double-click **`Install.bat`** (or drag & drop any `.png` / `.jpg` / `.webp` wallpaper directly onto `Install.bat`).
3. The installer extracts the high-resolution official Codex icon (`icon-chatgpt.ico`) and creates **`Codex (Wallpaper)`** shortcuts on your Desktop and Start Menu.

> **Tip**: Right-click the Desktop shortcut **`Codex (Wallpaper)`** → **Pin to taskbar** for one-click daily access.

### 2. Daily Usage & Process Behavior
- **Launch**: Click **`Codex (Wallpaper)`** on your Desktop, Start Menu, or Taskbar.
- **Already running in normal mode?** Clicking **`Codex (Wallpaper)`** detects it and asks if you want to restart with static wallpaper loaded.
- **Already hidden in background?** On Windows, Codex hides its window instead of quitting when you click the `×` close button (leaving processes alive under the hidden tray overflow). Double-clicking **`Codex (Wallpaper)`** wakes the existing window right back up without restarting. To completely quit all Codex processes, press **`Ctrl + Q`** inside the app (`File → Quit`).

### 3. Change Wallpaper
- Double-click **`Change-Wallpaper.bat`** to pick an image, or drag & drop an image onto `Change-Wallpaper.bat`.
- Images larger than `1920px` are automatically downscaled smoothly using built-in `.NET System.Drawing` to keep GPU texture memory low. If Codex is currently running in wallpaper mode, the new wallpaper applies immediately.

### 4. Safe Uninstall
- Double-click **`Uninstall.bat`** and confirm `Y`: removes only `%LOCALAPPDATA%\CodexStaticWallpaper` tracked files and the created shortcuts. Your repo folder, source images, and Codex data are untouched.

---

## Project Layout
```text
Codex-Static-Wallpaper/
├── Install.bat           # One-click installer (supports image drag & drop)
├── Change-Wallpaper.bat  # Wallpaper switcher (supports drag & drop + live reload)
├── Uninstall.bat         # Safe manifest-based uninstaller
├── README.md
├── README.zh-CN.md
├── assets/
│   └── wallpaper.webp    # Default original sample wallpaper
└── src/
    ├── Install.ps1
    ├── Change-Wallpaper.ps1
    ├── Uninstall.ps1
    ├── WallpaperHelper.ps1
    ├── Launch-Codex.ps1
    ├── Launch-Codex.vbs
    └── wallpaper.css
```
