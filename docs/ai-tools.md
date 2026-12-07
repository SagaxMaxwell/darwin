# Agent 与会话工具

[返回 README](../README.md)

| 工具 | 配置与使用 |
| --- | --- |
| Herdr | nixpkgs 提供桌面应用 `herdr-app`、会话运行时 `hc` 和 TUI `herdr`。TUI 使用 `terminal` 主题，桌面应用使用自身默认外观，TUI 和 `hc` 均使用 Nushell。iOS 可经 SSH 接入 `herdr-core`。 |
| Codex | Home Manager 生成配置并启用 Herdr 会话钩子。 |
| Pi | 使用 `system` 主题，默认为 OpenRouter 的 `openrouter/free`，通过 Bun 安装声明的 npm 扩展，加载 Herdr 会话扩展。账号凭据由用户管理。 |
| Kitesurf | Codex 使用 `chrome-devtools-mcp` 连接 `wss://kitesurf.dev/devtools/browser`，可用 `/mcp` 查看。CLI 可用 `kitesurf --playground --mode=ansi https://example.com` 试用。Pi 可通过 `.pi/mcp.json` 或 `~/.pi/agent/mcp.json` 接入同一个桥接器。 |
| Gas City | `gc` 默认使用 Herdr 作为会话后端。 |
| Delta | `zed-delta` cask 提供 `Delta.app` 和 `delta` CLI。登录、协作空间和设置由应用管理。 |

Herdr 开启 Agent 恢复、pane 历史和 Kitty 图片协议。退出客户端（`Ctrl+B` 后按 `Q`）保留后台进程，可恢复布局、受支持的 Agent 会话和屏幕历史。图片显示取决于 Agent 的终端识别。版本由 Nix 管理。[Herdr 会话恢复](https://herdr.dev/docs/session-state/)

Gas City 通过 `GC_SESSION=herdr` 选择默认会话后端，`GC_SUPERVISOR_ENV=GC_SESSION` 将该值传给 supervisor。

首次使用先设置 Dolt 身份并运行 `gc init`。已有 supervisor 可用 `gc supervisor install` 同步环境。ACP Agent 使用自己的后端。[Gas City 指南](https://github.com/gastownhall/gascity#get-it-running) · [Herdr 集成](https://github.com/gastownhall/gascity/blob/v1.5.1/docs/reference/herdr-provider.md)

Delta 的设置随账号同步，浅色与深色主题通过应用设置管理。需要 Zed 的语言服务或保存格式化时，可用 Delta 的 **Open in Zed**。[Delta 设置](https://delta.dev/docs/configuration/settings) · [语言支持](https://delta.dev/docs/agents/language-support)
