# 维护与部署

[返回 README](../README.md)

## 打包与兼容

OmniDiff 的 overlay 补充 pkg-config 和 Oniguruma 作为构建依赖。应用配置由模块生成。上游打包层也有少量适配，例如 nix-homebrew 的 Ruby 路径与更新机制、Pi 的 npm 模型目录，以及 Herdr 内嵌 libghostty 的工具查找路径。

## 已知问题与排查

- **菜单栏**。用 `defaults read NSGlobalDomain _HIHideMenuBar` 检查，普通桌面应返回 `0`。旧状态未刷新时，可用 `killall MenuBarAgent` 和 `killall ControlCenter` 重启相关进程。
- **Rift**。用 `launchctl print gui/$(id -u)/git.acsandmann.rift` 核对 `--config`，用 `rift-cli query workspace-layout` 检查是否为 `scrolling`。出现 `Another Rift instance is already running` 时检查重复登录项。需重启现有服务时用 `launchctl kickstart -k gui/$(id -u)/git.acsandmann.rift`。升级后可用 `rift-cli execute config reload` 检查配置错误。
- **Nix GC**。旧 `.app` 报 `chmod ... Operation not permitted` 时，检查当前终端在「隐私与安全性 → 应用管理」中的授权。重开已获授权的终端后可运行 `sudo nix-store --store local --gc`。迁移清理记录位于 `~/Library/Application Support/Darwin Cleanup/` 和 `/var/root/Library/Application Support/Darwin Cleanup/`。
- **Swift Collections 构建**。若遇到 `install_name_tool` 报错，检查锁定的上游依赖和实际失败的 derivation。

## 部署与检查

先确认 [`darwin.nix`](../darwin.nix) 中的用户名和主机名，再在仓库目录执行。

```sh
nix flake check --no-build
nix eval --raw .#darwinConfigurations.MacBook.system.drvPath
darwin-rebuild build --flake .#MacBook
```

确认构建成功后执行 `sudo darwin-rebuild switch --flake .#MacBook`。

首次安装 Lix 使用官方安装器，之后由 `nix.package = pkgs.lix` 管理。首次激活由 nix-homebrew 安装 Homebrew，已有手工安装时可在接管阶段临时启用 `autoMigrate`。普通 Git Flake 需要先 `git add` 新文件。

用 `nix flake update` 更新锁定输入，再运行上面的检查。手动更新 Homebrew 时使用 `brew update` 和 `brew bundle`，用 `brew bundle check --no-upgrade` 检查清单。Nix 回滚只影响 Nix 管理的部分，Homebrew 应用和账号同步设置独立管理。
