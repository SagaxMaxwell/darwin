# 问题记录

[返回 README](../README.md)

## SFM 回环访问

SFM 1.14.10 的本地 Mixed 代理仍可通过 `127.0.0.1:2080` 使用。远程 Mixed 和两套
API 通过 Mac 的局域网 IP
访问。升版后分别从回环地址和局域网地址验证，均能连通时可恢复本机调用方的回环地址。[sing-box
#2561](https://github.com/SagerNet/sing-box/issues/2561)
