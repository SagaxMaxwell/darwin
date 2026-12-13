# 应用与工具

[返回 README](../README.md)

记录本仓库声明的应用、命令行工具及主要服务，以及涉及配置取舍的系统应用。

## 桌面应用与日常工具

| 应用 | 用途 | 配置与取舍 |
| --- | --- | --- |
| Anytype | 管理笔记和个人知识库 | 账户与同步在应用内管理。 |
| Blender | 三维建模、动画和渲染 | — |
| Tabularis | 连接数据库、浏览数据和执行 SQL | Homebrew 安装，Home Manager 在 `~/Library/Application Support/tabularis/config.json` 启用 `followSystemTheme`。该文件中的应用会话状态可能无法跨重启保留。 |
| 预览 | 查看图片和 PDF | macOS 自带。 |
| GarageBand | 录制、编曲和制作音乐 | App Store 应用，手动安装。 |
| iMovie | 剪辑视频和制作影片 | App Store 应用，手动安装。 |
| Keynote | 制作演示文稿 | App Store 应用，手动安装。 |
| Numbers | 编辑电子表格 | App Store 应用，手动安装。 |
| Pages | 编写和排版文档 | App Store 应用，手动安装。 |
| Xcode | 编写、构建与调试 Apple 平台应用 | App Store 应用，手动安装。 |
| iloader | 为 iOS 设备安装 IPA 应用 | [项目文档](https://iloader.app/) |
| Shottr | 截图与标注 | 登录时在后台启动。 |
| Steam | 购买、管理与运行游戏 | — |
| Rift | 管理 macOS 平铺窗口与工作区 | — |
| AdGuard Mini | 过滤 Safari 内容和广告 | App Store 应用，手动安装，登录时在后台启动。 |
| SFM | 运行和管理 sing-box 配置 | 登录时启动。 |
| NetBird | 连接私有组网并管理路由 | 通过 Homebrew 的 NetBird UI cask 安装，CLI 由 `netbirdio/tap/netbird` 提供。 |

## Zen Beta

通过上游 Home Manager 模块安装签名的 Zen Beta。默认浏览器在 macOS 系统设置中选择。

策略禁用应用内更新和默认浏览器检查，将 Google 设为默认搜索引擎，通过 Mozilla Add-ons 自动安装 AdGuard AdBlocker，并阻止安装 uBlock Origin。

Home Manager 管理 `profiles.ini`，默认档和目录均为 `zen-nix`。页面间距由只读的 `user.js` 设为 0，外部链接进入最近使用的工作区。外链路由由上游模块在激活时写入 Zen 自己维护的 `zen-space-routing.jsonlz4`。

应用入口位于 `~/Applications/Home Manager Apps/Zen Browser (Beta).app`。激活前用 **⌘Q** 退出 Zen，现有 `Profiles/zen-nix` 目录会继续使用。Zen 重新启动时恢复上次打开的窗口与标签页。Home Manager 将签名的 Zen 应用复制到这个固定路径，登录项从这里启动 Zen。Ghostty 中的 `codex login` 直接通过系统的 HTTPS 处理器打开认证页。首次运行交互式 `codex` 时，登录向导还提供设备代码和 API 密钥等入口。

## mpv 与媒体播放

mpv 用于播放本地和网络视频。使用 `hwdec = "auto"`、`vo = "gpu-next"`、`gpu-api = "auto"`，视频外背景不透明度为 0.8。关闭内置 OSC，由 Material OSC 提供播放界面。

| 功能 | 软件包 |
| --- | --- |
| 界面与缩略图 | Material OSC、`thumbfast` |
| 跳过赞助片段 | Material OSC 内置 SponsorBlock，自动跳过 YouTube 赞助片段 |
| 片头、回顾与片尾 | JumpSkip |
| 静音跳过与加速 | mpv-skipsilence（`pkgs.mpvScripts.skipsilence`） |
| 字幕同步 | LAPSE 命令行，对齐字幕并校正帧率漂移和剪辑差异 |
| 同步观影 | `syncplay` |
| 超分着色器 | ArtCNN C4F16 |

JumpSkip 按章节和在线时间戳跳过片头、回顾与片尾。切换后重启 mpv，必要时检查 `mpv/scripts/jumpskip.lua` 是否已部署到 XDG 配置目录。用 `mpv --profile=artcnn 文件` 启用 ArtCNN。

Material OSC 使用官方 Flake，通过 `programs.mpv.scripts` 加载。fswatch 为 Material OSC 提供配置热重载。JumpSkip 和 ArtCNN 使用 Flake 锁定的上游原文件。

运行 `lapse video.mkv subtitle.srt` 对齐字幕，原字幕默认备份为 `.bak`。

macOS 上的 mpv 使用 Material OSC 和 `thumbfast` 提供界面和缩略图。

## 终端与开发工具

Ghostty 默认打开 Nushell。Ghostty 与 Zed 使用浅色 GitHub Dark Dimmed、深色 IR Black，背景不透明度为 0.8，开启背景模糊。Fresh 的 `terminal` 主题跟随终端前景、背景和 ANSI 色板。

Ghostty 和 Zed 各自声明终端字体回退顺序，当前均为 Monaspace Neon Var → Cascadia Code NF → Maple Mono NF → Maple Mono NF CN → Recursive → Sarasa Mono SC → Sarasa Term SC。Ghostty 和 Zed 从 Homebrew 安装，Home Manager 通过 `package = null` 接管配置。Ghostty 的 CLI 路径由 `home.sessionPath` 补充。

| 工具 | 用途 |
| --- | --- |
| Ghostty | 终端模拟器 |
| Nushell | 使用结构化数据和管道的 Shell |
| Bash | 执行 Shell 脚本与交互命令 |
| Starship | 渲染跨 Shell 提示符 |
| devenv | 声明并进入开发环境 |
| Atuin | 检索与管理 Shell 历史 |
| bottom | 在终端查看系统资源与进程 |
| zoxide | 按访问历史快速切换目录 |
| tealdeer | 在终端查看命令用法示例 |
| broot | 浏览和检索目录树 |
| mcat | 在终端预览文件 |
| ast-grep | 按语法树搜索和重写代码 |
| fd | 搜索文件和目录 |
| ripgrep | 搜索文件内容 |
| Yazi | 在终端浏览和管理文件 |
| curl | 发起 HTTP 请求，供 JumpSkip 查询时间戳 |
| resterm | 在终端构造和测试 HTTP 请求 |
| sendme | 通过点对点连接传输文件 |
| zstd | 压缩和解压数据 |
| nix-output-monitor | 显示 Nix 构建进度 |
| nix-tree | 浏览 Nix 闭包依赖和大小 |
| mvs | 查找和选取 nixpkgs 中的历史软件包版本 |
| Git | 管理版本历史和代码变更 |
| gh | 在终端操作 GitHub |
| OmniDiff | 按内容比较文件并提供 Git diff 视图 |
| Rustup | 安装和切换 Rust 工具链 |
| Bun | 运行 JavaScript 和管理 npm 依赖 |
| uv | 管理 Python 项目、虚拟环境和包 |
| Oxlint | 检查 JavaScript 和 TypeScript 代码 |
| Oxfmt | 格式化 JavaScript、TypeScript 和受支持的配置文件 |
| Ruff | 检查并格式化 Python |
| ty | 检查 Python 类型并提供语言服务 |
| nixfmt | 格式化 Nix 代码 |
| Fresh | 在终端编辑代码和文本 |
| Zed | 在图形界面编辑代码并使用语言服务 |
| Tix | 提供 Nix 语言服务 |
| VS Code JSON Language Server | 校验 JSON、JSONC 及其 schema |
| rust-analyzer | 提供 Rust 语言服务 |
| rustfmt | 格式化 Rust 代码 |
| Tombi | 校验、补全和格式化 TOML |
| Fish | 提供交互式 Shell 与命令补全 |
| Zsh | 执行 Shell 命令与脚本 |
| CleanSys | 扫描并按需清理缓存和构建产物 |

### Fresh 与 Zed

Fresh 是 `EDITOR`、`VISUAL`、Git 和 Pi 使用的终端编辑器。启用输入补全、系统剪贴板、相对行号、软换行、行内诊断和内联提示，状态栏分隔符设为 `""`。

| 语言 | 语言服务 | 保存时格式化 |
| --- | --- | --- |
| Nix | `tix lsp`，Zed 通过 `nil` 入口调用并禁用 `nixd` | `nixfmt` |
| JSON、JSONC | Fresh 自动启动 VS Code JSON Language Server，启用语法和 schema 校验 | Fresh 使用 Oxfmt |
| Python | ty、Ruff | Ruff |
| Rust | rust-analyzer | Fresh 使用 rustfmt |
| TOML | Tombi | Tombi |
| JS、TS 和 Web 文件 | Zed 的 JS、JSX、TS、TSX 使用 Oxc 扩展 | Oxfmt，具体文件类型见 [Fresh](../editor/fresh.nix) 和 [Zed](../editor/zed.nix) |

Tix 使用 nixpkgs 原始包和默认配置。OmniDiff 是 `git difftool` 的默认工具。Git 启用 `rerere`、`fetch.prune`、`zdiff3` 和 `push.autoSetupRemote`。

Home Manager 安装 `gh`，由 `programs.gh.gitCredentialHelper` 为 GitHub 和 Gist 的 HTTPS 连接配置凭据助手。首次登录运行 `gh auth login`。若提示是否由 `gh` 配置 Git，选择跳过。 [Git 模块](../apps/git.nix)

## AI 与会话工具

| 工具 | 配置与使用 |
| --- | --- |
| Herdr | nixpkgs 提供桌面应用 `herdr-app`、会话运行时 `hc` 和 TUI `herdr`。TUI 使用 `terminal` 主题，桌面应用使用自身默认外观，TUI 和 `hc` 均使用 Nushell。iOS 可经 SSH 接入 `herdr-core`。 |
| Codex | 编程 Agent。Home Manager 生成配置并启用 Herdr 会话钩子。 |
| Claude Code | 编程 Agent。Home Manager 启用 `claude-code` 并同步 MCP 配置。账号凭据由用户管理。 |
| Pi | 可扩展的终端编程 Agent。使用 `system` 主题，默认为 OpenRouter 的 `openrouter/free`，通过 Bun 安装声明的 npm 扩展。账号凭据由用户管理。 |
| Chrome DevTools MCP | 将浏览器调试接口提供给 Agent。当前用作 Kitesurf 桥接器。 |
| Kitesurf | 为 Agent 提供浏览器自动化。Codex、Claude Code 和 Pi 共用 Home Manager 声明的 MCP 服务，Pi 由 MCP Adapter 读取 `~/.config/mcp/mcp.json`。 |
| Gas City | 编排和管理多个 Agent。`gc` 默认使用 Herdr 作为会话后端。 |
| Delta | 提供代码审阅和 Agent 协作工作台。`zed-delta` cask 提供 `Delta.app` 和 `delta` CLI。登录、协作空间和设置由应用管理。 |

Herdr 开启 Agent 恢复、pane 历史和 Kitty 图片协议。退出客户端（`Ctrl+B` 后按 `Q`）保留后台进程，可恢复布局、受支持的 Agent 会话和屏幕历史。图片显示取决于 Agent 的终端识别。版本由 Nix 管理。[Herdr 会话恢复](https://herdr.dev/docs/session-state/)

Gas City 通过 `GC_SESSION=herdr` 选择默认会话后端，`GC_SUPERVISOR_ENV=GC_SESSION` 将该值传给 supervisor。

首次使用先设置 Dolt 身份并运行 `gc init`。已有 supervisor 可用 `gc supervisor install` 同步环境。ACP Agent 使用自己的后端。[Gas City 指南](https://github.com/gastownhall/gascity#get-it-running) · [Herdr 集成](https://github.com/gastownhall/gascity/blob/v1.5.1/docs/reference/herdr-provider.md)

Delta 的设置随账号同步，浅色与深色主题通过应用设置管理。需要 Zed 的语言服务或保存格式化时，可用 Delta 的 **Open in Zed**。[Delta 设置](https://delta.dev/docs/configuration/settings) · [语言支持](https://delta.dev/docs/agents/language-support)

### Pi 扩展

| 扩展 | 用途 |
| --- | --- |
| `billion-context` | 长会话上下文管理 |
| `pi-observational-memory` | 将会话内容整理为可延续的记忆 |
| `pi-lens` | 提供语言服务、诊断和代码反馈 |
| `pi-subagents@0.90.0` | 调用子 Agent，配置位于 `~/.pi/agent/pi-subagents/config.json`。[nicobailon/pi-subagents](https://github.com/nicobailon/pi-subagents) |
| `pi-web-access@0.48.0` | 搜索和获取网页资料。[nicobailon/pi-web-access](https://github.com/nicobailon/pi-web-access) |
| `@juicesharp/rpiv-todo` | 管理会话待办 |
| `pi-mcp-adapter` | 加载 MCP 服务并提供 `/mcp-adapter` |
| `@narumitw/pi-starship` | 使用 Starship 渲染 Pi 状态栏 |
| `pi-agent-browser-native` | 使用 `agent-browser` 操作独立浏览器会话，配置位于 `~/.pi/config/pi-agent-browser-native/config.json` |
| `pi-control-surfbird-for-kitesurf` | 使用 Kitesurf 的 Surfbird 浏览器会话，配置位于 `~/.pi/agent/surfbird.json` |

[Pi 模块](../apps/pi.nix)声明扩展清单和核心设置。可用 `pi list` 查看启用及固定版本的包，仓库来源可在 `~/.pi/agent/npm/node_modules/pi-subagents/package.json` 的 `repository` 核对。扩展各自读取上游支持的配置文件。Pi Starship 的覆盖文件是 `~/.pi/agent/pi-starship.toml`。CometAPI 模型目录由用户维护在 `~/.pi/agent/models.json`，凭据由 Pi 的登录流程管理。支持推理的模型逐项声明 `reasoning: true`，Pi 默认从 `medium` 开始。 [Pi 模型配置](https://docs.pi.dev/latest/models)

## 系统与网络工具

| 工具 | 用途 |
| --- | --- |
| OpenSSH | 提供 SSH 远程登录 |
| Homebrew、nix-homebrew | 分别管理 macOS 软件及其声明式安装环境 |
| Lix、Home Manager | 分别管理 Nix 软件环境和用户配置 |

## 软件取舍

| 项目 | 取舍 |
| --- | --- |
| Hyperjump JSON Language Server | 当前锁定的 nixpkgs 暂无可用包，暂用 VS Code JSON Language Server |
| Hickory DNS | 虽有包，但接入代理 TUN/DNS 需要额外适配；macOS 继续使用系统网络栈和现有代理工具 |
| Meta oomd / MetaOOM | Linux 服务，macOS 不适用；内存管理由 macOS 负责 |
| Cassotis、Rime 万象及独立语法模型 | Fcitx/Rime 只在 NixOS 配置，macOS 使用系统输入法 |
| Spacedrive 2.x | 当前版本和索引兼容性不足；macOS 使用 Homebrew 文件管理器或 Finder |
| Ringboard | Wayland 剪贴板服务，macOS 不适用；系统剪贴板由 macOS 管理 |
| mimalloc、LLVM libc | 不做全局 libc 或分配器替换，避免破坏应用运行时 |
| mdevd、替换 journald、替换 systemd | macOS 不使用这些 Linux 系统服务；保留 Darwin 原生 launchd 和日志机制 |
| OpenGrep | 目前没有可用的 Darwin Nix 包，暂不安装 |
| lsr、nvtop、wl-clipboard-rs | 当前锁定的包面向 Linux 或 Wayland，Darwin 使用现有终端和系统工具 |
| Impression、Ventoy、Mission Center | 当前锁定的包支持 Linux，Darwin 使用系统磁盘工具和活动监视器 |
| ddcutil、Mesa/VA-API 工具、AMD/Intel/NVIDIA 工具 | 依赖 Linux 图形栈或硬件接口，Darwin 使用 macOS 原生显示和图形工具 |
