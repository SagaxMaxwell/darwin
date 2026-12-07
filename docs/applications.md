# 应用与开发环境

[返回 README](../README.md)

## 桌面应用

| 应用 | 当前配置 |
| --- | --- |
| Tabularis | 用 Homebrew 安装。Home Manager 生成 `~/Library/Application Support/tabularis/config.json` 并启用 `followSystemTheme`。应用存放在该文件中的会话状态可能无法跨重启保留 |
| 图片与文档 | 系统「预览」用于查看图片和 PDF |

### Zen Beta

通过上游 Home Manager 模块安装签名的 Zen Beta。默认浏览器在 macOS 系统设置中选择。

策略禁用应用内更新和默认浏览器检查，安装 AdGuard AdBlocker，将 Google 设为默认搜索引擎。

Home Manager 管理 `profiles.ini`，默认档和目录均为 `zen-nix`。页面间距由只读的 `user.js` 设为 0，外部链接进入最近使用的工作区。外链路由由上游模块在激活时写入 Zen 自己维护的 `zen-space-routing.jsonlz4`。

应用入口位于 `~/Applications/Home Manager Apps/Zen Browser (Beta).app`。激活前用 **⌘Q** 退出 Zen，现有 `Profiles/zen-nix` 目录会继续使用。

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
| JSON、JSONC | Fresh 自动启动 VS Code JSON Language Server，启用语法和 schema 校验 | Fresh 使用 Oxfmt |
| Python | ty、Ruff | Ruff |
| Rust | rust-analyzer | Fresh 使用 rustfmt |
| TOML | Tombi | Tombi |
| JS、TS 和 Web 文件 | Zed 的 JS、JSX、TS、TSX 使用 Oxc 扩展 | Oxfmt，具体文件类型见 [Fresh](../editor/fresh.nix) 和 [Zed](../editor/zed.nix) |

Tix 使用 nixpkgs 原始包和默认配置。OmniDiff 是 `git difftool` 的默认工具。Git 启用 `rerere`、`fetch.prune`、`zdiff3` 和 `push.autoSetupRemote`。
