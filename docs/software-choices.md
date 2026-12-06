# 软件取舍

[返回 README](../README.md)

| 项目 | 取舍 |
| --- | --- |
| Hyperjump JSON Language Server | 当前锁定的 nixpkgs 暂无可用包，暂用 VS Code JSON Language Server |
| CleanSys | 当前锁定的 nixpkgs 尚未收录 CleanSys，暂用 nixpkgs 的 `mole-cleaner`（Mole） |
| Hickory DNS | 虽有包，但接入代理 TUN/DNS 需要额外适配；macOS 继续使用系统网络栈和现有代理工具 |
| Meta oomd / MetaOOM | Linux 服务，macOS 不适用；内存管理由 macOS 负责 |
| Cassotis、Rime 万象及独立语法模型 | 没有稳定的跨平台 Nix 来源；保留当前 Fcitx/Rime 仅在 NixOS 使用 |
| Spacedrive 2.x | 当前版本和索引兼容性不足；macOS 使用 Homebrew 文件管理器或 Finder |
| Ringboard | Wayland 剪贴板服务，macOS 不适用；系统剪贴板由 macOS 管理 |
| mimalloc、LLVM libc | 不做全局 libc 或分配器替换，避免破坏应用运行时 |
| mdevd、替换 journald、替换 systemd | macOS 不使用这些 Linux 系统服务；保留 Darwin 原生 launchd 和日志机制 |
| mvs | Multiverse 提交 `8ffc3e2` 在 Apple Silicon 上构建时缺少 SQLite 链接库（`ld: library not found for -lsqlite3`），暂固定到已验证可用的 `14c5f36`。[上游 issue #35](https://github.com/fzakaria/nixpkgs-multiverse/issues/35) |
| OpenGrep | 目前没有可用的 Darwin Nix 包，暂不安装 |
| lsr、nvtop、wl-clipboard-rs | 当前锁定的包面向 Linux 或 Wayland，Darwin 使用现有终端和系统工具 |
| Impression、Ventoy、Mission Center | 当前锁定的包支持 Linux，Darwin 使用系统磁盘工具和活动监视器 |
| ddcutil、Mesa/VA-API 工具、AMD/Intel/NVIDIA 工具 | 依赖 Linux 图形栈或硬件接口，Darwin 使用 macOS 原生显示和图形工具 |

mpv 的 `mpris` 仅用于 Linux。额外的片头识别、字幕转写、翻译、下载及其他扩展暂缓，界面和缩略图继续使用 `uosc` 和 `thumbfast`。
