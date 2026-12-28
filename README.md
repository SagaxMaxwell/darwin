# Darwin 配置

这套配置提供 `darwinConfigurations.maxwells-macos`（`aarch64-darwin`），使用
nix-darwin、Home Manager、Determinate Nix、brew-nix、nix-homebrew 和 Rift。

## 文档

  | 文件                              | 用途                                                                                                             |
  | ---                               | ---                                                                                                              |
  | [维护](docs/maintenance.md)       | [首次安装](docs/maintenance.md#安装)、[后续构建](docs/maintenance.md#后续构建)和[排查](docs/maintenance.md#排查) |
  | [系统与网络](docs/system.md)      | 系统、桌面、网络和软件来源                                                                                       |
  | [应用与工具](docs/apps.md)        | 应用清单、配置与取舍                                                                                             |
  | [问题记录](docs/issues.md)        | 已知问题、状态与待验证事项                                                                                       |
  | [Nix 配置规范](docs/nix-style.md) | 开发与维护规则                                                                                                   |

## 仓库结构

  | 路径                                                 | 用途                                           |
  | ---                                                  | ---                                            |
  | [`flake.nix`](flake.nix)、[`flake.lock`](flake.lock) | 主机入口、软件来源、输入锁定、格式化与配置检查 |
  | [`darwin.nix`](darwin.nix)、[`home.nix`](home.nix)   | 系统和 Home Manager 模块的入口                 |
  | [`system/`](system/)                                 | 系统偏好、字体、网络、Homebrew 与 Nix daemon   |
  | [`apps/`](apps/)、[`editor/`](editor/)               | 应用、Agent、编辑器和登录会话                  |
  | [`overlays.nix`](overlays.nix)                       | 接入上游软件包                                 |

自动化修改入口见 [AGENTS.md](AGENTS.md)。
