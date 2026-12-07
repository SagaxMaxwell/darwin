# Darwin 配置

面向 Apple Silicon 的 macOS 配置，使用 nix-darwin、Home Manager、Lix、nix-homebrew 和 Rift。系统配置、用户配置、应用来源和服务均由 Flake 声明，`flake.lock` 固定 Nix 输入，Homebrew 应用按 Brewfile 管理。

## 结构

| 路径 | 用途 |
| --- | --- |
| [`flake.nix`](flake.nix) / [`flake.lock`](flake.lock) | `MacBook` 入口、社区软件包 overlays、外部模块和输入锁定 |
| [`darwin.nix`](darwin.nix) | 系统服务、macOS 默认项、Home Manager 接入 |
| [`home.nix`](home.nix) | Home Manager 入口、兼容基线和基础 XDG 设置 |
| [`apps/desktop.nix`](apps/desktop.nix) | 浏览器、mpv、同步观影、Anime4K、Tabularis 外观、登录项、Rift 接入 |
| [`apps/terminal.nix`](apps/terminal.nix) | Ghostty、Shell、终端工具 |
| [`apps/development.nix`](apps/development.nix) | Git、开发工具、AI 工具、Herdr/Gas City 接入 |
| [`apps/herdr.nix`](apps/herdr.nix) | Herdr 与 Codex、Pi 集成 |
| [`apps/rift.nix`](apps/rift.nix) | Rift TOML 配置与 launchd 常驻服务 |
| [`editor/fresh.nix`](editor/fresh.nix) / [`editor/zed.nix`](editor/zed.nix) | 编辑器、主题、语言工具 |
| [`system/homebrew.nix`](system/homebrew.nix) | nix-homebrew、Brewfile、Homebrew PATH |
| [`system/fonts.nix`](system/fonts.nix) | 系统字体与自定义字体包 |

nix-darwin 管理 macOS 系统设置，Home Manager 管理用户环境。系统的 `stateVersion` 为 `7`，Home Manager 的 `home.stateVersion` 为 `26.11`，用于确定数据兼容行为。

Fresh、Zed、Herdr、Codex、Pi 和 Tabularis 的设置文件由 Nix 生成，并以只读文件链接到 Nix store。持久修改写回对应模块。

首次切换时，Home Manager 把冲突的本地文件备份为 `*.hm-backup`。仅存在于备份里的设置需要按需补入 Nix。

## 文档

修复问题后，检查仓库中同类配置及对应的平台配置是否存在相同问题。发现后同步修复，并验证各处受影响的功能。

| 文件 | 用途 |
| --- | --- |
| [`docs/system.md`](docs/system.md) | 软件来源、系统与桌面、网络与端口 |
| [`docs/applications.md`](docs/applications.md) | 桌面应用、Shell、终端、编辑器及语言工具 |
| [`docs/ai-tools.md`](docs/ai-tools.md) | Agent、会话管理和工具集成 |
| [`docs/software-choices.md`](docs/software-choices.md) | 暂缓采用的软件及当前选项 |
| [`docs/maintenance.md`](docs/maintenance.md) | 打包兼容、故障排查、构建及部署 |
| [`docs/issues.md`](docs/issues.md) | 问题记录模板与示例 |
| [`docs/nix-style.md`](docs/nix-style.md) | 维护者和 AI 共用的 Nix 配置规范 |
