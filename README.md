# OpenList 影视重命名

连接 OpenList 服务器，按 TMDB 标准批量重命名影视文件（剧集 `剧名.S01E01.集名` / 电影 `片名 (年份)`），
支持字幕同名文件同步改名，生成的库可直接被 Infuse / VidHub / Emby 海报墙识别。

平台分工：

- **Android / iOS / Windows / Linux** — Flutter 版（`flutter/`），一套代码四端
- **macOS** — SwiftUI 版（`ios/`，与 iPad 版同一个多平台 target，macOS 14+）
- `android/` — 旧原生 Android 版（Kotlin + Jetpack Compose + Material 3），已冻结在 v3.4

## 发布（Release 草稿）

每次推送到 `main`，GitHub Actions 会自动编译各平台，并更新同一份 **Release 草稿**
（在仓库 Release 页面里找 Draft）：

- `Build Flutter APK`（ubuntu）：release 包，按架构分包（arm64-v8a / armeabi-v7a / x86_64），用仓库里的 debug keystore 签名，可直接覆盖安装
- `Build Flutter IPA`（macOS）：未签名 IPA，用 SideStore / AltStore 安装
- `Build Flutter Desktop`（Windows / ubuntu）：`OpenListRenamer-windows-x64.zip`（解压运行，未签名首次有 SmartScreen 提示）、`OpenListRenamer-linux-amd64.deb`（Ubuntu/Debian 安装包）、`OpenListRenamer-x86_64.AppImage`（免安装，chmod +x 后运行）、`OpenListRenamer-linux-x64.tar.gz`（解压运行）
- `Build macOS (SwiftUI)`（macOS）：`OpenListRenamer-macos.zip`，未签名，首次打开右键 → 打开

想手动触发一次，在 Actions 页面点 **Run workflow**。

## 作者

KoBariDev — [GitHub](https://github.com/KoBariDev) · [博客](https://hub.131714.xyz) ·
[项目仓库 openlist-episode-renamer-mobile](https://github.com/kobaridev/openlist-episode-renamer-mobile)
