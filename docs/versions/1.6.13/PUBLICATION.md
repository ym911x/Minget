# 1.6.13 发布记录

2026-12-28 用户确认本机版本可用并授权发布。已核对 GitHub Latest 为 [v1.6.13](https://github.com/ym911x/Minget/releases/tag/v1.6.13)，发布时间 01:28:40 UTC。正式版沿用源码分发，不上传本机签名的安装包。

- 标签对象 `2266f678ab01841e84c458bc199b743050765a6a` 指向发布提交 `7ed5cfc20716b4a8eb277b0c2e6e18e32e079a86`。从 GitHub 下载该提交的源码归档，665 个文件的路径和内容与 Git 树全部一致。主目录 main 已快进到发布提交，后续台账单独提交。
- [本机验收](ACCEPTANCE.md) 共 721 项，716 项通过，5 项跳过，无失败。含已验收应用中的 API Key 提示、手动刷新与默认安装路径更新。三份旧 releases 文档的本地删除未纳入发布。
- [GitHub Actions](https://github.com/ym911x/Minget/actions/runs/52202197090) 在发布时等待 macOS 运行器，未计为远端通过。
- 正式路径 `/Applications/Minget.app` 版本为 1.6.13，主程序 SHA-256 与验收记录一致，严格签名校验通过。按包标识遍历系统和个人应用目录，正式应用仅一份，无链接，运行进程也只来自该路径。已注销并将本次构建和解包的五个临时副本移入废纸篓。旧备份目录和校验文件归入 `~/Library/Application Support/Minget Backups/legacy-folders-20261228/`，保留旧版压缩备份。
