# 系统与网络

[返回 README](../README.md)

## 软件来源

Nix 使用 `nixpkgs-unstable`。社区 Flake 在 [`flake.nix`](../flake.nix) 接入并由 [`flake.lock`](../flake.lock) 锁定，通过 overlays 向 nix-darwin 和 Home Manager 提供软件包。Homebrew 清单位于 [`system/homebrew.nix`](../system/homebrew.nix)。

| 来源 | 主要组件 |
| --- | --- |
| nixpkgs | Lix、Fresh、Tix、Herdr、Codex、Pi、Mole、mpv、Syncplay、Anime4K 及终端和开发工具 |
| 社区 Flake | OmniDiff、mvs、Gas City、Kitesurf 和 Chrome DevTools MCP，Zen Beta 使用上游 Home Manager 模块 |
| Homebrew cask | Anytype、Blender、Ghostty、iloader、NetBird、SFM、Shottr、Steam、Tabularis、Zed、Delta |
| Homebrew formula | Rift（`acsandmann/tap/rift`）、`mas` |
| Mac App Store | AdGuard Mini、Developer、GarageBand、iMovie、Keynote、Numbers、Pages、Quantumult X、Xcode |

nix-homebrew 固定 Homebrew 本体并管理 Apple Silicon 前缀 `/opt/homebrew`。Homebrew 使用默认 API，第三方 tap 由 Brewfile 管理，`brew bundle` 共用声明清单。系统 PATH 包含 Homebrew，analytics 关闭。系统激活沿用 Homebrew 模块的默认更新策略并设置 `cleanup = "none"`。

## 系统与桌面

| 范围 | 当前配置 |
| --- | --- |
| Nix | Lix，启用 `nix-command`、`flakes`、`pipe-operator`、`auto-allocate-uids` 和 `daemon-trust-override`。默认拒绝裸 URL，启用 XDG 基础目录、HTTP/2 和 HTTP/3 |
| Store 与缓存 | 每周日 01:15 清理超过 30 天的旧内容并优化 store。Flake 与 daemon 配置追加 `nix-community.cachix.org` |
| macOS 桌面 | 普通桌面显示菜单栏，系统外观自动切换，关闭减少透明度。Dock 位于右侧，图标 48 px，自动隐藏延迟 0.5 秒，关闭最近空间重排和最近应用显示，保留 Mission Control 和 App Exposé 手势 |
| 登录启动 | Home Manager 启动 AdGuard Mini、Ghostty、SFM、Shottr 和 Zen，其中 AdGuard Mini 和 Shottr 后台打开 |
| 字体 | [`system/fonts.nix`](../system/fonts.nix) 声明 Amstelvar、Roboto、Google Sans Flex、Inter、Monaspace、Recursive、Maple Mono、昭源、思源、Noto Color Emoji、OpenMoji 等字体 |

Dock、菜单栏等偏好通过 nix-darwin 的 `system.defaults` 声明。激活时由模块写入 macOS 偏好数据库，这些值在系统里仍可修改。

### Rift

Rift 从 Homebrew 安装，由 Home Manager 在图形登录时通过 launchd 启动。配置写在 [`apps/rift.nix`](../apps/rift.nix)，生成 `~/.config/rift/config.toml`，由 launchd 通过 `--config` 载入。服务在异常退出、崩溃或配置变更时重新启动。

| 项目 | 设置 |
| --- | --- |
| 布局 | `scrolling`，新空间默认启用，开启动画 |
| 列宽与间距 | 默认 70%，预设 50% / 70% / 90%，最大 90%，水平和垂直间距均为 8 px |
| 快捷键 | `⌥ Enter` 新开 Ghostty 窗口，`⌥ 0`–`⌥ 3` 切换工作区，`⌥ ⇧ 0`–`⌥ ⇧ 3` 移动窗口 |
| 切换当前列宽 | `rift-cli execute layout switch-preset-column-width` |
| 设置和状态 | `rift-cli settings`、`rift-cli query workspace-layout` |

首次启动需授予辅助功能权限，并在「桌面与程序坞 → 调度中心」开启「显示器具有单独的空间」。列宽预设目前通过 CLI 循环切换。

## 网络与端口

SFM 由 Homebrew 安装，通过 Home Manager 随图形会话启动。隧道是否自动连接由 SFM 的配置决定。

nix-darwin 启用 OpenSSH，默认使用 `22/tcp`。NetBird 使用官方 `netbirdio/tap/netbird-ui` cask，由 cask 安装 CLI 依赖并设置后台服务。登录时启动、DNS、路由、按需连接和内置 SSH 由 NetBird 客户端管理。
