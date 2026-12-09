# 问题记录

[返回 README](../README.md)

| 编号 | 问题 | 当前状态 | 待验证 |
| --- | --- | --- | --- |
| 01 | mvs · SQLite 链接 | Apple Silicon 上的 Multiverse 提交 `8ffc3e2` 曾报 `ld: library not found for -lsqlite3`，暂固定在 `14c5f36`。[上游 #35](https://github.com/fzakaria/nixpkgs-multiverse/issues/35) | 上游更新后验证能否解除固定 |
| 02 | Swift Collections 构建 | `install_name_tool` 曾失败，当前锁定版本待复测 | 复现时核对失败的 derivation 和锁定依赖 |
| 03 | NetBird · iPhone 出口 | iPhone 选 Mac 出口时，Safari 曾无法解析域名，部分应用仍可联网 | 用当前 NetBird 和 SFM 配置复测出口 DNS 与转发 |
