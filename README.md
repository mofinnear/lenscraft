# LensCraft

[![macOS 13+ Universal](https://img.shields.io/badge/macOS-13.0%2B%20Universal-0EA5E9?logo=apple)](https://github.com/mofinnear/lenscraft/releases)
[![License: AEL-1.0](https://img.shields.io/badge/License-AEL--1.0-2ea44f)](LICENSE)

**Lightweight native macOS image, Camera RAW & PDF viewer** built with SwiftUI, AppKit, ImageIO, and PDFKit.

轻量级原生 macOS 看图与 PDF 浏览器——丝滑光标锚定缩放、可定制鼠标滚轮规则、全格式支持，专为追求效率的桌面看图体验而打造。

---

## Features / 核心特性

- **Cursor-Anchored Smooth Zoom（光标锚定丝滑缩放）**：以鼠标指针为中心无级缩放，放缩画面不漂移，支持触控板双指捏合与拖拽平移。
- **Customizable Mouse Wheel Rules（可自定义滚轮规则，`⌘,`）**：
  - 滚轮直接缩放（默认，轻柔步长）
  - 按住 `Control` + 滚轮缩放，普通滚轮上下平移 / PDF 滚页
  - 按住 `Command` + 滚轮缩放
  - 滚轮直接切换上/下一张，按住 `Control`/`Command` + 滚轮缩放
  - 支持缩放速度滑块（20%–200%）、反转滚轮方向、双击切换「适应窗口 / 1:1」或全屏。
- **42+ Native Formats（覆盖 42+ 种常见与专业格式）**：
  - **Images**: `PNG`, `JPG/JPEG/JPE`, `WebP`, `GIF`, `HEIC/HEIF/HEICS`, `AVIF`, `JXL`, `JP2/J2K`, `TIFF/TIF`, `BMP`, `ICO`, `ICNS`, `SVG`, `TGA`, `PBM/PGM/PPM/PNM`, `PICT`, `SGI`
  - **Design & HDR**: `PSD`, `EXR`, `HDR`
  - **Camera RAW**: `DNG`, `CR2`, `CR3`, `NEF`, `ARW`, `ORF`, `RW2`, `RAF`, `PEF`, `SRW`, `RAW`（完整保留 EXIF 方向）
  - **PDF**: `PDF`（原生 `PDFKit` 连续滚页、页数 HUD、单页旋转与剪贴板复制）
- **Darkroom UI & Fast Folder Filmstrip（暗房界面与底部胶片条）**：自动扫描同目录文件、异步预加载缩略图（内置内存上限淘汰）、支持透明棋盘格、旋转、镜像、复制、废纸篓与 5 国语言（自动跟随系统：English / 简体中文 / 繁體中文 / 日本語 / 한국어）。

---

## Keyboard Shortcuts / 快捷键

| Shortcut | Action |
| :--- | :--- |
| `←` / `→` / `A` / `D` / `Space` | Previous / Next file in folder |
| `0` / `⌘0` | Fit to Window |
| `1` / `⌘1` | Actual Size (1:1) |
| `+` / `=` / `-` | Zoom In / Zoom Out |
| `L` / `R` | Rotate Left / Right |
| `H` | Flip Horizontally |
| `T` | Toggle Transparency Checkerboard |
| `B` | Toggle Bottom Filmstrip |
| `F` | Toggle Fullscreen |
| `⌘,` | Preferences (Wheel & Zoom Rules) |
| `⌘C` | Copy Image / Selected PDF Text |
| `⌘⌫` | Move File to Trash |

---

## Installation / 安装方式

### Download Release DMG
1. Download `lenscraft-<version>-macos-universal.dmg` from [GitHub Releases](https://github.com/mofinnear/lenscraft/releases).
2. Open the DMG and drag **LensCraft.app** into `/Applications`.
3. Because LensCraft is currently community ad-hoc signed (not notarized with a paid Apple Developer ID), right-click **LensCraft.app → Open** on first launch, or run:
   ```bash
   xattr -dr com.apple.quarantine /Applications/LensCraft.app
   ```

### Build from Source / 从源码编译
Requires macOS 13.0+ with Xcode Command Line Tools (`swiftc`, `lipo`, `sips`, `iconutil`):
```bash
./build_lenscraft.sh               # Build & install to /Applications/LensCraft.app
./build_lenscraft.sh --release     # Package dist/lenscraft-<ver>-macos-universal.dmg + SHA256SUMS.txt
```

---

## ArtCraft Launcher Community Metadata

- **Version**: 1.3.1
- **Bundle ID**: `io.github.mofinnear.lenscraft`
- **Architecture**: Universal (`arm64` + `x86_64`), `LSMinimumSystemVersion = 13.0`
- **Release Assets**: `lenscraft-<version>-macos-universal.dmg`, `SHA256SUMS.txt`
- **License**: [AEL-1.0](https://github.com/mofinnear/ai-equilibrium-license) (see [LICENSE](LICENSE))
