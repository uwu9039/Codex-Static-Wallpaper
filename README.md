# Codex Static Wallpaper

[English](README.md) | [简体中文](README.zh-CN.md)

A **minimalist, lightweight, ultra-low-footprint** static custom wallpaper tool for the Windows Microsoft Store edition of **OpenAI Codex (`OpenAI.Codex`)**.

![Codex Static Wallpaper Preview](assets/preview.webp)

> **Sample Wallpaper Credit**: Original character design by **ZipZipPipe**.

## Core Highlights — Minimalist · Lightweight · Ultra-Low Footprint
- **Truly Minimalist (`~30 KB` of scripts, zero bundled runtimes)**: Built purely on built-in Windows components (PowerShell + `.NET` + VBS). No Electron wrapper, no Node.js runtime, no Python needed.
- **Ultra-Low Power & Resource Usage**: Injects a single pure CSS `<style>` rule once and exits immediately—**`0%` idle background CPU**, no polling daemon, no `setInterval` timers, no `MutationObserver` loops, and no GPU-draining real-time `backdrop-filter` blur shaders.
- **Non-invasive**: Never modifies or unpacks signed files inside `WindowsApps`. Microsoft Store auto-updates continue working cleanly.
- **Automatic Light / Dark Adaptation**: Automatically adjusts wallpaper opacity and translucent UI surfaces when you switch Light/Dark appearance inside Codex Settings.
- **Bilingual Localization (EN / 简体中文)**: Automatically matches your Windows language (`en` / `zh-CN`), or accepts `-Lang en` / `-Lang zh`.
- **Safe Manifest-Guarded Uninstall**: Runtime files stay isolated under `%LOCALAPPDATA%\CodexStaticWallpaper`. Even if extracted to a drive root (e.g. `D:\`), `Uninstall.bat` never performs blind recursive deletion—it removes only its own tracked files and shortcuts.

---

## Quick Start

### 1. Install
1. Make sure **OpenAI Codex** (Microsoft Store edition) is installed.
2. Double-click **`Install.bat`** (or drag & drop any `.png` / `.jpg` / `.webp` wallpaper directly onto `Install.bat`).
3. The installer extracts the high-resolution official Codex icon (`icon-chatgpt.ico`) and creates **`Codex (Wallpaper)`** shortcuts on your Desktop and Start Menu.

> **Tip**: Right-click **`Codex (Wallpaper)`** → **Pin to taskbar** for effortless daily launches.

### 2. Daily Usage & Process Behavior
- **Launch**: Click **`Codex (Wallpaper)`** on Desktop, Start Menu, or Taskbar.
- **Already running in standard mode?** Clicking **`Codex (Wallpaper)`** detects it and asks whether to restart in wallpaper mode.
- **Window closed (`×`) earlier?** On Windows, Codex hides its window in the background on `×` instead of exiting (check the hidden tray overflow `^`). Double-clicking **`Codex (Wallpaper)`** wakes the existing window right back up without restarting. To completely terminate all Codex processes, press **`Ctrl + Q`** inside the app (`File → Quit`).

### 3. Change Wallpaper
- Double-click **`Change-Wallpaper.bat`** to pick a file, or drag & drop any image onto `Change-Wallpaper.bat`.
- > **Personal Recommendation**: Because real-time GPU blur is intentionally disabled to stay **minimalist and ultra-low-power**, we **personally recommend using wallpapers with a frosted / soft-focus texture** (like soft mist, matte watercolor, or subtle frosted tones). You get effortless text legibility without any GPU shader overhead.
- Images larger than `1920px` are automatically downscaled cleanly with `.NET System.Drawing` to minimize VRAM usage. Running wallpaper-mode Codex windows update live immediately.

### 4. Safe Uninstall
- Double-click **`Uninstall.bat`** and confirm `Y`: removes only tracked files under `%LOCALAPPDATA%\CodexStaticWallpaper` and the created shortcuts. Your repo folder, personal images, and Codex data remain untouched.

---

## Project Layout
```text
Codex-Static-Wallpaper/
├── Install.bat           # One-click installer (supports image drag & drop)
├── Change-Wallpaper.bat  # Wallpaper switcher (supports drag & drop + live reload)
├── Uninstall.bat         # Safe manifest-based uninstaller
├── LICENSE
├── README.md
├── README.zh-CN.md
├── assets/
│   ├── preview.webp      # In-app UI preview screenshot
│   └── wallpaper.webp    # Default sample wallpaper (original character: ZipZipPipe)
└── src/
    ├── Install.ps1
    ├── Change-Wallpaper.ps1
    ├── Uninstall.ps1
    ├── WallpaperHelper.ps1
    ├── Launch-Codex.ps1
    ├── Launch-Codex.vbs
    └── wallpaper.css
```
