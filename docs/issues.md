# 问题记录

[返回 README](../README.md)

## SFM 回环访问

2026-12-30 在 SFM 1.14.12 复测，`127.0.0.1:2080` 可建立 TCP 连接。
远程 Mixed 和两套 API 仍需通过 Mac 的局域网 IP 访问。局域网端口 `20808` 可连接，
面板返回 `200`，未认证的版本请求返回 `401`。升级后复测
`20808`、`9091/dashboard/` 与 `9090/version`，确认回环和局域网均可用后再调整调用方。[sing-box
#2561](https://github.com/SagerNet/sing-box/issues/2561)

## Shuck 文件监听测试超时

在 Apple Silicon 上构建 Shuck 0.2.13 时，`watch_survives_an_input_that_vanishes_and_reappears`
完成首次检查，但删除文件后 10 秒内未收到预期的路径错误，导致 Cargo 测试退出。
0.2.12 的[测试文件](https://github.com/ewhauser/shuck/blob/v0.2.12/crates/shuck-cli/tests/discovery_cache_robustness.rs#L148)
与当前版本相同。尚未确定是监听实现还是构建环境导致超时。

[Darwin overlay](../overlays.nix) 临时跳过该测试和同样依赖文件事件的
`check_watch_reruns_when_files_change`。后一项在本次构建中尚未执行。
其余测试保留。在当前 Mac 的临时目录中，已安装的 0.2.13 能检测内容修改、删除和重建。
仍需验证 Nix 构建中的原始测试。

更新 Shuck 后，在仓库根目录用 `nix build --no-link --inputs-from . shuck#shuck`
验证未经覆盖的上游包。完整测试通过后恢复直接引用上游包，移除本条记录。

## Podman 的 gfxstream 构建回归

Apple Silicon 上的当前主 Nixpkgs 构建 Podman 6.2.1 时，`gfxstream` 0.1.2 在
`MacNative.m` 把 `IOSurfaceRef *` 传给要求 `IOSurfaceRef` 的 Apple SDK API，
导致 `rutabaga_gfx`、`libkrun-efi` 和 `krunkit` 的依赖链失败。
Podman 暂从 `nixpkgs-darwin-compat` 取包，版本仍为 6.2.1。上游修复后先
单独构建主 Nixpkgs 的 Darwin Podman，再移除该包的覆盖。

## devenv 的 Nix Git API 构建回归

同一主 Nixpkgs 的 devenv 2.4.0 依赖 Nix 2.35。在编译 `nix-fetchers` 时，
当前 libgit2 头文件缺少 `GIT_STATUS_OPT_EXCLUDE_SUBMODULES` 和
`git_status_foreach_ext`。devenv 也暂从 `nixpkgs-darwin-compat` 取包，
版本仍为 2.4.0。主 Nixpkgs 恢复构建后移除 devenv 覆盖。

## MCP-NixOS 的 Python 依赖测试失败

当前主 Nixpkgs 构建 MCP-NixOS 3.0.2 时，FastMCP 依赖的 Anthropic Python SDK
2.10.0 将本机拒绝连接报告为 `httpx2.ConnectTimeout`，连续两次触发
`test_aiohttp_refused_connection_is_not_a_timeout` 失败。暂从
`nixpkgs-darwin-compat` 取包，MCP-NixOS 仍为 3.0.2。

## Herdr 的 Zig 引导编译失败

Apple Silicon 上编译 Zig 0.16.0 时，生成的 `zig2.c` 把 `uintptr_t *` 传给
要求 `uint64_t *` 的溢出检查函数，Clang 报指针类型不兼容。Herdr 0.9.5、
Herdr Core 0.1.23 和 Herdr Desktop 0.1.21 暂从 `nixpkgs-darwin-compat`
取同版本的包。主 Nixpkgs 的三个包都能构建后，一并移除这三项覆盖。

## Darwin 兼容输入

上述 Herdr 三个包、Podman、devenv 和 MCP-NixOS 共用 Nixpkgs 提交
`1e69be93f90631933f1b6cb823bc985c152d2575`。分别验证主 Nixpkgs 构建，
最后一项覆盖移除后再移除该输入。

## mvs 的数据库构建失败

Nixpkgs Multiverse 提交 `7fb692e2110f6d78b4352cd54eb09ae1144736db` 的
`multiverse.db` 在 Apple Silicon 上构建退出，日志没有进一步的诊断。
暂时锁定已验证可构建的提交 `f562fcb376b5197ccaf1f7fe4687694ac1fec086`。
恢复跟踪上游前，在 Apple Silicon 上单独构建 `mvs`。
