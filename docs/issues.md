# 问题记录

[返回 README](../README.md)

默认跟进上游最新版。因故障临时固定提交或版本时，记录原因、固定值和解除条件。常规 Flake 锁文件及发行包校验值由配置维护。

| 编号 | 问题 | 当前状态 | 待验证 |
| --- | --- | --- | --- |
| 02 | Swift Collections 构建 | `install_name_tool` 曾失败，当前锁定版本待复测 | 复现时核对失败的 derivation 和锁定依赖 |
| 03 | NetBird · iPhone 出口 | iPhone 选 Mac 出口时，Safari 曾无法解析域名，部分应用仍可联网 | 用当前 NetBird 和 SFM 配置复测出口 DNS 与转发 |

## 上游覆盖清单

规范禁止源码补丁。下表列出配置层对上游决定的覆盖、作用，以及解除条件。这类覆盖通过 nix-darwin 和 Home Manager 的模块选项或包参数完成，属于官方提供的组合机制，不是 `patches`、`postPatch` 或 `sed` 改写。上游声明的包参数不计入：`google-fonts` 的 `fonts`、`cascadia-code` 的 `useVariableFont`。

| 位置 | 类型 | 作用 | 解除条件 |
| --- | --- | --- | --- |
| `overlays.nix` · `lapse` | `fetchurl` 取 macOS arm64 二进制，`runCommand` 安装 | nixpkgs 无此包 | 上游入库后改用 |
| `system/fonts.nix` · `mkFont`、`mkFontArchive` | 自建字体派生，按提交或标签取源 | 上游没有对应 nixpkgs 包 | 字体入库后改用 |

Google Sans Flex 由 nixpkgs 的 `google-fonts` 提供。Amstelvar 固定在 `f44f670`，其余自建字体按发行版或快照取源，并校验哈希。

## 已验证

- 登录项由 Home Manager 的 `launchd.agents` 声明，`domain = "gui"`、`RunAtLoad = true`、`LimitLoadToSessionType = "Aqua"`。macOS 没有可用的会话目标选项，这是系统原生入口。
