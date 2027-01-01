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

## OxSSH 远程登录

首次切换前确认目标账户的 `~/.ssh/authorized_keys` 包含客户端公钥。
OxSSH 默认关闭密码登录，要求混合后量子密钥交换。保留本地控制台访问，
切换后从另一台机器新建连接验证登录和文件传输。

切换前确认 `/etc/ssh/ssh_host_ed25519_key` 存在。新 Mac 缺少主机密钥时，
用 `sudo ssh-keygen -A` 生成缺失的密钥。切换后用
`sudo launchctl print system/org.oxssh.oxsshd` 检查服务。
不要同时开启 macOS 的「远程登录」，以免争用 22 端口。

`ssh` 默认调用 OxSSH，`ssh2` 保留原生 OpenSSH 客户端。用户自行维护 `~/.ssh/config`。

## MCP 凭据

`NIA_API_KEY`、`GITHUB_MCP_TOKEN` 分别优先于
`~/.config/mcp/nia.token`、`~/.config/mcp/github.token`。
令牌必须非空，不能包含空白字符。环境变量为空时回退到对应文件。
每个文件只写一行令牌，允许末尾换行。文件须归当前用户所有、权限为 `0600`，
不要使用符号链接、键值对或引号。通过本地编辑器填写，避免把令牌写进命令历史。
更新后重启对应 MCP 客户端。凭据文件由用户保管，禁止提交到仓库或复制进 Nix Store。

## Vykar 本地备份

[备份模块](../apps/backup.nix)每日 19:30 以当前用户身份备份 `~/Documents`，
跳过 `target`、`node_modules`、`.venv`、`.direnv` 和 `__pycache__`。
保留 7 个日、4 个周、3 个月恢复点，每次检查 10%，每 30 天完整检查。
首次执行 `backup-documents` 会在 `~/.local/share/vykar/documents` 初始化加密库，
将随机口令保存至 `~/.config/vykar/passphrase`。已有仓库缺少口令时不会重置。
定时任务和 `backup-documents` 要求口令文件非空、归当前用户所有、权限为 `0600`，且不能是符号链接。
请另存口令和仓库密钥，单盘损坏时本地副本也可能丢失。

```sh
backup-documents
vykar list
vykar check
vykar restore latest ~/vykar-restore-test
```

在新的空目录试恢复，核对内容后再取回文件。手动操作时确认当前目录没有覆盖用户设置的
`vykar.yaml`。升级时先核对上游稳定标签，更新 `flake.nix` 后运行 `nix flake update vykar`。

任务由用户 launchd 管理，需有登录会话。切换后检查 macOS 对“文稿”文件夹的访问授权，
用 `vykar list` 确认定时任务实际写入快照，不能只凭手动运行成功判断。

## Nix Store 维护

空闲空间低于 8 GiB 时，Nix 尝试清理未引用的路径，目标为 20 GiB。
自动回收只影响可回收对象。使用 `nix-store --gc --print-roots` 查根，
分别检查系统和用户自己的 profile 历史。用户 profile、项目 `result` 链接和手工登记的根
可能继续保留旧路径。确认用途和回滚需求后再清理。

## 检查公共配置

修改公共配置时，与 NixOS 仓库中对应的文件逐项比较，并同步适用于两套系统的变更。
两个仓库可以分别检出和求值。

- 共用备份模块：`apps/backup.nix`
- 规范：`docs/nix-style.md` 的「编写配置」及共有工作规则
- Agent
  与会话：`apps/agent-mcp.nix`、`apps/agent-skills.nix`、`apps/herdr.nix`、`apps/pi.nix`
- 核对 `apps/zen.nix` 的浏览器策略和 `apps/mpv.nix` 的播放设置，保留签名应用、文件关联和平台插件差异。
- 逐项比较 `editor/fresh.nix`、`editor/mitos.nix`。对 `editor/zed.nix` 核对语言服务、格式化与任务，保留平台包、字体和调试器差异。

### 编辑器验证

切换系统后，分别运行 `ms --health bash`、`ms --health nu` 和 `ms --health rust`，
检查 Mitos 能否找到语言服务器和格式化工具。用 `rustc -Vv`、`cargo clippy -V`、
`rustfmt --version` 和 `rust-analyzer --version` 验证 rust-overlay 工具链。
确认 `rustc -Vv` 的 `release` 包含 `nightly`。终端和编辑器共用用户工具链，
由 `flake.lock` 锁定的 rust-overlay 选择当前平台上所需组件齐全的最新 nightly。
项目需要特定版本时通过开发环境选择，系统工具链不会自动按 `rust-toolchain.toml` 下载其他版本。
如果 `~/.cargo/bin` 仍有旧代理，用 `which -a cargo` 核对路径顺序。
在有单元测试的 Rust 项目中，用 `cargo expand` 检查宏展开，
用 `cargo nextest run` 运行测试，用 `cargo llvm-cov --summary-only` 查看覆盖率。
用 `cargo miri test` 检查测试路径中的未定义行为，首次运行可能需要联网准备标准库。

按[编辑器工具表](apps.md#mitosfresh-与-zed)核对，同一份样例分别在三个编辑器中保存两次，
第二次保存应无额外差异。重点检查 Zsh、TSX、JSONC 和 SCSS。

- Fresh 用 `fresh --cmd config show` 查看合并后的 `languages` 和 `lsp`，确认格式化与自动启动。
- Mitos 用 `ms --health javascript` 检查调试器，用 `ms --health rust` 检查 DAP 初始化。
- Zed 确认扩展已安装，查看语言服务日志。在单一二进制 Cargo 项目中设置断点，运行
  `debugger: start` 并选择 `Rust · Build and debug`。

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

[容器模块](../apps/containers.nix)为新虚拟机设置 6 个 CPU、4 GiB 内存和 100 GiB 虚拟磁盘。
在 Nushell 中执行 `podman-dev`。没有虚拟机时创建默认虚拟机，已有默认虚拟机时按需启动。
命令通过该机器的 socket 执行 `podman info`，连接成功后才更新当前 Shell 的 `DOCKER_HOST`。
如果其他虚拟机正在运行，或列表中只有自定义虚拟机，用 `podman machine list` 核对并手动选择。
系统激活不会重建或调整已有虚拟机。
开发完成后可用 `podman machine stop` 关闭默认虚拟机。生产服务独立部署。

用 `podman system df` 查看空间占用。`podman image prune --filter until=720h`
会在确认后清理创建超过 30 天的悬空镜像。BuildKit 缓存单独管理。

若 BuildKit 在名为 `buildkit` 的 Podman 容器中运行，用以下命令检查连接和缓存。

```sh
buildctl --addr podman-container://buildkit debug workers
buildctl --addr podman-container://buildkit du
```

需要清理缓存时再运行 `buildctl --addr podman-container://buildkit prune`。
远端服务用 `buildctl --addr "$BUILDKIT_HOST" debug workers` 检查连接。

[Podman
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
