# 维护

[返回 README](../README.md)

## 安装

安装默认使用可联网的 Mac。

- **安装 Determinate Nix**。使用官方 macOS 安装包。已有 Nix
  环境按迁移指南接管，保留 store 和 profiles。重新打开终端后用 `nix --version`
  确认。若缺少 Xcode Command Line Tools，运行 `xcode-select --install`。 [macOS
  迁移指南](https://docs.determinate.systems/guides/migrating-from-upstream-nix/#macos)

- **迁移时的配置文件冲突**。若首次激活提示 `/etc/nix/nix.custom.conf`
  已存在，先检查安装器写入的内容。保留需要的设置后，将原文件备份到未占用的路径，再重新激活。后续由
  `system/nix.nix` 管理。

- **构建配置**。复制或检出完整仓库，核对 [darwin.nix](../darwin.nix)
  中的用户名。从仓库目录执行构建和首次激活。

  ```sh
  cd "$HOME/Documents/darwin"
  nix --extra-experimental-features pipe-operators build \
    .#darwinConfigurations.maxwells-macos.system
  ```

- **首次激活**。构建成功后，从同一目录运行。nix-homebrew 会安装
  Homebrew。若需接管已有的 Homebrew，可在接管时临时启用 `autoMigrate`。

  ```sh
  sudo ./result/sw/bin/darwin-rebuild switch \
    --flake .#maxwells-macos \
    --option extra-experimental-features pipe-operators
  ```

## 后续构建

- 在仓库目录构建。

  ```sh
  darwin-rebuild build --flake .#maxwells-macos
  ```

- 构建成功后切换。

  ```sh
  sudo darwin-rebuild switch --flake .#maxwells-macos
  ```

- **首次切换备份**。首次切换时，Home Manager 把冲突的本地文件备份为
  `*.hm-backup`。若已有同名备份，先比较并另存需要保留的内容。
  本仓库未启用 `overwriteBackup`。

- **Flake 文件范围**。日常从 Git 工作区使用 `.#`，新增模块先用
  `git add --intent-to-add <文件>` 让 Flake 识别。使用 `path:.#…`
  时会读取整个目录，先确认目录内没有明文凭据或私有配置。

- **配置检查**。用 `nix flake check --no-build` 求值。在 `aarch64-darwin` 上执行
  `nix flake check` 构建检查产物，包括 Rift 配置。使用 `nix fmt` 格式化 Nix
  文件。

## 检查公共配置

修改公共配置时，与 NixOS 仓库中对应的文件逐项比较，并同步适用于两套系统的变更。
两个仓库可以分别检出和求值。

- 规范：`docs/nix-style.md` 的「编写配置」及共有工作规则
- Agent
  与会话：`apps/agent-mcp.nix`、`apps/agent-skills.nix`、`apps/herdr.nix`、`apps/pi.nix`
- 编辑器：`editor/fresh.nix`、`editor/mitos.nix`

## Python 项目模板

两个模板分别接入上游 uv2nix 与 pyproject.nix。进入准备初始化的 Python 项目目录，
按项目的依赖来源选用一条命令。

- 使用 `uv.lock` 锁定工作区依赖时，运行
  `nix flake init -t "$HOME/Documents/darwin#python-uv"`。
- 使用 `pyproject.toml` 描述依赖，并从 Nixpkgs 选取 Python 包时，运行
  `nix flake init -t "$HOME/Documents/darwin#python-pyproject"`。

这两条命令复制上游的示例文件，适合在空目录初始化。在已有项目里按需合并示例，
保留项目原有依赖声明。项目用自己的 `flake.lock` 锁定依赖。
[uv2nix 文档](https://pyproject-nix.github.io/uv2nix/) ·
[pyproject.nix 文档](https://pyproject-nix.github.io/pyproject.nix/)

## 更新 brew-nix 应用

`system/homebrew.nix` 启用 brew-nix。应用由 Home Manager 安装。运行
`nix flake update brew-api` 刷新 Cask 元数据，运行 `nix flake update brew-nix`
更新转换器。切换前构建对应应用并验证签名。

从 Homebrew 迁移的应用在切换前退出旧进程。切换后核对 `brew list --cask`、
`~/Applications/Home Manager Apps` 和登录项。旧安装路径专属的权限条目按应用清理，
保留同一 Bundle ID 共用的应用数据和权限。若 Dock 原来固定到 `/Applications`
下的旧路径，从 Home Manager 的应用目录重新固定。

## 容器与 InfluxDB

[容器模块](../apps/containers.nix)安装 Podman 和 BuildKit。先用
`podman machine list`
查看已有虚拟机。首次使用且没有虚拟机时，初始化并启动默认虚拟机。

```sh
podman machine init
podman machine start
podman info
```

已有虚拟机时，直接用 `podman machine start <名称>` 启动。BuildKit 的 `buildctl`
需要连接一个已经运行的 `buildkitd`，可用
`buildctl --addr "$BUILDKIT_HOST" debug workers` 检查连接。 [Podman
安装说明](https://podman.io/docs/installation) · [BuildKit
客户端](https://github.com/moby/buildkit/blob/master/docs/reference/buildctl.md)

[InfluxDB 模块](../apps/influxdb.nix)声明本机监听地址。在新的登录环境中运行
`influxd`，Web 界面位于 `http://127.0.0.1:8086/`。
数据库文件、账号、令牌和初始化状态由 InfluxDB 管理。 [InfluxDB 2
配置](https://docs.influxdata.com/influxdb/v2/reference/config-options/)

## 排查

- **菜单栏**。用 `defaults read NSGlobalDomain _HIHideMenuBar` 检查，桌面应返回
  `0`。用 `killall MenuBarAgent ControlCenter` 刷新。
- **Rift**。用 `rift-cli query workspace-layout` 检查布局，改动后用
  `rift-cli execute config reload` 重载。服务异常时用
  `launchctl print gui/$(id -u)/git.acsandmann.rift` 查看状态。
- **Homebrew 拒绝加载第三方 tap**。激活和交互终端都要求条目存在于
  `~/.config/homebrew/trust.json`。按报错用 `brew trust <tap>` 补记后重新激活。
- **迁移后 daemon 连接失败**。用
  `launchctl print system/systems.determinate.nix-daemon` 和 `nix store info`
  检查官方 daemon。若旧的 `org.nixos.nix-daemon`
  仍被加载，先停用并备份旧启动项，再重启官方 daemon，避免两个服务争用 socket。
- **Nix GC 权限错误**。在「隐私与安全性 → 应用管理」授权终端，再运行
  `sudo nix-store --store local --gc`。

其他故障见 [问题记录](issues.md)。
