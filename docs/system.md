# 系统与网络

[返回 README](../README.md)

## 系统与桌面

nix-darwin 管理 macOS 系统设置，Home Manager 管理用户环境。系统的 `stateVersion`
为 `7`，Home Manager 的 `home.stateVersion` 为 `26.11`，用于确定数据兼容行为。

Mitos、Fresh、Zed、Herdr 和 Pi 的声明式设置由 Nix 生成。Tabularis
的主题偏好合并到应用的可写配置。Codex 使用 Home Manager
的可变设置，可在应用内保存默认模型。

Antigravity CLI 通过 Home Manager 将 Mitos 和共享 MCP 设置合并到可写配置。
模型、工作区和账号偏好由应用保存。[Agent 模块](../apps/agents.nix)

  | 范围         | 当前配置                                                                                                                                                                      |
  | ---          | ---                                                                                                                                                                           |
  | 主机名称     | 显示名称为 `Maxwell's macOS`，网络主机名为 `maxwells-macos`，局域网名称为 `maxwells-macos.local`                                                                              |
  | Nix          | Determinate 安装器管理 CLI 与 daemon，nix-darwin 模块声明管道运算符、XDG 基础目录、HTTP/2 和 HTTP/3。连接、并发与签名设置见 [Nix 模块](../system/nix.nix)                     |
  | Store 与缓存 | 周三 01:15 回收垃圾，周日 01:15 优化 store，回收时清理超过 30 天的旧代际。`system/nix.nix` 为 Nix daemon 声明 `nix-community.cachix.org` 及其签名公钥                                                  |
  | macOS 桌面   | 普通桌面显示菜单栏，系统外观自动切换，关闭减少透明度。Dock 位于右侧，图标 48 px，自动隐藏延迟 0.5 秒，关闭最近空间重排和最近应用显示，保留 Mission Control 和 App Exposé 手势 |
  | 登录启动     | Home Manager 通过 Aqua 会话的 `launchd.agents` 启动 AdGuard Mini、Ghostty、SFM、Shottr 和 Zen，其中 AdGuard Mini 和 Shottr 后台打开                                           |
  | 字体         | [`system/fonts.nix`](../system/fonts.nix) 声明字体。Google Sans Flex 来自 nixpkgs 的 `google-fonts`，额外字体按文件或发行归档取源并校验哈希                                     |

Dock、菜单栏等偏好通过 nix-darwin 的 `system.defaults` 声明，写在
[`system/defaults.nix`](../system/defaults.nix)。激活时由模块写入 macOS
偏好数据库，这些值在系统里仍可修改。

### 登录启动

图形登录项由 Home Manager 的 `launchd.agents` 管理，入口为
[登录项模块](../apps/autostart.nix)。单独需要常驻、重启策略或退出处理的
应用在自己的模块声明用户 agent，例如 Rift。系统后台任务由系统服务或系统级
launchd daemon 管理。检查登录项用 `launchctl print gui/$(id -u)`。

### Rift

Rift 从 Homebrew 安装，由 Home Manager 在图形登录时通过 launchd 启动。配置写在
[`apps/rift.nix`](../apps/rift.nix)，生成 `~/.config/rift/config.toml`，由
launchd 通过 `--config` 载入。服务在异常退出、崩溃或配置变更时重新启动。

  | 项目         | 设置                                                                          |
  | ---          | ---                                                                           |
  | 布局         | `scrolling`，新空间默认启用，开启动画                                         |
  | 列宽与间距   | 默认 70%，预设 50% / 70% / 90%，最大 90%，水平和垂直间距均为 8 px             |
  | 快捷键       | `⌥ Enter` 新开 Ghostty 窗口，`⌥ 0`–`⌥ 3` 切换工作区，`⌥ ⇧ 0`–`⌥ ⇧ 3` 移动窗口 |
  | 切换当前列宽 | `rift-cli execute layout switch-preset-column-width`                          |
  | 设置和状态   | `rift-cli settings`、`rift-cli query workspace-layout`                        |

首次启动需授予辅助功能权限，并在「桌面与程序坞 →
调度中心」开启「显示器具有单独的空间」。列宽预设目前通过 CLI 循环切换。

## 网络与端口

SFM 由 Homebrew 安装，通过 Home Manager 随图形会话启动。隧道是否自动连接由 SFM
的配置决定。局域网代理与 API 的本机访问见 [SFM
问题记录](issues.md#sfm-回环访问)。

nix-darwin 关闭系统的「远程登录」，由 launchd 管理 `oxsshd`，监听
`22/tcp`（SSHv2）和 `22/udp`（QUIC）。保留原有 Ed25519 主机密钥，
见[切换检查](maintenance.md#oxssh-远程登录)。

NetBird 的界面和 CLI 均来自官方
Homebrew tap，后台服务由 cask 设置。登录时启动、DNS、路由、按需连接和内置 SSH 由
NetBird 客户端管理。

InfluxDB 2 手动启动时绑定 `127.0.0.1:8086`。Chrony 提供命令行工具，系统继续由
macOS 自带服务校时。见 [容器与 InfluxDB](maintenance.md#容器与-influxdb)。

### 远程桌面

OxSSH 提供命令行远程登录。要控制已登录的 macOS 桌面，使用系统的「屏幕共享」，
在「系统设置 → 通用 → 共享」启用并选「仅这些用户」，再用获准的账户连接。Apple 的
Remote Login 没有为已登录的桌面提供 SSH 解锁命令。
[开启屏幕共享](https://support.apple.com/guide/mac-help/turn-screen-sharing-on-or-off-mh11848/mac)
· [连接另一台
Mac](https://support.apple.com/guide/mac-help/share-the-screen-of-another-mac-mh14066/mac)

## 软件来源

Nix 使用 `nixpkgs-unstable`。社区 Flake 在 [`flake.nix`](../flake.nix) 接入并由
[`flake.lock`](../flake.lock) 锁定，通过 overlays 向 nix-darwin 和 Home Manager
提供软件包。主 Nixpkgs 的构建回归及临时包来源见[兼容输入](issues.md#darwin-兼容输入)。
Homebrew 清单位于 [`system/homebrew.nix`](../system/homebrew.nix)。

  | 来源                 | 主要组件                                                                                                                              |
  | ---                  | ---                                                                                                                                   |
  | nixpkgs              | Ghostty、Shottr、Fresh、Tix、GitHub CLI、Codex、mpv、Syncplay 及终端和开发工具 |
  | `nixpkgs-darwin-compat` | Herdr、Herdr Core、Herdr Desktop、Podman、devenv 和 MCP-NixOS |
  | 官方 Flake           | CleanSys、Material OSC、Mitos、Tribuchet、OxSSH、DNSGlobe、Shuck、Vykar                                                                             |
  | Flake 锁定的上游源码 | JumpSkip 和 ArtCNN                                                                                                                    |
  | 社区 Flake           | rust-overlay、Pi、agent-browser、OmniDiff、mvs、Gas City、Kitesurf 和 Chrome DevTools MCP，Zen Beta 使用上游 Home Manager 模块                      |
  | brew-nix             | Anytype、Blender、Flectar Mail、FluxDown、iloader、Tabularis、Zed、Delta |
  | Homebrew cask        | Epic Games Launcher、HyperColor、Kitab Reader、NetBird、SFM、Steam |
  | Homebrew formula     | Rift（`acsandmann/tap/rift`）、NetBird CLI（`netbirdio/tap/netbird`）、lsr                                                                 |

brew-nix 的应用由 Home Manager 安装，Cask 元数据单独锁定。更新方式见
[维护手册](maintenance.md#更新-brew-nix-应用)。

Mac App Store 应用不在清单内，需在 App Store 手动安装和更新。Homebrew
的清理不会移除这些应用。

nix-homebrew 固定 Homebrew 并管理 `/opt/homebrew`。Brewfile 声明 tap
和软件，系统 PATH 包含 Homebrew。使用默认 API，关闭 analytics。激活时更新
Homebrew 软件源并升级 Brewfile 中的软件。清理策略为 `uninstall`，移除清单外的旧安装。
Home Manager 将签名桌面应用复制到 `~/Applications/Home Manager Apps`。Ghostty 和
Shottr 的登录项及 Rift 的 Ghostty 快捷键使用该目录。

激活以主用户身份运行 `brew bundle`。`onActivation.extraEnv` 读取 Home Manager 的
`xdg.configHome`，让激活与交互终端共用 Homebrew 的第三方 tap 信任记录。
