# 问题记录

[返回 README](../README.md)

默认跟进上游最新版。因故障临时固定提交或版本时，记录原因、固定值和解除条件。常规 Flake 锁文件及发行包校验值由配置维护。

| 编号 | 问题 | 当前状态 | 待验证 |
| --- | --- | --- | --- |
| 01 | mvs · SQLite 链接 | Apple Silicon 上的 Multiverse 提交 `8ffc3e2` 曾报 `ld: library not found for -lsqlite3`，暂固定在 [`14c5f36`](https://github.com/fzakaria/nixpkgs-multiverse/commit/14c5f364e49d7be945db488624a8a003f724240f)。[上游 #35](https://github.com/fzakaria/nixpkgs-multiverse/issues/35) | 最新 Multiverse 的 mvs 在 Apple Silicon 上能构建并运行后，移除提交固定 |
| 02 | Swift Collections 构建 | `install_name_tool` 曾失败，当前锁定版本待复测 | 复现时核对失败的 derivation 和锁定依赖 |
| 03 | NetBird · iPhone 出口 | iPhone 选 Mac 出口时，Safari 曾无法解析域名，部分应用仍可联网 | 用当前 NetBird 和 SFM 配置复测出口 DNS 与转发 |

## 补丁清单

规范禁止补丁，下表列出配置内对上游的改动、作用，以及原生替代的余地。上游声明的包参数不计入：`google-fonts` 的 `fonts`、`cascadia-code` 的 `useVariableFont`。

| 位置 | 类型 | 作用 | 原生替代 |
| --- | --- | --- | --- |
| `flake.nix` · `multiverse.url` | 固定提交 `14c5f364` | 避开 mvs 在 Apple Silicon 上的 `-lsqlite3` 链接失败（见 01） | 有，上游修复后移除固定 |
| `flake.nix` · `omnidiff` | `overrideAttrs` 补 `pkg-config` 与 `oniguruma` | 上游构建脚本在 macOS 上找不到 `pkg-config`，无覆盖时构建失败 | 无，上游补齐构建依赖后移除 |
| `flake.nix` · `lapse` | `fetchurl` 取 macOS arm64 二进制，`runCommand` 安装 | nixpkgs 无此包 | 无，上游入库后改用 |
| `flake.nix` · `material-osc` | `fetchzip` 解上游发布包 | nixpkgs 无此包 | 无，上游入库后改用 |
| `system/fonts.nix` · `mkFont`、`mkFontArchive` | 自建字体派生，按提交或标签取源 | 上游没有对应 nixpkgs 包 | 无，字体入库后改用 |

字体源固定在 `amstelvar` 的 `f44f670` 和 `google-sans-flex` 的 `7af0d90`，两者没有发行版；其余按标签取。哈希由 `fetchurl` 保证。
