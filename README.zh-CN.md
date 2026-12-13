# Codex 静态壁纸 (Codex Static Wallpaper)

[English](README.md) | [简体中文](README.zh-CN.md)

面向 Windows 微软商店版 **OpenAI Codex (`OpenAI.Codex`)** 的**极简、低占用、轻量化**静态自定义壁纸工具。

![Codex 静态壁纸实机效果](assets/preview.webp)

> **示例图片声明**：示例图片原人物设计：**ZipZipPipe**。

## 核心卖点：极简 · 低占用 · 轻量化
- **极致轻量极简（脚本仅几十 KB，零运行时打包）**：完全基于 Windows 系统原生组件（PowerShell + `.NET` + VBS），不夹带 Node.js、Python 或额外守护程序。
- **真正低占用低耗电**：仅在启动时向主窗口注入一段纯 CSS 静态样式后立即退出——**后台 `0` 进程、`0%` 空闲 CPU 占用**，不跑 DOM 定时轮询，也不启用吃 GPU 续航的 `backdrop-filter` 实时毛玻璃模糊。
- **零侵入官方程序**：不解包、不改动 `WindowsApps` 签名目录，不影响微软商店自动更新。
- **浅色 / 深色自动适配**：在 Codex 设置中切换浅色或深色外观时，壁纸透明度与局部半透明底色纯 CSS 自动响应，无需重启。
- **中英文双语自适应**：自动识别系统语言与区域设置显示简体中文或英文界面（也支持 `-Lang zh` / `-Lang en` 手动指定）。
- **防误删安全卸载**：运行时文件全部隔离写入 `%LOCALAPPDATA%\CodexStaticWallpaper`。即便解压在 `D:\` 根目录运行，卸载也绝不使用递归删目录，严格按安装清单定点清理。

---

## 快速使用

### 1. 安装
1. 确认已从 Microsoft Store 安装官方 Codex 客户端。
2. 前往 [Releases 页面](https://github.com/uwu9039/Codex-Static-Wallpaper/releases) 下载最新 `.zip` 压缩包并解压（或直接克隆本仓库）。
3. 双击 **`Install.bat`**（也可直接把 `.png` / `.jpg` / `.webp` 壁纸图拖到 `Install.bat` 上安装）。
4. 脚本会自动提取高清官方图标（`icon-chatgpt.ico`），并在**桌面**和**开始菜单**创建 **`Codex (静态壁纸)`** 快捷方式。

> 建议：右键桌面的 **`Codex (静态壁纸)`** → **固定到任务栏**，日常一点即开。

### 2. 日常打开与进程说明
- **打开**：点击桌面 / 开始菜单 / 任务栏中的 **`Codex (静态壁纸)`**。
- **若不小心先打开了原版入口**：再次双击 **`Codex (静态壁纸)`**，弹窗会询问是否重启并加载壁纸。
- **点了右上角 `×` 之后**：Windows 版 Codex 点 `×` 会默认隐藏到后台（在右下角 `^` 溢出托盘里）而非退出；再双击 **`Codex (静态壁纸)`** 可直接把隐藏中的原窗口唤回前台。如需彻底关闭全部 Codex 进程，请在窗口内按 **`Ctrl + Q`**（`文件 → 退出`）。

### 3. 更换壁纸
- 双击 **`Change-Wallpaper.bat`** 弹窗选择图片，或直接把图片拖到 `Change-Wallpaper.bat` 上。
- > **个人推荐**：由于本工具主打极简轻量化、故意关闭了消耗 GPU 的实时毛玻璃模糊，**个人推荐更换带有磨砂质感 / 柔焦低对比留白的壁纸图片**——既不和对话文字抢视觉，也不用花任何额外显卡与电池功耗。
- 超过 `1920px` 的大图会自动用内置 `.NET System.Drawing` 等比压缩以节省显存；如果 Codex 正在壁纸模式下运行，新壁纸会即时生效。

### 4. 安全卸载
- 双击 **`Uninstall.bat`** 并确认 `Y`：仅删除 `%LOCALAPPDATA%\CodexStaticWallpaper` 内本工具创建的运行文件及桌面/开始菜单快捷方式，绝不影响你的项目代码、原图与 Codex 对话数据。

---

## 与重型主题工具的取舍对比（适用场景）

| 对比维度 | **Codex Static Wallpaper（本项目）** | 常见功能型主题 / 皮肤套件 |
| --- | --- | --- |
| **后台守护进程（持久化 Agent）** | **无（启动注入完即退出，`0` 驻留）** | 通常需常驻后台轮询守护、强杀重开 |
| **实时 GPU 毛玻璃模糊（`backdrop-filter`）** | **关闭（`0` 额外 GPU 开销）**，适合笔记本省电 | 通常默认开启大半径实时模糊着色 |
| **页面内 JS 定时器与 DOM 监听** | **无（纯静态 CSS 规则）** | 常见 `MutationObserver` 与 `setInterval` 轮询 |
| **是否修改 `WindowsApps` / 核心包** | **不修改**（无侵入，商店更新不失效） | 部分工具需要拆包修改官方文件或签名 |
| **新版白色遮罩兼容** | **原生已处理**（清理 `[data-app-shell-frame]` 与 `[data-app-shell-surface-backing]`） | 依赖版本适配更新 |
| **启动方式** | 通过生成的快捷方式启动（推荐**固定到任务栏**） | 部分依赖守护进程拦截原版启动并二次重启 |

**什么时候最适合用本项目？** 如果你只想要**一张纯静态自定义壁纸**，同时非常在意**极简、零后台驻留、不折腾官方安装目录、笔记本低占用低耗电**，这套脚本最对症；如果你明确需要动态视频壁纸、实时毛玻璃特效或在线主题市场，可以选择功能更重型的主题管理套件。

---

## 目录说明
```text
Codex-Static-Wallpaper/
├── Install.bat           # 一键安装（支持拖拽图片）
├── Change-Wallpaper.bat  # 一键换壁纸（支持拖拽图片与热更新）
├── Uninstall.bat         # 安全定点卸载
├── LICENSE
├── README.md
├── README.zh-CN.md
├── assets/
│   ├── preview.webp      # 客户端实机效果预览图
│   └── wallpaper.webp    # 默认示例壁纸（原人物设计：ZipZipPipe）
└── src/
    ├── Install.ps1
    ├── Change-Wallpaper.ps1
    ├── Uninstall.ps1
    ├── WallpaperHelper.ps1
    ├── Launch-Codex.ps1
    ├── Launch-Codex.vbs
    └── wallpaper.css
```
