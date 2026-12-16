# Darwin 配置

面向 Apple Silicon 的 macOS 配置，使用 nix-darwin、Home Manager、Determinate Nix、nix-homebrew 和 Rift。

## 文档

| 文件 | 用途 |
| --- | --- |
| [维护](docs/maintenance.md) | [首次安装](docs/maintenance.md#安装)、[后续构建](docs/maintenance.md#后续构建)和[排查](docs/maintenance.md#排查) |
| [系统与网络](docs/system.md) | 系统、桌面、网络和软件来源 |
| [应用与工具](docs/apps.md) | 应用清单、配置与取舍 |
| [问题记录](docs/issues.md) | 已知问题、状态与待验证事项 |
| [Nix 配置规范](docs/nix-style.md) | 开发与维护规则 |

## 仓库结构

| 路径 | 用途 |
| --- | --- |
| [`flake.nix`](flake.nix) / [`flake.lock`](flake.lock) | `maxwells-macos` 系统输出、Rift 配置检查、`darwin-rebuild` 入口和输入锁定 |
| [`overlays.nix`](overlays.nix) | 软件包来源与打包配置 |
| [`darwin.nix`](darwin.nix) | 系统模块导入、Home Manager 选项与用户目录 |
| [`home.nix`](home.nix) | Home Manager 入口、兼容基线和基础 XDG 设置 |
| [`apps/zen.nix`](apps/zen.nix) / [`apps/mpv.nix`](apps/mpv.nix) / [`apps/tabularis.nix`](apps/tabularis.nix) | Zen 配置、媒体播放与 Tabularis 外观 |
| [`apps/autostart.nix`](apps/autostart.nix) | 登录项的 launchd 声明 |
| [`apps/terminal.nix`](apps/terminal.nix) | Ghostty、Shell、终端工具 |
| [`apps/development.nix`](apps/development.nix) / [`apps/git.nix`](apps/git.nix) | 开发工具、Git 和 GitHub CLI 凭据助手 |
| [`apps/pi.nix`](apps/pi.nix) / [`apps/agents.nix`](apps/agents.nix) | Pi、Codex、Claude Code、gptme、Gas City 和共享 MCP |
| [`apps/herdr.nix`](apps/herdr.nix) | Herdr 与 Codex 集成 |
| [`apps/rift.nix`](apps/rift.nix) | Rift TOML 配置与 launchd 常驻服务 |
| [`editor/fresh.nix`](editor/fresh.nix) / [`editor/zed.nix`](editor/zed.nix) | 编辑器、主题、语言工具 |
| [`system/nix.nix`](system/nix.nix) | Determinate Nix、GC、远程缓存与 nixpkgs 设置 |
| [`system/tribuchet.nix`](system/tribuchet.nix) | Tribuchet hub、worker 和 mTLS 接入 |
| [`system/defaults.nix`](system/defaults.nix) | `system.defaults` 与 `stateVersion` |
| [`system/network.nix`](system/network.nix) | 主机名称与 OpenSSH |
| [`system/zsh.nix`](system/zsh.nix) | 关闭 zsh 自带的补全初始化 |
| [`system/homebrew.nix`](system/homebrew.nix) | nix-homebrew、Brewfile、Homebrew PATH |
| [`system/fonts.nix`](system/fonts.nix) | 系统字体与自定义字体包 |
