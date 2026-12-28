# Darwin 仓库工作指南

本仓库管理 Apple Silicon 主机 `maxwells-macos`。nix-darwin 管理系统，Home
Manager 管理用户环境，Homebrew 管理声明的 tap、formula 与 cask。

## 仓库入口

  | 路径                                          | 用途                                                         |
  | --------------------------------------------- | ------------------------------------------------------------ |
  | `flake.nix`、`darwin.nix`、`home.nix`         | 主机、系统和用户模块入口                                     |
  | `system/`、`system/homebrew.nix`              | 系统设置、daemon 与 Homebrew 清单                            |
  | `apps/`、`editor/`                            | 用户应用、Agent、编辑器与会话设置                            |
  | `apps/agent-mcp.nix`、`apps/agent-skills.nix` | [Home Manager 管理的 MCP 与 skills](docs/apps.md#agent-工具) |
  | `apps/autostart.nix`、`apps/rift.nix`         | [登录启动](docs/system.md#登录启动)和 Rift                   |

## 工作流程

1. 从仓库根目录检查 `git status --short` 和已有
   diff。根据仓库入口表定位配置，涉及运行行为时先读对应的系统或维护文档。
2. 按 [Nix 配置规范](docs/nix-style.md) 修改。选项、包和上游模块以 `flake.lock`
   的版本为准。需要查选项时可用 MCP-NixOS，需要核对上游迁移说明时可用
   Parallel。用本地锁定源码确认最终写法。
3. 公共规范或模块改动后，按[维护手册](docs/maintenance.md#检查公共配置)对照另一套系统仓库。平台专有配置按各自仓库维护。
4. 修改应用前按本仓库规范的包来源顺序选型，并用主机配置核对[应用清单](docs/apps.md)。缺少适用包或无法正常编译、安装的工具，
   按规范停用并在[软件取舍](docs/apps.md#软件取舍)记录具体原因。交付前检查配置入口、源文件和文档链接。文档变更用
   `update-docs` 核对。不要把凭据、完整私有配置或未脱敏的日志发给外部工具。

## 验证与交付

从仓库根目录执行适用的检查。对新增的 Nix 文件额外运行 `nixfmt --check <文件>`。
Git flake 的文件选择和检查方式见[维护手册](docs/maintenance.md#后续构建)。

```sh
git diff --check
git ls-files -z '*.nix' | xargs -0 nixfmt --check
nix eval --raw .#darwinConfigurations.maxwells-macos.system.drvPath
nix flake check --no-build
```

- 在 `aarch64-darwin` 上按 [维护手册](docs/maintenance.md#后续构建) 构建。对
  Rift 改动可只构建
  `nix build --no-link .#checks.aarch64-darwin.rift-config`，核对生成的 TOML。
- 变更登录项或服务后，在目标 Mac 验证实际启动与状态。需要执行
  `darwin-rebuild switch` 或改动系统状态时，按任务授权的范围操作。
- 交付时区分求值、构建、激活和实机运行的结果。未执行的检查说明平台、权限或依赖限制。
