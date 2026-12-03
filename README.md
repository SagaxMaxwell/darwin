# Darwin 配置

面向 Apple Silicon 的 macOS 配置，使用 nix-darwin、Home Manager、Lix、nix-homebrew 和 Rift。系统配置、用户配置、应用来源和服务均由 Flake 声明，`flake.lock` 固定 Nix 输入，Homebrew 应用按 Brewfile 管理。

## 结构

- Home Manager 管理用户配置和用户服务，nix-darwin 管理系统设置，Homebrew 和 Nix 安装各自声明的 macOS 应用。
- `nixpkgs` 跟踪 `nixpkgs-unstable`，实际版本由 `flake.lock` 固定；不使用旧 channel。
- 编辑器、Agent、字体和终端各保留一份配置入口，不重复安装或声明服务。
- Fresh、Zed、Herdr、Codex、Pi 保留可变配置，Nix 管理声明项。可变用户配置中的旧字段需手动清理。
- macOS 普通桌面不自动隐藏菜单栏，由 `darwin.nix` 声明；全屏沿用系统默认行为。
- nix-darwin 的 `system.stateVersion` 为 `7`，Home Manager 的 `home.stateVersion` 为 `26.11`，两者表示兼容基线。

### 文件结构

| 文件 | 内容 |
| --- | --- |
| `flake.nix` / `flake.lock` | `MacBook` 入口、社区软件包 overlays、外部模块和输入锁定 |
| `darwin.nix` | 系统服务、macOS 默认项、Home Manager 接入 |
| `home.nix` | Home Manager 入口、兼容基线和基础 XDG 设置 |
| `apps/desktop.nix` | 浏览器、mpv、同步观影、Anime4K、Tabularis 外观、登录项、Rift 接入 |
| `apps/terminal.nix` | Ghostty、Shell、终端工具 |
| `apps/development.nix` | Git、开发工具、AI 工具、Herdr/Gas City 接入 |
| `apps/herdr.nix` | Herdr 与 Codex、Pi 集成 |
| `apps/rift.nix` | Rift TOML 配置与 launchd 常驻服务 |
| `editor/fresh.nix` / `editor/zed.nix` | 编辑器、主题、语言工具 |
| `system/homebrew.nix` | nix-homebrew、Brewfile、Homebrew PATH |
| `system/fonts.nix` | 系统字体与自定义字体包 |

`home.nix` 导入 `apps/` 和 `editor/`，`darwin.nix` 与 `flake.nix` 接入系统模块。自定义字体包与字体清单都在 `system/fonts.nix`，Ghostty 和 Zed 的字体回退在各自模块中设置。


## 软件来源

| 来源 | 组件 | 规则 |
| --- | --- | --- |
| nixpkgs | Lix、Fresh、Tix、Nix 工具、开发工具、Herdr、Codex、Pi、Mole、终端工具、mpv、Syncplay 和 Anime4K | 使用 `flake.lock` 固定版本 |
| 社区 flake | `pkgs.mvs`、`pkgs.omnidiff`、`pkgs.gascity`、`pkgs.kitesurf`、`pkgs.chrome-devtools-mcp`、`pkgs.zen-browser-unwrapped` | 集中在 `flake.nix` 的 `nixpkgs.overlays` |
| Homebrew cask | Anytype、Blender、Ghostty、iloader、SFM、Shottr、Steam、Tabularis、Tailscale、Zed、Delta | 使用 macOS 应用包 |
| Homebrew formula | `acsandmann/tap/rift`、`mas` | Rift 由 Home Manager 管理 launchd 服务 |
| Mac App Store | AdGuard Mini、Developer、GarageBand、iMovie、Keynote、Numbers、Pages、Quantumult X、Screens 5、Xcode | 由 nix-darwin 的 `masApps` 声明 |
| nix-homebrew | Homebrew 本体及运行环境 | 由 Nix 安装和固定，不把 `pkgs.brew` 当作完整前缀管理器 |

Homebrew 使用默认 API，不把完整 `homebrew-core`/`homebrew-cask` 仓库加入 Flake。第三方 tap 由 Brewfile 管理。Apple Silicon 使用 `/opt/homebrew`，不启用 Intel/Rosetta 前缀。`/opt/homebrew` 保存 Cellar、Caskroom 和 Taps 状态。`homebrew.global.brewfile = true` 让手工 `brew bundle` 使用同一份清单；analytics 由 nix-homebrew 统一关闭。nix-homebrew 提供 Bash、Zsh、Fish 集成，系统 PATH 补充 Homebrew 路径供 Nushell 等入口继承。

外部 nix-darwin 和 Home Manager 模块在 `flake.nix` 导入。nix-darwin 和 Home Manager 共用带 overlays 的 `pkgs`，应用模块直接用 `pkgs` 引用。

Kitesurf 默认连接 Cloudflare Browser Run，可通过 `kitesurf login` 登录。运行 `kitesurf --playground --mode=ansi https://example.com` 可在终端免登录试用。Ghostty 支持图形渲染，可省略 `--mode=ansi`。[Kitesurf 官方文档](https://kitesurf.dev/)

Homebrew 的 `onActivation` 明确设置 `autoUpdate = false`、`upgrade = false`、`cleanup = "none"`，激活不会偷偷更新、升级或删除未声明的软件。移除声明不会自动卸载，先用 `brew bundle cleanup` 查看，再按需加 `--force`；不启用会删除应用数据的 `zap`。cask 的 `auto_updates` 由应用自行处理，不启用全局 greedy。

## 系统与桌面

`darwin.nix` 管理系统默认项。`apps/rift.nix` 声明 Rift 设置，Home Manager 生成 `~/.config/rift/config.toml`，由 launchd 通过 `--config` 加载。Rift 来自 Homebrew 的 `acsandmann/tap/rift`。

| 项目 | 当前设置 |
| --- | --- |
| 布局 | `scrolling` 横向滚动；新空间默认启用 |
| 列宽 | 默认 70%；预设 50% → 70% → 90%；最大 90%；不保留应用原有宽度 |
| 窗口间距 | 水平和垂直均为 8 px |
| 工作区快捷键 | `⌥ 0`–`⌥ 3` 切换工作区，`⌥ ⇧ 0`–`⌥ ⇧ 3` 移动窗口 |
| 动画 | 开启 |
| `⌥ Enter` | 新开 Ghostty 窗口 |
| 服务 | Home Manager 通过 launchd 登录启动，异常退出或崩溃时重启，配置文件变更时重新加载服务 |

应用自身尺寸限制仍然有效。列宽预设尚未绑定快捷键：

| 操作 | 命令 |
| --- | --- |
| 持久修改 | 编辑 `apps/rift.nix`，执行 `sudo darwin-rebuild switch --flake .#MacBook` |
| 循环当前列宽 | `rift-cli execute layout switch-preset-column-width` |
| 打开设置 | `/opt/homebrew/bin/rift-cli settings` |
| 查看布局 | `/opt/homebrew/bin/rift-cli query workspace-layout` |
| 重启服务 | `launchctl kickstart -k gui/501/git.acsandmann.rift`（不要加 `sudo`） |

不要运行 `rift service install`、`rift service restart` 或 `brew services start rift`，以免覆盖 Nix 管理的 plist 或重复启动。服务 PATH 包含 Nix 用户包、系统包和 Homebrew，使用正常进程优先级。首次启动需授予辅助功能权限，并在“桌面与程序坞 → 调度中心”中开启“显示器具有单独的空间”。

## 应用与 GPU

应用配置和运行约定：

- Ghostty、Zed 使用 `package = null`，Home Manager 只管理配置，避免重复安装。
- Ghostty cask 不链接 CLI，`home.sessionPath` 补充其 `Contents/MacOS`；Zed、Blender 的 CLI 由 cask 提供。
- Ghostty、Zed 随系统外观切换：浅色使用 GitHub Dark Dimmed，深色使用 IR Black；Zed 自动安装主题扩展，Fresh 使用 `terminal` 主题跟随 Ghostty 的前景、背景和 ANSI 色板。
- Dock 位于右侧并自动隐藏（延迟 0.5 秒、图标 48 px）；关闭最近空间重排和最近应用显示，保留 Mission Control 与 App Exposé 手势；系统外观按日落/日出自动切换。
- Ghostty 和 Zed 的终端字体回退顺序为 Monaspace Neon Var → Cascadia Code NF → Maple Mono NF → Maple Mono NF CN → Recursive → Sarasa Mono SC → Sarasa Term SC；Terminal.app 没有仓库内的字体声明，继续使用系统 profile。
- Nix 安装 Amstelvar、Roboto Serif、Roboto Flex、Google Sans Flex、Inter、Monaspace、Recursive、Maple Mono、昭源字体、思源字体、Noto Color Emoji、OpenMoji 等字体。
- Ghostty、Zed 和 mpv 在各自的模块中设置 0.8 的背景不透明度。mpv 的设置应用于视频外的空白区域，Ghostty 和 Zed 开启背景模糊。
- 关闭系统“减少透明度”，保留原生玻璃效果；液态玻璃不设置数值强度。
- Fresh 和 Zed 都用 `tix lsp` 提供 Nix 语言服务，保存时运行 `nixfmt`。两款编辑器都配置了 Python 的 ty 与 Ruff、Rust 的 rust-analyzer 和 TOML 的 Tombi。Zed 通过 Nix 扩展的 `nil` 入口运行 Tix，并禁用 `nixd` 入口。
- SSH 服务已启用；WireGuard 工具已安装，但连接参数待配置。
- Git 启用 `rerere`、远程分支引用自动清理（`fetch.prune`）、`zdiff3` 冲突上下文和首次推送自动设置 upstream（`push.autoSetupRemote`）。devenv 启用 Nushell 集成，Nushell 读取 Home Manager 会话变量。bottom 的文字、边框和图表颜色设为 `reset`，跟随终端配色。
- Nix 使用 Lix，启用 `nix-command`、`flakes`、`pipe-operator`、XDG 基础目录、HTTP/2 和 HTTP/3。
- Tabularis 用于数据库浏览和查询，激活时将 `followSystemTheme = true` 合并到 `~/Library/Application Support/tabularis/config.json`。
- Xcode 通过 Mac App Store 安装。
- Nix 每周日 01:15 自动清理 30 天前的旧内容，并按同一时间表优化 store。
- Zen Beta 由 `zen-browser-flake` 和 Home Manager 安装，保留上游应用签名。登录项通过 `~/Applications/Home Manager Apps/` 中的应用入口打开 Zen。企业策略禁用应用内更新和默认浏览器检查、安装 AdGuard AdBlocker、将默认搜索引擎设为 Google，并将页面间距的默认值设为 0。现有 Zen 配置档由浏览器管理。
- Flake 和 Nix daemon 追加 `nix-community.cachix.org` 及其公钥，保留官方 `cache.nixos.org`。不接入只针对 Linux 的 lantian 缓存。

## 终端与开发工具

| 类别 | 当前配置 |
| --- | --- |
| Shell | Bash、Fish、Nushell、Zsh、Ghostty、Starship、devenv（Nushell 集成） |
| 文件与文本 | `broot`、`mcat`、`ast-grep`、`fd`、`ripgrep`、Yazi |
| 网络与 Nix | `resterm`、`sendme`、`zstd`、`wireguard-tools`、`nix-output-monitor`、`nix-tree`、`mvs` |
| 日常工具 | `tealdeer`、`atuin`、`bottom`、`zoxide`、Mole（`mo`） |
| 开发 | Fresh、Zed、`tix`、`nixfmt`、`oxfmt`、`oxlint`、Ruff、ty、rust-analyzer、Tombi、rustup、Bun、uv、gh、OmniDiff、Delta |

Fresh 是 `EDITOR`、`VISUAL`、Git 和 Pi 的默认终端编辑器，输入时自动弹出补全，状态栏分隔符设为 `""`。保存时按语言选择格式化工具，Nix 用 nixfmt、Python 用 Ruff、Rust 用 rustfmt、TOML 用 Tombi，JS、TS 和常见 Web 文件用 Oxfmt。OmniDiff 是 `git difftool` 的默认工具。Tix 使用 nixpkgs 原始包和默认配置。

## mpv

mpv 使用 nixpkgs 的脚本和工具包，设置 `hwdec = "auto"`、`vo = "gpu-next"` 和 `gpu-api = "auto"`，自动选择硬件解码与 GPU 视频输出。当前选择 `uosc + thumbfast`，所以关闭自带 OSC；脚本不自行封装。`mpris` 在当前 nixpkgs 中只支持 Linux，因此 Darwin 不安装。

| 类型 | 包 | 当前状态 |
| --- | --- | --- |
| 跳过赞助商片段 | `mpvScripts.sponsorblock-minimal` | 安装，维护 |
| 片头、回顾、片尾 | `mpvScripts.smartskip` | 安装，维护 |
| 静音跳过与加速 | `mpvScripts.skipsilence` | 安装，维护 |
| 字幕同步 | `mpvScripts.autosubsync-mpv` | 安装，维护 |
| 播放器界面与缩略图 | `mpvScripts.uosc` + `mpvScripts.thumbfast` | 安装，维护 |
| 同步观影 | `pkgs.syncplay` | 安装，维护 |
| 超分着色器 | `pkgs.anime4k` | 安装，维护 |
| 桌面媒体控制 | `mpvScripts.mpris` | 不安装，仅 Linux |
| 片头识别 | `intro-fingerprint`、`TheIntroDB/mpv-script` | 停止维护或无包 |
| 语音转写、字幕翻译、字幕下载 | — | 无包，不封装 |
| 播放历史、手势 | — | 无包，不封装 |
| 超分预设、流媒体预加载、剪辑 | — | 无包，不封装 |
| ModernGlass、`thumbz`、`material-osc` | — | 无包，不封装 |

Anime4K 只提供着色器资源，不会自动改变解码或画质。

## 网络与端口

| 服务 | 监听或用途 |
| --- | --- |
| SSH | nix-darwin 启用 OpenSSH，默认端口 22；是否开放由 macOS 防火墙和远程登录设置决定 |
| WireGuard | 仅安装 `wireguard-tools` CLI，未声明连接 |
| Homebrew / Nix 缓存 | 仅用于下载依赖和应用，不声明本机服务端口 |


Tailscale 通过 `tailscale-app` 安装官方独立版 GUI，由 Home Manager 的 launchd 登录项在用户登录后自动启动。DNS、子网路由和出口节点在 Tailscale 应用内设置。首次使用时从菜单栏登录 tailnet，并在 macOS 中确认 VPN 扩展。

## Agent 与会话工具

| 工具 | 配置与使用 |
| --- | --- |
| Herdr | `apps/herdr.nix` 接入 Codex 的 SessionStart 钩子和 Pi 扩展。默认 shell 是 Nushell，启用 Kitty 图形、窗格历史和 Agent 会话恢复 |
| Kitesurf（Codex） | `programs.codex.settings.mcp_servers.kitesurf` 使用 overlay 提供的 `pkgs.chrome-devtools-mcp` 连接 Cloudflare 的远程浏览器，无需安装本地 Chrome。可在 Codex 内用 `/mcp` 查看 |
| Kitesurf（Pi） | Pi 内置 MCP 客户端。当前锁定的 Home Manager 模块没有 Pi 的 MCP 专用字段。如需手动接入，可在项目的 `.pi/mcp.json` 或用户的 `~/.pi/agent/mcp.json` 中设置 `chrome-devtools-mcp`，并传入 `--wsEndpoint=wss://kitesurf.dev/devtools/browser` |
| Gas City | `apps/development.nix` 安装 `pkgs.gascity`，命令为 `gc`；Herdr 是默认会话后端 |
| Pi | 外部编辑器为 Fresh；通过 Bun 安装声明的 npm 扩展 |
| Delta | 上游 flake 提供 Linux 包。Darwin 用 `zed-delta` cask 安装 `Delta.app` 和 `delta` CLI，登录与协作空间在应用内设置 |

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
| 文档和图片查看 | Darwin 使用系统「预览」；NixOS 使用 Kitab Reader 和 Loupe |
| mvs | Multiverse 提交 `8ffc3e2` 在 Apple Silicon 上构建时缺少 SQLite 链接库（`ld: library not found for -lsqlite3`），暂固定到已验证可用的 `14c5f36`。[上游 issue #35](https://github.com/fzakaria/nixpkgs-multiverse/issues/35) |
| OpenGrep | 目前没有可用的 Darwin Nix 包，暂不安装 |
| all-smi、FluxDown | 暂未在 Darwin 声明 |
| lsr、nvtop、wl-clipboard-rs | 当前锁定的包面向 Linux 或 Wayland，Darwin 使用现有终端和系统工具 |
| Impression、Ventoy、Mission Center | 当前锁定的包支持 Linux，Darwin 使用系统磁盘工具和活动监视器 |
| ddcutil、Mesa/VA-API 工具、AMD/Intel/NVIDIA 工具 | 依赖 Linux 图形栈或硬件接口，Darwin 使用 macOS 原生显示和图形工具 |
| Home Assistant + SMART Sniffer / Scrutiny | 磁盘健康监测目前由 NixOS 的 Scrutiny + InfluxDB 提供 |

- Pi 使用用户自己的登录凭据和模型选择，密钥不写入 Nix；Herdr 扩展由 Nix 管理，不执行 `herdr integration install pi`。
- Pi 使用终端 `system` 主题；Herdr 使用 `terminal` 主题；Gas City CLI 使用宿主终端外观。透明度和模糊由 Ghostty 决定，Agent 工具本身不创建毛玻璃窗口。
- Herdr 保留 `resume_agents_on_restore = true`、`pane_history = true`；退出客户端（`Ctrl+B` 后按 `Q`）仍保留后台进程，可恢复布局、受支持 Agent 对话和屏幕历史，但不是任意进程内存。原生 Agent 恢复优先于屏幕历史重放；Nix 安装不使用 `herdr update --handoff`，版本由 Nix 管理。
- Gas City 的 `GC_SESSION=herdr`、`GC_SUPERVISOR_ENV=GC_SESSION` 由配置声明；首次使用仍需按[官方指南](https://github.com/gastownhall/gascity#get-it-running)设置 Dolt 身份并运行 `gc init`。已有 supervisor 需执行 `gc supervisor install` 同步环境；配置不会自动创建 city 或切换现有进程。
- `GC_SESSION` 优先于各 city 的 `[session].provider`，ACP Agent 仍使用独立 ACP 后端。Gas City 为每个 city 管理专用 Herdr server，提供按 rig/Agent 分组的工作区和标签页；会话事件尚未直接驱动调度器，状态通过周期检查发现，完整流程需按[集成说明](https://github.com/gastownhall/gascity/blob/v1.5.1/docs/reference/herdr-provider.md)验证。
- Delta 的设置由账号同步并保存在加密缓存中，按官方建议使用设置界面；旧 `settings.json` 仅在账号无设置时导入，不通过 Nix 写入未公开字段。目标是浅色使用 `GitHub Dark Dimmed`、深色使用 `IR Black`，但官方未提供导入 Zed 主题扩展或按系统外观配置的接口。Delta 只提供语法高亮，不运行语言服务器、诊断、补全、跳转或保存时格式化；不复制 Zed 的 `theme_overrides`、`lsp`、`languages`、`format_on_save`，需要完整编辑功能时使用 “Open in Zed”。参考：[Delta 设置](https://delta.dev/docs/configuration/settings)、[语言支持](https://delta.dev/docs/agents/language-support)、[Herdr 会话恢复](https://herdr.dev/docs/session-state/)。

Agent 工具的透明度由宿主终端决定。Ghostty 已启用 `background-opacity-cells`，有色单元格也应用 80% 背景不透明度。

## 补丁与兼容处理

本仓库沿用上游源码和应用包。以下是实际用到的打包与配置适配。

| 位置 | 处理 |
| --- | --- |
| nix-homebrew `patchBrew` | 跳过 Homebrew 本体自更新，适配 Nix Ruby/`fiddle` 路径，嵌入版本号并修正 Git revision 缓存识别 |
| nixpkgs Pi | 从同版本 npm 包补充模型目录，整理 workspace 依赖并包装 CLI |
| nixpkgs Herdr | macOS 下将内嵌 libghostty 的 `xcrun`、`ln`、`cp`、`ranlib` 改为 PATH 查找 |
| OmniDiff overlay | 补充构建所需的 pkg-config 和 Oniguruma |
| 本仓库 | Herdr 钩子链接包内脚本；Rift plist、Zed 主题和 Zen 企业策略由模块生成 |

Home Manager 管理 AdGuard Mini、Ghostty、Quantumult X、Shottr、Tailscale 和 Zen 的登录启动。AdGuard Mini、Shottr 和 Tailscale 使用 `open -g` 后台打开。Rift 是独立的常驻服务。Brewfile 当前包含 11 个 cask、2 个 formula 和 10 个 App Store 条目。旧 Homebrew 条目由 `cleanup = "none"` 保留。

## 已知限制

### 激活与菜单栏

- 菜单栏仍隐藏时，执行 `defaults read NSGlobalDomain _HIHideMenuBar`，应为 `0`。若旧状态未刷新，普通用户执行 `killall MenuBarAgent` 和 `killall ControlCenter`，系统会自动重启进程。
- 激活完成后，`~/.config/rift/config.toml` 应链接到 Nix 生成文件；`launchctl print gui/501/git.acsandmann.rift` 应包含 `--config`；`rift-cli query workspace-layout` 应显示 `scrolling`。

### Zen 登录和配置档

- 登录项与手动启动都使用 `~/Applications/Home Manager Apps/Zen Browser (Beta).app`。Spotlight 中选带应用图标的 Zen Browser (Beta)。
- 旧的 Homebrew 安装、Nix store 路径和 Home Manager 应用路径可能各自关联不同的 Zen 配置档。迁移后如果登录状态或书签看不到，在 `about:profiles` 中确认当前档案，将原来使用的档案设为默认，然后用 **⌘Q** 退出并从固定应用入口重新打开。
- Mozilla 账号状态、网站 Cookie 和书签都保存在档案里。重建会更新应用和企业策略，切换到固定入口时仍需选对已有档案。

### Rift 配置未生效

- 若重启后回到 `traditional`，且日志出现 `Another Rift instance is already running`，检查重复登录项和配置路径。旧备份为 `~/.config/rift/config.toml.hm-backup`。
- 自动启动只交给 Home Manager；仅激活用户配置后仍需执行系统 `switch`，同步完整 generation。

### Nix GC 与迁移残留

2026-11-17 清理迁移残留约 2 GB、注销 19 条失效应用登记，并保留最近三个系统 generation。记录和启动项备份位于 `~/Library/Application Support/Darwin Cleanup/`，系统备份位于 `/var/root/Library/Application Support/Darwin Cleanup/`。

若 GC 在旧 `.app` 上报告 `chmod ... Operation not permitted`，检查“隐私与安全性 → 应用管理”权限；该权限不同于“完全磁盘访问权限”。在获授权并重新启动的终端中执行 `sudo nix-store --store local --gc`。不要直接修改或删除 Nix store 中的 `.app`，也不要移除保护属性。

应用设置、项目、笔记、开发 SDK 和现用权限不作为垃圾删除。macOS 权限数据库受保护，不能凭旧路径推断授权无用；避免全局执行 `tccutil reset All`。



- Rift 处于 0.x 阶段，字段和 CLI 可能变化；升级后用 `rift-cli execute config reload` 查看配置错误。Rift 依赖 macOS 私有窗口 API，大版本升级后需重新确认。
- 当前锁定的 nixpkgs 可能尚未包含最新 Darwin 修复；Swift Collections 的 `install_name_tool` 问题属于上游依赖打包问题，不是 mpv 配置问题。更新锁定输入后应重新执行 Flake 检查和系统求值。
- Herdr 已启用 Kitty 图片协议，但 Agent pane 的图片显示仍取决于上游终端识别支持。
- Homebrew 应用版本和账号同步设置不随 Nix 回滚；应用自身更新、权限和登录状态仍需在 macOS 中处理。

## 部署与检查

先确认 `darwin.nix` 中的用户名和主机名，再在仓库目录执行：

```sh
# 检查 Flake（不构建）
nix flake check --no-build

# 求值系统入口
nix eval --raw .#darwinConfigurations.MacBook.system.drvPath

# 构建，不激活
darwin-rebuild build --flake .#MacBook

# 构建并激活
sudo darwin-rebuild switch --flake .#MacBook

# 更新 Nix 输入，再检查和求值
nix flake update

# 更新 Homebrew 应用（新终端中执行）
brew update
brew bundle
brew bundle check --no-upgrade
```

首次安装 Lix 使用官方安装器；之后由 `nix.package = pkgs.lix` 管理。首次激活会由 nix-homebrew 安装 Homebrew；已有手工 Homebrew 时仅在接管阶段临时启用 `autoMigrate`。新增文件需先 `git add`，否则 Git Flake 不会读取。`--no-build` 不能替代系统求值、构建和激活验证。

更新顺序：修改配置 → `nixfmt` 和 `nix flake check --no-build` → 系统入口求值 → `darwin-rebuild build` → 确认无误后 `switch`。Nix 回滚不会回滚 Homebrew 应用。
