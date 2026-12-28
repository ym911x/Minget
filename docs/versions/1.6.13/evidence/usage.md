# 2026-12-28 本机脱敏证据

1. 文件槽 antigravity-1.2.13 实际为 1.6.4，旧校验抛 missingOrIncompatible。Google LLC 签名团队 EQHXZ8M8AV。按 [Google 安装脚本](https://antigravity.google/cli/install.sh) 的 [arm64 清单](https://antigravity-cli-auto-updater-974169037036.us-central1.run.app/manifests/darwin_arm64.json) 下载 [1.6.4 原包](https://storage.googleapis.com/antigravity-public/antigravity-cli/1.6.4-4620199824064512/darwin-arm/cli_mac_arm64.tar.gz)，归档摘要与清单一致，解包程序及本机文件 SHA-512 均为 f86fdb008b604bbf04696cdc5b78074165425ec6db4977ca3aa1ae741db6a5c8e5959b1f727fc27fe5b409d9bb2d2ce868e18bb762f51f59b88f01bbc2bc9bac。
2. 一个登记账号，两条只读命令均通过零轮零 token 解析。生产服务两轮三次，耗时分别约 8.1/4.5/4.0 和 8.0/9.0/4.5 秒。均有 Gemini Models 的 weekly 和 5h 比例与重置时间，套餐核对成功。models 返回 gemini-4-neon-low，usage 的主组说明包含 Neon。未发模型请求。
3. 签名候选包 AXPress 选 Gemini，从缓存刷新至额度已更新，显示 Google AI 套餐。点 5 小时点火后出现确认点火和取消。取消的 AX 返回 -25205，随后重查确认框已消失，按钮可用，未按确认。安装后在正式进程按刷新Gemini额度，卡片经历正在刷新、按钮禁用、额度已更新、按钮可用。
4. 图标来自 [Gemini 首页](https://gemini.google.com/) 的 [Google 原始 PNG](https://www.gstatic.com/lamda/images/gemini_sparkle_4g_512_lt_f94943af3be039176192d.png)。包内图标逐字节一致。附图为生产视图合成数据布局检查。
