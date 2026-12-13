# 问题记录

[返回 README](../README.md)

## 待验证

| 问题 | 当前状态 | 复核方式 |
| --- | --- | --- |
| NetBird · iPhone 出口 | iPhone 选 Mac 为出口时，Safari 曾无法解析域名，部分应用仍可联网 | 用当前 NetBird 和 SFM 配置复测出口 DNS 与转发 |

## Tabularis 会话状态

Home Manager 生成只读的 `config.json`。如果应用把会话状态写进同一文件，重启后可能无法恢复。应用启用独立状态文件后，复测会话恢复。

## 历史记录

Swift Collections 曾在 `install_name_tool` 阶段失败。当前锁定配置的整机构建已通过。若再次出现，记录失败的 derivation 和锁定依赖。
