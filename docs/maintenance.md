# 维护

[返回 README](../README.md)

## 安装

安装默认使用可联网的 Mac。

- **安装 Determinate Nix**。使用官方 macOS 安装包。已有 Nix 环境按迁移指南接管，保留 store 和 profiles。重新打开终端后用 `nix --version` 确认。若缺少 Xcode Command Line Tools，运行 `xcode-select --install`。 [macOS 迁移指南](https://docs.determinate.systems/guides/migrating-from-upstream-nix/#macos)

- **迁移时的配置文件冲突**。若首次激活提示 `/etc/nix/nix.custom.conf` 已存在，先检查安装器写入的内容。保留需要的设置后，将原文件备份到未占用的路径，再重新激活。后续由 `system/nix.nix` 管理。

- **构建配置**。复制或检出完整仓库，核对 [darwin.nix](../darwin.nix) 中的用户名。从仓库目录执行构建和首次激活。

  ```sh
  cd "$HOME/Documents/darwin"
  nix --extra-experimental-features pipe-operators build \
    path:.#darwinConfigurations.maxwells-macos.system
  ```

- **首次激活**。构建成功后，从同一目录运行。nix-homebrew 会安装 Homebrew。若需接管已有的 Homebrew，可在接管时临时启用 `autoMigrate`。

  ```sh
  sudo ./result/sw/bin/darwin-rebuild switch \
    --flake path:.#maxwells-macos \
    --option extra-experimental-features pipe-operators
  ```

## 后续构建

- 在仓库目录构建。

  ```sh
  darwin-rebuild build --flake path:.#maxwells-macos
  ```

- 构建成功后切换。

  ```sh
  sudo darwin-rebuild switch --flake path:.#maxwells-macos
  ```

- **首次切换备份**。首次切换时，Home Manager 把冲突的本地文件备份为 `*.hm-backup`。仅存在于备份里的设置需要按需补入 Nix。

## Tribuchet

第一次构建完成后，在切换前为本机 hub 和 worker 签发 mTLS 证书。CA 私钥留在 root 专用目录，已有 CA 时沿用。

```sh
tribuchet="$PWD/result/sw/bin/tribuchet"
sudo install -d -m 0700 /var/root/tribuchet-ca /etc/tribuchet/ca /var/lib/tribuchet/tls
sudo "$tribuchet" ca init --dir /var/root/tribuchet-ca
sudo "$tribuchet" ca issue maxwells-macos.local --dir /var/root/tribuchet-ca
sudo "$tribuchet" ca issue mac-worker --dir /var/root/tribuchet-ca
sudo install -m 0644 /var/root/tribuchet-ca/ca.crt /etc/tribuchet/ca/ca.crt
sudo install -m 0644 /var/root/tribuchet-ca/maxwells-macos.local.crt /etc/tribuchet/ca/hub.crt
sudo install -m 0600 /var/root/tribuchet-ca/maxwells-macos.local.key /etc/tribuchet/ca/hub.key
sudo install -o 400 -m 0644 /var/root/tribuchet-ca/ca.crt /var/lib/tribuchet/tls/ca.crt
sudo install -o 400 -m 0644 /var/root/tribuchet-ca/mac-worker.crt /var/lib/tribuchet/tls/worker.crt
sudo install -o 400 -m 0600 /var/root/tribuchet-ca/mac-worker.key /var/lib/tribuchet/tls/worker.key
sudo /usr/sbin/chown 400 /var/lib/tribuchet/tls
```

切换后查看 `/var/log/tribuchet-hub.log` 和 `/var/log/tribuchet-worker.log`，核对 worker 注册。其他 worker 使用各自的客户端证书连接 `https://maxwells-macos.local:7437`。跨网段时需让这个名称解析到 Mac 的可达地址，并确认防火墙允许连接。[上游模块](https://github.com/Mic92/tribuchet/blob/bec60936beecddf39bb9a77894e0a23a3abd8eaf/nix/darwin-module.nix)

普通构建沿用 Determinate Nix 的默认路径。需要把单次 Apple Silicon 构建提交给 hub 时，替换下列命令中的 `<installable>`。

```sh
sudo nix --extra-experimental-features external-builders build --store local \
  --option external-builders \
  '[{"systems":["aarch64-darwin"],"program":"/run/current-system/sw/bin/tribuchet","args":["attach","--socket","/var/lib/tribuchet/hub/attach.sock"]}]' \
  '<installable>'
```

## 排查

- **菜单栏**。用 `defaults read NSGlobalDomain _HIHideMenuBar` 检查，桌面应返回 `0`。用 `killall MenuBarAgent ControlCenter` 刷新。
- **Rift**。用 `rift-cli query workspace-layout` 检查布局，改动后用 `rift-cli execute config reload` 重载。服务异常时用 `launchctl print gui/$(id -u)/git.acsandmann.rift` 查看状态。
- **Homebrew 拒绝加载第三方 tap**。激活和交互终端都要求条目存在于 `~/.config/homebrew/trust.json`。按报错用 `brew trust <tap>` 补记后重新激活。
- **迁移后 daemon 连接失败**。用 `launchctl print system/systems.determinate.nix-daemon` 和 `nix store info` 检查官方 daemon。若旧的 `org.nixos.nix-daemon` 仍被加载，先停用并备份旧启动项，再重启官方 daemon，避免两个服务争用 socket。
- **Nix GC 权限错误**。在「隐私与安全性 → 应用管理」授权终端，再运行 `sudo nix-store --store local --gc`。

其他故障见 [问题记录](issues.md)。
