# 应用与工具

[返回 README](../README.md)

应用由 [Home Manager](../home.nix)、[nix-darwin](../darwin.nix) 和
[Homebrew](../system/homebrew.nix)
声明。[软件取舍](#软件取舍)记录待评估的工具和平台限制。

## 桌面应用与日常工具

  | 应用                | 用途                           | 配置与取舍                                                                                                 |
  | ---                 | ---                            | ---                                                                                                        |
  | Anytype             | 管理笔记和个人知识库           | 账户与同步在应用内管理。                                                                                   |
  | Blender             | 三维建模、动画和渲染           | —                                                                                                          |
  | Tabularis           | 连接数据库、浏览数据和执行 SQL | Nixpkgs 包的构建依赖下载失败，暂用 Homebrew。Home Manager 将系统主题偏好合并到可写配置，应用自行保存会话。 |
  | Epic Games Launcher | 管理 Epic 游戏                 | 通过 Homebrew 安装。                                                                                       |
  | iloader             | 为 iOS 设备安装 IPA 应用       | [项目文档](https://iloader.app/)                                                                           |
  | Shottr              | 截图与标注                     | 登录时在后台启动。                                                                                         |
  | Steam               | 购买、管理与运行游戏           | —                                                                                                          |
  | Rift                | 管理 macOS 平铺窗口与工作区    | —                                                                                                          |
  | AdGuard Mini        | 过滤 Safari 内容和广告         | App Store 应用，手动安装，登录时在后台启动。                                                               |
  | SFM                 | 运行和管理 sing-box 配置       | 登录时启动。                                                                                               |
  | NetBird             | 连接私有组网并管理路由         | 通过 Homebrew 的 NetBird UI cask 安装，CLI 由 `netbirdio/tap/netbird` 提供。                               |
  | Kitab Reader        | 阅读 PDF、电子书、DjVu 和漫画  | 通过官方 Homebrew cask 安装。                                                                              |
  | HyperColor          | 管理 RGB 灯光和效果            | 通过官方 Homebrew 桌面 cask 安装。                                                                         |

## Zen Beta

通过上游 Home Manager 模块安装签名的 Zen Beta。默认浏览器在 macOS
系统设置中选择。

策略禁用应用内更新和默认浏览器检查，将 Google 设为默认搜索引擎，通过 Mozilla
Add-ons 自动安装 AdGuard AdBlocker，并阻止安装 uBlock Origin。

Home Manager 管理 `profiles.ini`，默认档和目录均为 `zen-nix`。页面间距由只读的
`user.js` 设为 0，外部链接进入最近使用的工作区。外链路由由上游模块在激活时写入
Zen 自己维护的 `zen-space-routing.jsonlz4`。

应用入口位于 `~/Applications/Home Manager Apps/Zen Browser (Beta).app`。激活前用
**⌘Q** 退出 Zen，现有 `Profiles/zen-nix` 目录会继续使用。Zen
重新启动时恢复上次打开的窗口与标签页。Home Manager 将签名的 Zen
应用复制到这个固定路径，登录项从这里启动 Zen。

## mpv 与媒体播放

mpv 用于播放本地和网络视频。使用
`hwdec = "auto"`、`vo = "gpu-next"`、`gpu-api = "auto"`，视频外背景不透明度为
0.8。关闭内置 OSC，由 Material OSC 提供播放界面。

  | 功能             | 软件包                                                    |
  | ---              | ---                                                       |
  | 界面与缩略图     | Material OSC、`thumbfast`                                 |
  | 跳过赞助片段     | Material OSC 内置 SponsorBlock，自动跳过 YouTube 赞助片段 |
  | 片头、回顾与片尾 | JumpSkip                                                  |
  | 静音跳过与加速   | mpv-skipsilence（`pkgs.mpvScripts.skipsilence`）          |
  | 同步观影         | `syncplay`                                                |
  | 超分着色器       | ArtCNN C4F16                                              |

JumpSkip 按章节和在线时间戳跳过片头、回顾与片尾。切换后重启 mpv，必要时检查
`mpv/scripts/jumpskip.lua` 是否已部署到 XDG 配置目录。用
`mpv --profile=artcnn 文件` 启用 ArtCNN。

Material OSC 使用官方 Flake，通过 `programs.mpv.scripts` 加载。fswatch 为
Material OSC 提供配置热重载。JumpSkip 和 ArtCNN 使用 Flake 锁定的上游原文件。
JumpSkip 通过 mpv 的运行时依赖调用 curl 查询时间戳。

## 终端与开发工具

Ghostty 和 Zed 的内置终端默认使用 Nushell。Ghostty 与 Zed 使用浅色 GitHub Dark
Dimmed、深色 IR Black，背景不透明度为 0.8，开启背景模糊。Fresh 的 `terminal`
主题跟随终端前景、背景和 ANSI 色板。

Ghostty 和 Zed 各自声明终端字体回退顺序，当前均为 Monaspace Neon Var → Cascadia
Code NF → Maple Mono NF → Maple Mono NF CN → Recursive → Sarasa Mono SC → Sarasa
Term SC。Ghostty 和 Zed 从 Homebrew 安装，Home Manager 通过 `package = null`
接管配置。Ghostty 的 CLI 路径由 `home.sessionPath` 补充。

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
  | zmx | 分离、恢复和保留终端会话 |
  | Hunk | 在终端或浏览器中审查改动，保留独立的 Git Diff 审查入口 |
  | Gitlogue | 在终端动画回放 Git 提交 |
  | rgx | 在终端交互测试正则表达式 |
  | OxSSH | SSH 客户端，可使用现有 OpenSSH 服务 |
  | DNSGlobe | 在终端观察 DNS 记录在各地解析器的传播 |
  | tealdeer | 在终端查看命令用法示例 |
  | broot | 浏览和检索目录树 |
  | mcat | 在终端预览文件 |
  | ast-grep | 按语法树搜索和重写代码 |
  | fd | 搜索文件和目录 |
  | ripgrep | 搜索文件内容 |
  | Yazi | 在终端浏览和管理文件 |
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
  | Mitos | 默认终端编辑器，命令为 `ms` |
  | Zed | 在图形界面编辑代码并使用语言服务 |
  | Tix | 提供 Nix 语言服务 |
  | VS Code JSON Language Server | 校验 JSON、JSONC 及其 schema |
  | rust-analyzer | 提供 Rust 语言服务 |
  | rustfmt | 格式化 Rust 代码 |
  | Tombi | 校验、补全和格式化 TOML |
  | Fish | 提供交互式 Shell 与命令补全 |
  | Zsh | 执行 Shell 命令与脚本 |
  | CleanSys | 用 `cleansys scan` 预览缓存和构建产物，按需清理。 |

zmx、Hunk、Gitlogue 和 rgx 使用 Nixpkgs 的包。OxSSH 和 DNSGlobe 来自上游 Flake。

### Mitos、Fresh 与 Zed

`EDITOR` 和 `VISUAL` 都设为 `ms`，供 Claude Code 和 Codex
的终端外部编辑功能使用。Git 和 Pi 直接调用 Mitos。Mitos 使用 `base16_terminal`
跟随终端配色，手动保存时运行配置的格式化与 LSP 代码动作。Fresh
启用输入补全、系统剪贴板、相对行号、软换行、行内诊断和内联提示，状态栏分隔符设为
`""`。

  | 语言                  | 语言服务                                                                    | 保存时格式化                                                         |
  | ---                   | ---                                                                         | ---                                                                  |
  | Nix                   | `tix lsp`，Zed 通过 `nil` 入口调用并禁用 `nixd`                             | `nixfmt`                                                             |
  | JSON、JSONC           | VS Code JSON Language Server                                                | Mitos 和 Zed 使用 Prettier，Fresh 使用 Oxfmt                         |
  | Python                | ty、Ruff                                                                    | Ruff                                                                 |
  | Rust                  | rust-analyzer                                                               | Mitos 和 Zed 通过 rust-analyzer 调用 rustfmt，Fresh 直接调用 rustfmt |
  | TOML                  | Tombi                                                                       | Tombi                                                                |
  | JS、JSX、TS、TSX      | vtsls 和 Oxlint。Mitos 手动保存时应用 Oxlint 安全修复，Zed 保存时也整理导入 | Oxfmt                                                                |
  | Markdown              | Fresh、Zed 和 Mitos 使用 `panache lsp`                                      | Panache                                                              |
  | HTML、CSS、SCSS、YAML | 沿用对应编辑器的语言支持                                                    | Mitos 使用 Prettier，Fresh 使用 Oxfmt                                |

各编辑器的语言覆盖见 [Mitos](../editor/mitos.nix)、[Fresh](../editor/fresh.nix)
和 [Zed](../editor/zed.nix)。

Git 通过 OmniDiff 执行 `git difftool`。Git 启用
`rerere`、`fetch.prune`、`zdiff3` 和 `push.autoSetupRemote`。

Home Manager 安装 `gh`，由 `programs.gh.gitCredentialHelper` 为 GitHub 和 Gist
的 HTTPS 连接配置凭据助手。首次登录运行 `gh auth login`。若提示是否由 `gh` 配置
Git，选择跳过。[Git 模块](../apps/git.nix)

## AI 与会话工具

  | 工具                | 配置与使用                                                                                                                                                |
  | ---                 | ---                                                                                                                                                       |
  | Herdr               | 安装桌面端、TUI 和会话运行时 `herdr-core`（`hc`）。TUI 使用 `terminal` 主题，TUI 与运行时均使用 Nushell。                                                 |
  | Codex               | 编程 Agent。Home Manager 生成配置并启用 Herdr 会话钩子。                                                                                                  |
  | Claude Code         | 编程 Agent。Home Manager 启用 `claude-code` 并同步 MCP 配置。账号凭据由用户管理。                                                                         |
  | Antigravity CLI     | Google 的终端编程 Agent。首次运行 `agy` 按提示登录，`Ctrl+G` 调出 Mitos。 [CLI 设置](https://antigravity.google/docs/cli/using/)                          |
  | Pi                  | 可扩展的终端编程 Agent。使用 `system` 主题，默认为 OpenRouter 的 `openrouter/free`，通过 Bun 安装声明的 npm 扩展。账号凭据由用户管理。                    |
  | Chrome DevTools MCP | 将浏览器调试接口提供给 Agent。当前用作 Kitesurf 桥接器。                                                                                                  |
  | Kitesurf            | 为 Agent 提供浏览器自动化。Codex、Claude Code、Antigravity CLI 和 Pi 共用 Home Manager 声明的 MCP 服务，Pi 由 MCP Adapter 读取 `~/.config/mcp/mcp.json`。 |
  | Gas City            | 编排和管理多个 Agent。`gc` 默认使用 Herdr 作为会话后端。                                                                                                  |
  | Delta               | 提供代码审阅和 Agent 协作工作台。`zed-delta` cask 提供 `Delta.app` 和 `delta` CLI。登录、协作空间和设置由应用管理。                                       |

Ghostty 中的 `codex login` 通过系统的 HTTPS 处理器打开认证页。首次运行交互式
`codex` 时，登录向导也提供设备代码和 API 密钥入口。

Herdr 开启 Agent 恢复、pane 历史和 Kitty 图片协议。退出客户端（`Ctrl+B` 后按
`Q`）保留后台进程。Herdr 服务重启后按已保存的会话引用接续对话，也可回放 pane 的
屏幕历史。图片显示取决于 Agent 的终端识别。[Herdr
会话恢复](https://herdr.dev/docs/session-state/)

Home Manager 随 Herdr 安装 Codex 和 Claude Code 的会话钩子、Pi 的扩展，并把
Antigravity CLI 的 `PreInvocation` 钩子合并到全局
`hooks.json`，保留其他命名钩子。 切换配置后在 Herdr pane 里重新打开
Agent。Antigravity CLI 需发送第一条提示， Herdr 才会记录对话 ID。可在 `agy` 中用
`/hooks` 查看已加载的钩子。 [Herdr
集成文档](https://herdr.dev/tui/docs/integrations/)

Gas City 通过 `GC_SESSION=herdr`
选择默认会话后端，`GC_SUPERVISOR_ENV=GC_SESSION` 将该值传给 supervisor。

首次使用先设置 Dolt 身份并运行 `gc init`。已有 supervisor 可用
`gc supervisor install` 同步环境。ACP Agent 使用自己的后端。[Gas City
指南](https://github.com/gastownhall/gascity#get-it-running) · [Herdr
集成](https://github.com/gastownhall/gascity/blob/v1.5.1/docs/reference/herdr-provider.md)

Delta 的设置随账号同步，浅色与深色主题通过应用设置管理。需要 Zed
的语言服务或保存格式化时，可用 Delta 的 **Open in Zed**。[Delta
设置](https://delta.dev/docs/configuration/settings) ·
[语言支持](https://delta.dev/docs/agents/language-support)

### Agent 工具

执行[系统切换](maintenance.md#后续构建)时，Home Manager 会注册用户级 skills 和
MCP 服务。 在新电脑上完成切换后，新会话即可读取这些配置。

[Skills 模块](../apps/agent-skills.nix) 由 `flake.lock` 固定来源，并为
Codex、Claude Code、 Antigravity CLI 和 Pi 链接 skills。清单包含 kusold、Agent
Browser、Compound Engineering、iuliandita 和 Anthropic `plugin-dev`。

[MCP 模块](../apps/agent-mcp.nix) 通过 `programs.mcp.servers` 声明
Nia、MCP-NixOS、 Parallel 和 GitHub MCP Server。Nia 与 GitHub
分别从客户端启动环境读取 `NIA_API_KEY` 和 `GITHUB_MCP_TOKEN`。Parallel
可以匿名连接。

### Pi 扩展

  | 扩展                               | 用途                                                                                                                                 |
  | ---                                | ---                                                                                                                                  |
  | `billion-context`                  | 长会话上下文管理                                                                                                                     |
  | `pi-observational-memory`          | 将会话内容整理为可延续的记忆                                                                                                         |
  | `pi-lens`                          | 提供语言服务、诊断和代码反馈                                                                                                         |
  | `pi-subagents@0.90.0`              | 调用子 Agent，配置位于 `~/.pi/agent/pi-subagents/config.json`。[nicobailon/pi-subagents](https://github.com/nicobailon/pi-subagents) |
  | `pi-web-access@0.48.0`             | 搜索和获取网页资料。[nicobailon/pi-web-access](https://github.com/nicobailon/pi-web-access)                                          |
  | `@juicesharp/rpiv-todo`            | 管理会话待办                                                                                                                         |
  | `pi-mcp-adapter`                   | 加载 MCP 服务并提供 `/mcp-adapter`                                                                                                   |
  | `@narumitw/pi-starship`            | 使用 Starship 渲染 Pi 状态栏                                                                                                         |
  | `pi-agent-browser-native`          | 使用 `agent-browser` 操作独立浏览器会话，配置位于 `~/.pi/config/pi-agent-browser-native/config.json`                                 |
  | `pi-control-surfbird-for-kitesurf` | 使用 Kitesurf 的 Surfbird 浏览器会话，配置位于 `~/.pi/agent/surfbird.json`                                                           |

[Pi 模块](../apps/pi.nix)声明扩展清单和核心设置。可用 `pi list`
查看启用及固定版本的包，仓库来源可在
`~/.pi/agent/npm/node_modules/pi-subagents/package.json` 的 `repository`
核对。扩展各自读取独立配置。激活时把仓库的信任声明合并到 Pi 的
`trust.json`，保留用户已有的其他条目。Pi Starship 的覆盖文件是
`~/.pi/agent/pi-starship.toml`。CometAPI 模型目录由用户维护在
`~/.pi/agent/models.json`，凭据由 Pi 的登录流程管理。支持推理的模型逐项声明
`reasoning: true`，Pi 默认从 `medium` 开始。[Pi
模型配置](https://docs.pi.dev/latest/models)

## 系统与网络工具

  | 工具 | 用途 |
  | --- | --- |
  | OpenSSH | 提供 SSH 远程登录 |
  | Podman | 用 Linux 虚拟机运行容器，机器由 `podman machine` 管理 |
  | BuildKit | 用 `buildctl` 连接 Linux 虚拟机或远端的 `buildkitd` |
  | Bitwarden CLI | 用 `bw` 在终端访问 Bitwarden 密码库 |
  | InfluxDB 2 | 手动运行时监听 `127.0.0.1:8086` |
  | Chrony | 提供 `chronyc` 和 `chronyd` 命令，系统校时由 macOS 管理 |
  | nvtop | 查看 Apple GPU 的负载和进程 |
  | Homebrew、nix-homebrew | 分别管理 macOS 软件及其声明式安装环境 |
  | Determinate Nix、Home Manager | 分别管理 Nix 软件环境和用户配置 |

## 软件取舍

  | 项目                           | 取舍                                                                                                                                                                                                                                                                                     |
  | ---                            | ---                                                                                                                                                                                                                                                                                      |
  | Ki / Helix 编辑范式            | 编辑上更偏好 Ki 的范式。由于支持 Ki 模式的应用很少，Zed 和 Nushell 统一使用各自内置的 Helix 模式。                                                                                                                                                                                       |
  | OMG                            | 目前没有 nixpkgs 包，也没有可用的 Flake，暂时使用 rustup。                                                                                                                                                                                                                               |
  | d4s                            | Docker 和 Compose 的终端管理器。当前未找到可用的 Nixpkgs 包或 Flake，暂不安装。[上游](https://github.com/jr-k/d4s)                                                                                                                                                                       |
  | fsend                          | 点对点文件传输。当前未找到可用的 Nixpkgs 包或 Flake，暂不安装。[上游](https://github.com/polius/fsend)                                                                                                                                                                                   |
  | Wakezilla                      | Wake-on-LAN 工具。当前未找到可用的 Nixpkgs 包或 Flake，暂不安装。包可用后只安装工具。[上游](https://github.com/guibeira/wakezilla)                                                                                                                                                       |
  | Markraft                       | 轻量 Markdown 便签，仅支持 macOS。当前未找到可用的 Nixpkgs 包或 Flake，暂不安装。[官网](https://markraft.app/)                                                                                                                                                                           |
  | LAPSE                          | 上游未提供 Flake，锁定的 Nixpkgs 未收录，暂不安装。[上游](https://github.com/Schwponaco-org/lapse)                                                                                                                                                                                       |
  | OpenGrep                       | 锁定的 Nixpkgs 未收录。官方 `v2.2.0` Flake 在 Apple Silicon 上求值失败。OPAM 引用了未固定提交的 Git 依赖，且锁定的 OPAM 源缺少所需的 `ocaml-base-compiler.5.5.1`，使用 `--impure` 仍无法完成依赖解算。暂不安装。[官方 Flake](https://github.com/opengrep/opengrep/blob/v2.2.0/flake.nix) |
  | Sidelight                      | 目前没有可用的 Flake，暂不安装。                                                                                                                                                                                                                                                         |
  | nix-grpc-store / Tribuchet     | nix-grpc-store 是对现有 Nix 架构的现代化升级。Tribuchet 探索下一代构建架构，当前选用。Mac 仅安装命令行工具，hub 和 worker 服务均关闭。                                                                                                                                                   |
  | Snix / Determinate Nix         | 使用 Determinate Nix 管理 Nix CLI 和 daemon。Snix 仍在开发，暂不能接管 Flake 构建、系统切换和 daemon。 [Snix 项目状态](https://snix.dev/about/)                                                                                                                                          |
  | Hyperjump JSON Language Server | 当前锁定的 nixpkgs 暂无可用包，暂用 VS Code JSON Language Server                                                                                                                                                                                                                         |
  | Hickory DNS                    | 虽有包，但接入代理 TUN/DNS 需要额外适配；macOS 继续使用系统网络栈和现有代理工具                                                                                                                                                                                                          |
  | Spacedrive 2.x                 | 当前用系统 Finder，待验证 2.x 的目录浏览和索引                                                                                                                                                                                                                                           |
  | mimalloc、LLVM libc            | 不做全局 libc 或分配器替换，避免破坏应用运行时                                                                                                                                                                                                                                           |

### Darwin 与 NixOS

  | 项目                                                        | 取舍                                                                                                                                                                                                                                                                                                                                                                                        |
  | ---                                                         | ---                                                                                                                                                                                                                                                                                                                                                                                         |
  | Open PDF Studio                                             | 官方 Flake 仅提供 `x86_64-linux` 包，锁定的 Nixpkgs 未收录，Darwin 暂不安装。[官方 Flake](https://github.com/OpenAEC-Foundation/open-pdf-studio/blob/main/flake.nix)                                                                                                                                                                                                                        |
  | Vibex                                                       | 官方 Flake 提供 `x86_64-linux` 和 `aarch64-linux` 包，锁定的 Nixpkgs 未收录，Darwin 暂不安装。[官方 Flake](https://github.com/vibex-ai/vibex/blob/main/flake.nix)                                                                                                                                                                                                                           |
  | ibisOffice、Flectar Mail                                    | 有 macOS 发行包，当前锁定的 Nixpkgs 未收录，未确认可用的 Darwin Flake，暂不纳入配置。[ibisOffice](https://ibisjp.github.io/ibis-office/) · [Flectar Mail](https://github.com/flectar/mail/releases)                                                                                                                                                                                         |
  | Loupe                                                       | Nixpkgs 声明了 Darwin 平台，当前锁定版本在 Apple Silicon 上无法求值。继续使用预览。[Loupe](https://apps.gnome.org/Loupe/)                                                                                                                                                                                                                                                                   |
  | Luciole                                                     | 依赖 Wayland 和 xdg-desktop-portal，Darwin 使用访达和原生文件选择器。[Luciole](https://github.com/noctalia-dev/luciole)                                                                                                                                                                                                                                                                     |
  | Mission Center                                              | 面向 Linux 的系统资源监控工具，Darwin 使用活动监视器。[Mission Center](https://missioncenter.io/)                                                                                                                                                                                                                                                                                           |
  | Umbriel、Noctalia、Noctalia Greeter                         | 依赖 Wayland 会话及 Linux 的图形登录机制。Darwin 使用系统登录窗口和 Rift。[Noctalia 桌面组件](https://noctalia.dev/)                                                                                                                                                                                                                                                                        |
  | Ringboard、wl-clipboard-rs、libinput                        | 当前配置分别用于 Linux 剪贴板历史、Wayland 剪贴板和 Linux 输入设备。Darwin 使用系统输入栈和 `pbcopy`、`pbpaste`。[Ringboard](https://github.com/SUPERCILEX/clipboard-history)                                                                                                                                                                                                               |
  | Fcitx5、Rime Ice、Cassotis、Rime 万象及独立语法模型         | NixOS 的 Fcitx5 配置依赖 Linux 输入法框架。macOS 有独立的 Fcitx5 端，也可通过鼠须管使用 Rime Ice 等方案。本机继续使用系统输入法。[Fcitx5 macOS](https://github.com/fcitx/fcitx5-macos) · [Rime](https://rime.im/download/)                                                                                                                                                                  |
  | GPU Screen Recorder、Slurp、mpvpaper                        | 依赖 Linux 图形驱动或 Wayland 协议。Darwin 使用系统截屏与录屏、系统壁纸设置。[GPU Screen Recorder](https://git.dec05eba.com/gpu-screen-recorder/about/) · [Slurp](https://github.com/emersion/slurp) · [mpvpaper](https://github.com/GhostNaN/mpvpaper)                                                                                                                                     |
  | lsr                                                         | 有 Apple Silicon 的 Homebrew 包，当前锁定的 Nixpkgs 包不支持 Darwin，暂不纳入配置。[Homebrew](https://formulae.brew.sh/formula/lsr)                                                                                                                                                                                                                                                         |
  | Steamix、Decky Loader、Decky Store Proxy                    | 面向 NixOS、SteamOS 的游戏模式和 Decky 插件链路。Darwin 使用原生 Steam 客户端。[Steamix](https://github.com/arunoruto/steamix) · [Decky Loader](https://github.com/SteamDeckHomebrew/decky-loader) · [Decky Store Proxy](https://github.com/paulmiro/decky-store-proxy)                                                                                                                     |
  | Faugus Launcher、ProtonUp-rs、GameMode、Gamescope、MangoHud | 用于 Linux 上的 Wine、Proton、游戏调度、合成和性能叠层，未接入 Darwin。[Faugus Launcher](https://github.com/Faugus/faugus-launcher) · [ProtonUp-rs](https://github.com/auyer/Protonup-rs) · [GameMode](https://github.com/FeralInteractive/gamemode) · [Gamescope](https://github.com/ValveSoftware/gamescope) · [MangoHud](https://github.com/flightlessmango/MangoHud)                    |
  | Podman、BuildKit                                            | 已安装 Podman 和 `buildctl`。由 `podman machine` 管理 Linux 虚拟机，避免激活时清理未声明的虚拟机。`buildctl` 连接虚拟机或远端的 `buildkitd`。[操作说明](maintenance.md#容器与-influxdb)                                                                                                                                                                                                     |
  | containerd、gVisor、Cloud Hypervisor                        | NixOS 的容器运行时和虚拟化方案依赖 Linux。gVisor 的 `runsc` 需要 Linux，Cloud Hypervisor 使用 KVM 或 MSHV。Darwin 保留 Podman 的 Linux 虚拟机工作流。[gVisor](https://gvisor.dev/docs/user_guide/install/) · [Cloud Hypervisor](https://github.com/cloud-hypervisor/cloud-hypervisor)                                                                                                       |
  | Impression、Ventoy                                          | Impression 是 Linux 镜像写入工具。Ventoy 的官方写盘工具面向 Windows 和 Linux。Darwin 暂未配置这两款写盘工具。[Impression](https://apps.gnome.org/Impression/) · [Ventoy](https://ventoy.net/en/doc_start.html)                                                                                                                                                                              |
  | Flatpak                                                     | 用于 NixOS 的 Linux 桌面应用分发。Darwin 通过 Nix 和 Homebrew 管理应用。[Flatpak](https://flatpak.org/)                                                                                                                                                                                                                                                                                     |
  | Disko、EYD、nix-ld                                          | 分别用于 NixOS 分区、开机清理根卷和加载未适配 NixOS 的 Linux ELF 程序。Darwin 的磁盘和程序加载由 macOS 管理。[Disko](https://github.com/nix-community/disko) · [EYD](https://github.com/misuzu/eyd) · [nix-ld](https://github.com/nix-community/nix-ld)                                                                                                                                     |
  | fwupd                                                       | NixOS 使用的固件更新路径依赖 Linux 设备接口，当前锁定包不支持 Darwin。Mac 系统固件随 macOS 更新。                                                                                                                                                                                                                                                                                           |
  | Scrutiny、InfluxDB 2、Home Assistant + SMART Sniffer        | Scrutiny 有 macOS 采集器，当前锁定的 Nixpkgs 包不支持 Darwin。SMART Sniffer 集成与代理仍缺可用的 Nixpkgs 包或 Flake。本机按需运行 InfluxDB 2。[Scrutiny 发布包](https://github.com/AnalogJ/scrutiny/releases) · [SMART Sniffer](https://github.com/DAB-LABS/smart-sniffer)                                                                                                                  |
  | all-smi / nvtop                                             | all-smi 没有可用的 Nixpkgs 包或 Flake，使用支持 Apple GPU 的 nvtop。[all-smi](https://github.com/lablup/all-smi)                                                                                                                                                                                                                                                                            |
  | ddcutil、CoolerControl、LACT、system76-power                | `ddcutil` 使用 Linux 的 DDC/CI 接口，其余依赖 Linux 的传感器、GPU 驱动或电源接口。CoolerControl 支持在运行 Linux 的部分 Mac 上控制风扇。Darwin 继续由系统管理显示和电源。[ddcutil](https://www.ddcutil.com/) · [CoolerControl](https://docs.coolercontrol.org/devices/apple) · [LACT](https://github.com/ilya-zlobintsev/LACT) · [system76-power](https://github.com/pop-os/system76-power) |
  | pciutils                                                    | Nixpkgs 包可构建，但 Apple Silicon 本机实测 `lspci` 无法访问 PCI 设备，继续用 `system_profiler SPPCIDataType`。                                                                                                                                                                                                                                                                             |
  | libva-utils、Mesa Demos                                     | 当前锁定的 Nixpkgs 包虽标有 Darwin 平台，相关依赖在 Apple Silicon 上未通过求值。                                                                                                                                                                                                                                                                                                            |
  | Vulkan Tools、Vulkan Validation Layers                      | 当前锁定的 Nixpkgs 包可在 Darwin 求值，仓库暂未配置这套工具。macOS 使用 MoltenVK 提供 Vulkan 兼容层。[MoltenVK](https://github.com/KhronosGroup/MoltenVK)                                                                                                                                                                                                                                   |
  | NetworkManager、iwd、nftables、systemd-resolved             | 依赖 Linux 网络、Wi-Fi、防火墙或服务管理接口。Darwin 使用 macOS 的网络、DNS 与防火墙。                                                                                                                                                                                                                                                                                                      |
  | Chrony                                                      | 已安装 `chronyc` 和 `chronyd`，系统校时继续由 macOS 自带服务管理。                                                                                                                                                                                                                                                                                                                          |
