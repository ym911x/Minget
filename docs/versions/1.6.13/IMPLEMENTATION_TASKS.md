# 实施记录

- 从 f9f60a3 和已有工作区创建 codex/minget-1-6-13，保留入口、布局、刷新引擎和发布文档删除等在先修改。更新 VERSION、项目规则、状态、端点说明和本目录。
- AntigravityCLIEnvironment、AntigravityCLIInstaller、AntigravityProfileStore、AccountRegistry、AntigravityTerminal 兼容两版签名及历史登记。AntigravityCLIProcess、AntigravityCLIReport、AntigravityUsageService 分离只读运行和一次性点火。
- AntigravityModel 负责按 UUID 串行、取消、点火和刷新。AntigravityViews、UsagePanelView、SharedQuotaViews 负责确认、状态、修复和图标。scripts/build.sh 打包 assets/brand/gemini.png。
- 测试修改 AntigravityCLIProcessTests、AntigravityOfficialModelTests、AntigravityModelTests。执行 swift test --filter Antigravity、MINGET_AGY_REAL_PROBE=1 swift test --filter 'testRenderGoogleCard|testOfficialReadCancellationJoinsWithoutMainActorProgress|testRealEmptyProfileStopsAuthenticationWait'。指定临时 MINGET_RUN_PATH、MINGET_STAGING_DIR、MINGET_ARCHIVE_PATH 运行 bash scripts/build.sh。设置 MINGET_TEST_APP_PATH 为签名候选包执行 swift test。另做 git diff --check、codesign --verify --deep --strict、ditto 归档解包、AX 界面复验。
