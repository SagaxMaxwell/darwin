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

Fresh、Zed、Herdr、Codex、Pi 和 Tabularis 的设置文件由 Nix 生成，并以只读文件链接到 Nix store。持久修改写回对应模块。首次切换时，Home Manager 把冲突的本地文件备份为 `*.hm-backup`。仅存在于备份里的设置需要按需补入 Nix。

## Nix 配置风格

- 按功能归组。多个 `programs`、`services` 或 `settings` 选项放进同一个属性集，块内的短路径可以用点号。
- 包列表显式写 `pkgs.foo`。只安装包用 `home.packages`，需要模块生成配置、提供集成或管理服务时用 `programs.foo` 或相应模块。
- 同名赋值用 `inherit foo;`，从已有属性集取同名字段用 `inherit (source) foo;`。
- 复用值默认在使用处用局部 `let … in …`。被文件内多个部分共用的值放在文件级 `let`。字体回退在各自的配置文件里定义 `fontFallbacks`。
- 固定的配置项逐条声明，便于单独修改。根据输入计算的列表或属性集可以用映射。
- 配置文件采用声明式管理。有原生只读选项时显式关闭可变模式，其余支持读取静态配置的应用可用 `pkgs.formats` 生成 JSON、TOML 等格式，再由 Home Manager 链接到 Nix store。缺少支持的字段暂缓。
- 自写 Shell 脚本用 `pkgs.writeShellApplication`，依赖列入 `runtimeInputs`。引用 Nix 包的主程序用 `lib.getExe pkgs.nushell`，需要指定二进制名时用 `lib.getExe' pkgs.systemd "resolvectl"`。系统自带命令可以使用其绝对路径，例如 `/usr/bin/open`。
- 能在一个属性集里写完的配置直接声明。`//` 用于合并已有数据，`lib.mkMerge` 用于需要按模块语义合并的定义。
- 连续的转换优先用 Lix 的 `|>`，例如 `builtins.readFile path |> builtins.fromTOML`。
- 普通条件值用 `if … then … else …`，条件列表用 `lib.optional` 或 `lib.optionals`，条件模块块用 `lib.mkIf`。需要修改模块优先级时才用 `lib.mkDefault` 或 `lib.mkForce`。
- 注释用简短英文，单独成行，上方留空行。

## 软件来源

Nix 使用 `nixpkgs-unstable`。社区 Flake 在 [`flake.nix`](flake.nix) 接入并由 [`flake.lock`](flake.lock) 锁定，通过 overlays 向 nix-darwin 和 Home Manager 提供软件包。Homebrew 清单位于 [`system/homebrew.nix`](system/homebrew.nix)。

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
| 登录启动 | Home Manager 启动 AdGuard Mini、Ghostty、Quantumult X、Shottr 和 Zen，其中 AdGuard Mini 和 Shottr 后台打开 |
| 字体 | [`system/fonts.nix`](system/fonts.nix) 声明 Amstelvar、Roboto、Google Sans Flex、Inter、Monaspace、Recursive、Maple Mono、昭源、思源、Noto Color Emoji、OpenMoji 等字体 |

Dock、菜单栏等偏好通过 nix-darwin 的 `system.defaults` 声明。激活时由模块写入 macOS 偏好数据库，这些值在系统里仍可修改。

### Rift

Rift 从 Homebrew 安装，由 Home Manager 在图形登录时通过 launchd 启动。配置写在 [`apps/rift.nix`](apps/rift.nix)，生成 `~/.config/rift/config.toml`，由 launchd 通过 `--config` 载入。服务在异常退出、崩溃或配置变更时重新启动。

| 项目 | 设置 |
| --- | --- |
| 布局 | `scrolling`，新空间默认启用，开启动画 |
| 列宽与间距 | 默认 70%，预设 50% / 70% / 90%，最大 90%，水平和垂直间距均为 8 px |
| 快捷键 | `⌥ Enter` 新开 Ghostty 窗口，`⌥ 0`–`⌥ 3` 切换工作区，`⌥ ⇧ 0`–`⌥ ⇧ 3` 移动窗口 |
| 切换当前列宽 | `rift-cli execute layout switch-preset-column-width` |
| 设置和状态 | `rift-cli settings`、`rift-cli query workspace-layout` |

首次启动需授予辅助功能权限，并在「桌面与程序坞 → 调度中心」开启「显示器具有单独的空间」。列宽预设目前通过 CLI 循环切换。

## 桌面应用

| 应用 | 当前配置 |
| --- | --- |
| Tabularis | 用 Homebrew 安装。Home Manager 生成 `~/Library/Application Support/tabularis/config.json` 并启用 `followSystemTheme`。应用存放在该文件中的会话状态可能无法跨重启保留 |
| 图片与文档 | 系统「预览」用于查看图片和 PDF |

### Zen Beta

通过上游 Home Manager 模块安装签名的 Zen Beta。默认浏览器在 macOS 系统设置中选择。策略禁用应用内更新和默认浏览器检查，安装 AdGuard AdBlocker，将 Google 设为默认搜索引擎。Home Manager 管理 `profiles.ini`，默认档和目录均为 `zen-nix`。页面间距由只读的 `user.js` 设为 0，外部链接进入最近使用的工作区。外链路由由上游模块在激活时写入 Zen 自己维护的 `zen-space-routing.jsonlz4`。应用入口位于 `~/Applications/Home Manager Apps/Zen Browser (Beta).app`。激活前用 **⌘Q** 退出 Zen，现有 `Profiles/zen-nix` 目录会继续使用。

### mpv

使用 `hwdec = "auto"`、`vo = "gpu-next"`、`gpu-api = "auto"`，视频外背景不透明度为 0.8。关闭内置 OSC，由 `uosc` 提供播放界面。

| 功能 | 软件包 |
| --- | --- |
| 界面与缩略图 | `uosc`、`thumbfast` |
| 跳过赞助片段 | `sponsorblock-minimal` |
| 片头、回顾与片尾 | `smartskip` |
| 静音跳过与加速 | `skipsilence` |
| 字幕同步 | `autosubsync-mpv` |
| 同步观影 | `syncplay` |
| 超分着色器 | `anime4k` |

Anime4K 提供可用的着色器资源，实际启用取决于播放器配置。

## 终端与开发工具

Ghostty 默认打开 Nushell。Ghostty 与 Zed 使用浅色 GitHub Dark Dimmed、深色 IR Black，背景不透明度为 0.8，开启背景模糊。Fresh 的 `terminal` 主题跟随终端前景、背景和 ANSI 色板。

Ghostty 和 Zed 各自声明终端字体回退顺序，当前均为 Monaspace Neon Var → Cascadia Code NF → Maple Mono NF → Maple Mono NF CN → Recursive → Sarasa Mono SC → Sarasa Term SC。Ghostty 和 Zed 从 Homebrew 安装，Home Manager 通过 `package = null` 接管配置。Ghostty 的 CLI 路径由 `home.sessionPath` 补充。

| 类别 | 软件和集成 |
| --- | --- |
| Shell | Nushell、Bash、Fish、Zsh、Starship、devenv（Nushell 集成） |
| 文件与文本 | `broot`、`mcat`、`ast-grep`、`fd`、`ripgrep`、Yazi |
| 网络与 Nix | `resterm`、`sendme`、`zstd`、`nix-output-monitor`、`nix-tree`、`mvs` |
| 日常工具 | Atuin、bottom、zoxide、tealdeer、Mole（`mo`） |
| 开发 | Rustup、Bun、uv、gh、OmniDiff |

### Fresh 与 Zed

Fresh 是 `EDITOR`、`VISUAL`、Git 和 Pi 使用的终端编辑器。启用输入补全、系统剪贴板、相对行号、软换行、行内诊断和内联提示，状态栏分隔符设为 `""`。

| 语言 | 语言服务 | 保存时格式化 |
| --- | --- | --- |
| Nix | `tix lsp`，Zed 通过 `nil` 入口调用并禁用 `nixd` | `nixfmt` |
| Python | ty、Ruff | Ruff |
| Rust | rust-analyzer | Fresh 使用 rustfmt |
| TOML | Tombi | Tombi |
| JS、TS 和 Web 文件 | Zed 的 JS、JSX、TS、TSX 使用 Oxc 扩展 | Oxfmt，具体文件类型见 [Fresh](editor/fresh.nix) 和 [Zed](editor/zed.nix) |

Tix 使用 nixpkgs 原始包和默认配置。OmniDiff 是 `git difftool` 的默认工具。Git 启用 `rerere`、`fetch.prune`、`zdiff3` 和 `push.autoSetupRemote`。

## Agent 与会话工具

| 工具 | 配置与使用 |
| --- | --- |
| Herdr | nixpkgs 提供桌面应用 `herdr-app`、会话运行时 `hc` 和 TUI `herdr`。TUI 使用 `terminal` 主题，桌面应用使用自身默认外观，TUI 和 `hc` 均使用 Nushell。iOS 可经 SSH 接入 `herdr-core`。 |
| Codex | Home Manager 生成配置并启用 Herdr 会话钩子。 |
| Pi | 使用 `system` 主题，默认为 OpenRouter 的 `openrouter/free`，通过 Bun 安装声明的 npm 扩展，加载 Herdr 会话扩展。账号凭据由用户管理。 |
| Kitesurf | Codex 使用 `chrome-devtools-mcp` 连接 `wss://kitesurf.dev/devtools/browser`，可用 `/mcp` 查看。CLI 可用 `kitesurf --playground --mode=ansi https://example.com` 试用。Pi 可通过 `.pi/mcp.json` 或 `~/.pi/agent/mcp.json` 接入同一个桥接器。 |
| Gas City | `gc` 默认使用 Herdr 作为会话后端。 |
| Delta | `zed-delta` cask 提供 `Delta.app` 和 `delta` CLI。登录、协作空间和设置由应用管理。 |

Herdr 开启 Agent 恢复、pane 历史和 Kitty 图片协议。退出客户端（`Ctrl+B` 后按 `Q`）保留后台进程，可恢复布局、受支持的 Agent 会话和屏幕历史。图片显示取决于 Agent 的终端识别。版本由 Nix 管理。[Herdr 会话恢复](https://herdr.dev/docs/session-state/)

Gas City 通过 `GC_SESSION=herdr` 选择默认会话后端，`GC_SUPERVISOR_ENV=GC_SESSION` 将该值传给 supervisor。首次使用先设置 Dolt 身份并运行 `gc init`。已有 supervisor 可用 `gc supervisor install` 同步环境。ACP Agent 使用自己的后端。[Gas City 指南](https://github.com/gastownhall/gascity#get-it-running) · [Herdr 集成](https://github.com/gastownhall/gascity/blob/v1.5.1/docs/reference/herdr-provider.md)

Delta 的设置随账号同步，浅色与深色主题通过应用设置管理。需要 Zed 的语言服务或保存格式化时，可用 Delta 的 **Open in Zed**。[Delta 设置](https://delta.dev/docs/configuration/settings) · [语言支持](https://delta.dev/docs/agents/language-support)

## 网络与端口

nix-darwin 启用 OpenSSH，默认使用 `22/tcp`。NetBird 使用官方 `netbirdio/tap/netbird-ui` cask，由 cask 安装 CLI 依赖并设置后台服务。登录时启动、DNS、路由、按需连接和内置 SSH 由 NetBird 客户端管理。

## 软件取舍

| 项目 | 当前选择或原因 |
| --- | --- |
| CleanSys | 当前锁定的 nixpkgs 尚未收录 CleanSys，暂用 nixpkgs 的 `mole-cleaner`（Mole） |
| Hickory DNS | 虽有包，但接入代理 TUN/DNS 需要额外适配；macOS 继续使用系统网络栈和现有代理工具 |
| Meta oomd / MetaOOM | Linux 服务，macOS 不适用；内存管理由 macOS 负责 |
| Cassotis、Rime 万象及独立语法模型 | 没有稳定的跨平台 Nix 来源；保留当前 Fcitx/Rime 仅在 NixOS 使用 |
| Spacedrive 2.x | 当前版本和索引兼容性不足；macOS 使用 Homebrew 文件管理器或 Finder |
| Ringboard | Wayland 剪贴板服务，macOS 不适用；系统剪贴板由 macOS 管理 |
| mimalloc、LLVM libc | 不做全局 libc 或分配器替换，避免破坏应用运行时 |
| mdevd、替换 journald、替换 systemd | macOS 不使用这些 Linux 系统服务；保留 Darwin 原生 launchd 和日志机制 |
| mvs | Multiverse 提交 `8ffc3e2` 在 Apple Silicon 上构建时缺少 SQLite 链接库（`ld: library not found for -lsqlite3`），暂固定到已验证可用的 `14c5f36`。[上游 issue #35](https://github.com/fzakaria/nixpkgs-multiverse/issues/35) |
| OpenGrep | 目前没有可用的 Darwin Nix 包，暂不安装 |
| lsr、nvtop、wl-clipboard-rs | 当前锁定的包面向 Linux 或 Wayland，Darwin 使用现有终端和系统工具 |
| Impression、Ventoy、Mission Center | 当前锁定的包支持 Linux，Darwin 使用系统磁盘工具和活动监视器 |
| ddcutil、Mesa/VA-API 工具、AMD/Intel/NVIDIA 工具 | 依赖 Linux 图形栈或硬件接口，Darwin 使用 macOS 原生显示和图形工具 |

mpv 的 `mpris` 仅用于 Linux。额外的片头识别、字幕转写、翻译、下载及其他扩展暂缓，界面和缩略图继续使用 `uosc` 和 `thumbfast`。

## 打包与兼容

OmniDiff 的 overlay 补充 pkg-config 和 Oniguruma 作为构建依赖。应用配置由模块生成。上游打包层也有少量适配，例如 nix-homebrew 的 Ruby 路径与更新机制、Pi 的 npm 模型目录，以及 Herdr 内嵌 libghostty 的工具查找路径。

## 已知问题与排查

- **菜单栏**。用 `defaults read NSGlobalDomain _HIHideMenuBar` 检查，普通桌面应返回 `0`。旧状态未刷新时，可用 `killall MenuBarAgent` 和 `killall ControlCenter` 重启相关进程。
- **Rift**。用 `launchctl print gui/$(id -u)/git.acsandmann.rift` 核对 `--config`，用 `rift-cli query workspace-layout` 检查是否为 `scrolling`。出现 `Another Rift instance is already running` 时检查重复登录项。需重启现有服务时用 `launchctl kickstart -k gui/$(id -u)/git.acsandmann.rift`。升级后可用 `rift-cli execute config reload` 检查配置错误。
- **Nix GC**。旧 `.app` 报 `chmod ... Operation not permitted` 时，检查当前终端在「隐私与安全性 → 应用管理」中的授权。重开已获授权的终端后可运行 `sudo nix-store --store local --gc`。迁移清理记录位于 `~/Library/Application Support/Darwin Cleanup/` 和 `/var/root/Library/Application Support/Darwin Cleanup/`。
- **Swift Collections 构建**。若遇到 `install_name_tool` 报错，检查锁定的上游依赖和实际失败的 derivation。

## 部署与检查

先确认 [`darwin.nix`](darwin.nix) 中的用户名和主机名，再在仓库目录执行。

```sh
nix flake check --no-build
nix eval --raw .#darwinConfigurations.MacBook.system.drvPath
darwin-rebuild build --flake .#MacBook
```

确认构建成功后执行 `sudo darwin-rebuild switch --flake .#MacBook`。

首次安装 Lix 使用官方安装器，之后由 `nix.package = pkgs.lix` 管理。首次激活由 nix-homebrew 安装 Homebrew，已有手工安装时可在接管阶段临时启用 `autoMigrate`。普通 Git Flake 需要先 `git add` 新文件。

用 `nix flake update` 更新锁定输入，再运行上面的检查。手动更新 Homebrew 时使用 `brew update` 和 `brew bundle`，用 `brew bundle check --no-upgrade` 检查清单。Nix 回滚只影响 Nix 管理的部分，Homebrew 应用和账号同步设置独立管理。
