# 当前版本 · 1.6.13

2026-12-28，本机验收通过，[GitHub v1.6.13](https://github.com/ym911x/Minget/releases/tag/v1.6.13) 已设为 Latest。主目录 main 与远端同步发布提交及台账，无活动开发任务。正式应用仅保留 `/Applications/Minget.app`。Gemini 额度刷新、手动确认点火和官方图标见[验收](docs/versions/1.6.13/ACCEPTANCE.md)与[发布记录](docs/versions/1.6.13/PUBLICATION.md)。以下均为历史状态。

# 上一正式版 · 1.6.12

用户已审核通过本机 1.6.12。已安装的正式应用与 [GitHub 正式版 v1.6.12](https://github.com/ym911x/Minget/releases/tag/v1.6.12) 使用同版源码。主目录 main 已快进到发布线。[发布记录](docs/versions/1.6.12/PUBLICATION.md)。Google 详情显示 Argon 实际额度周期，并提供独立开关。包括 1.6.11 的 Google 套餐显示和账号拖动排序。[验收记录](docs/versions/1.6.12/ACCEPTANCE.md)

以下为历史版本记录。

# 当前项目状态：1.6.10

2026-11-05：用户复验通过，正式 App 已安装 1.6.10；已发布 v1.6.10 为 Latest，远端 CI 测试与打包通过。main 已同步发布提交 436e1f0，无活动开发任务。入口：[验收](docs/versions/1.6.10/ACCEPTANCE.md)。三份 releases 文档删除仍保留本地，不提交。以下为历史基线，不代表当前状态。

# 当前项目状态

更新：2026-10-17（Asia/Singapore）。本文件为当前入口，历史结论从版本索引查阅。

| 项目 | 当前状态 |
| --- | --- |
| 当前本机版本 | 1.6.9：刷新范围与频率优化。默认只刷菜单栏显示的来源（ChatGPT 30/60/120 秒自适应，DeepSeek、Command Code、Google 约 5 分钟），其余账号仅在打开概览或品牌页（含面板内切换标签）时按 5 分钟整批门槛补刷一次；启动与唤醒同样只作用于菜单栏来源，设置里的低额度加速规则与手动刷新路径不变。706 项完整回归（701 通过、5 项既有跳过、0 失败）通过，Release 严格签名并装入正式路径；真实界面与请求节奏已由用户复验通过（2026-10-17，结论「可以了」），见 [1.6.9 验收](docs/versions/1.6.9/ACCEPTANCE.md) |
| 上一本机版本 | 1.6.8：菜单栏固定长度与账号代号；用户复验通过（2026-10-16）并已公开发布，作为 1.6.9 的回滚备份保留 |
| 公开版本 | 1.6.9 已公开发布为 Latest；标签 v1.6.9 对象 `f48a9056…` 指向发布提交 `04c3ffa`，远端 CI（测试与打包）与 Release 核验通过，公开源码归档与标签逐文件一致，见 [1.6.9 发布记录](docs/versions/1.6.9/PUBLICATION.md)。上一公开版本 1.6.8（含未单独发布的 1.6.7） |
| 主目录 main | 已推送发布提交 `04c3ffa` 到远端 main，并在其后回写本轮发布台账（文档提交使用 `[skip ci]`）；源码、VERSION 与正式 App 均为 1.6.9 |
| 当前分支 | 无活动开发任务；`codex/minget-1-6-9` 的发布准备已合入 `main`（发布提交 `04c3ffa`，其后为发布台账文档提交） |
| 最新独立审核 | 2026-10-17 发现 P2：ChatGPT 某账号刷新中打开概览或品牌页，其他 ChatGPT 账号的补刷会被丢弃；隔离确定性测试复现，尚未修复，见 [复核记录](docs/versions/1.6.9/evidence/records/post-publication-review.md)。发布和原验收结论保留，不能记为追加审核无问题通过 |
| 正式安装应用 | `/Applications/Minget.app` 为严格签名 1.6.9（staging、正式路径与归档三处可执行文件哈希一致，`68c09e57…`），已由用户复验通过；1.6.8 备份、指纹与回滚步骤见 [1.6.9 ROLLBACK.md](docs/versions/1.6.9/ROLLBACK.md) |
| 旧工作区 | 1.5.0 / Google 1.6.0 已合入发布基线，仅保留历史，不继续开发 |
| 当前代码图谱 | 无；旧图谱已隔离，不用于解释本轮实现 |

## 当前工作资料

[1.6.9 需求](docs/versions/1.6.9/REQUIREMENTS.md) · [实施任务](docs/versions/1.6.9/IMPLEMENTATION_TASKS.md) · [实施记录](docs/versions/1.6.9/IMPLEMENTATION_REPORT.md) · [审核](docs/versions/1.6.9/REVIEW.md) · [验收](docs/versions/1.6.9/ACCEPTANCE.md) · [回滚](docs/versions/1.6.9/ROLLBACK.md) · [证据](docs/versions/1.6.9/evidence/records/local-install.txt)。

[1.6.8 需求](docs/versions/1.6.8/REQUIREMENTS.md) · [实施任务](docs/versions/1.6.8/IMPLEMENTATION_TASKS.md) · [实施记录](docs/versions/1.6.8/IMPLEMENTATION_REPORT.md) · [审核](docs/versions/1.6.8/REVIEW.md) · [验收](docs/versions/1.6.8/ACCEPTANCE.md) · [回滚](docs/versions/1.6.8/ROLLBACK.md) · [证据](docs/versions/1.6.8/evidence/README.md)。

[1.6.7 实施记录](docs/versions/1.6.7/IMPLEMENTATION_REPORT.md) · [1.6.8 发布记录](docs/versions/1.6.8/PUBLICATION.md) · [发布说明](docs/versions/1.6.8/RELEASE_NOTES.md) · [历史版本索引](docs/versions/README.md)。

代码、自动测试、签名、真实界面、真实取数、用户体验和公开发布分别记录，任何一项不得代替另一项。

## 1.6.9 发布完成（2026-10-17）

已发布 [v1.6.9](https://github.com/ym911x/Minget/releases/tag/v1.6.9) 为 Latest：刷新范围与频率优化。用户在本机正式安装版上复验通过后授权发布；706 项回归（701 通过、5 项既有跳过、0 失败）与 Release 严格签名安装记录见 [1.6.9 验收](docs/versions/1.6.9/ACCEPTANCE.md)，远端 CI 与 Release 核验、公开源码归档比对见 [1.6.9 发布记录](docs/versions/1.6.9/PUBLICATION.md)。本机正式 App 仍为已验收的 1.6.9，未被本次发布替换；三份既有 releases 文档删除仍只在本地工作区，未提交。

## 1.6.8 发布完成（2026-10-16）

已发布 [v1.6.8](https://github.com/ym911x/Minget/releases/tag/v1.6.8) 为 Latest，包含 1.6.7 设置窗口统一与 1.6.8 固定菜单栏。本机 693 项回归和远端 CI 均通过。推送期间曾发生 GitHub TLS/EOF 连接中断，用户切换台湾节点后恢复；未修改系统代理或 Git 全局配置。三份既有 releases 文档删除仍只在本地工作区，未提交。详情见 [发布记录](docs/versions/1.6.8/PUBLICATION.md)。
