# 1.6.12 实施

- 核对截图账号的官方额度组名、周期、比例和重置时间字段。
- 修改 `AntigravityViews.swift`、`SharedQuotaViews.swift` 和 `UsagePanelView.swift`，按 Argon 实际返回的额度桶渲染并估算面板高度。颜色沿用 Gemini 的额度阈值。
- 修改 `DetailPreferences.swift` 和 `MingetSettingsView.swift`，将新开关独立持久化，绑定至所有 Google 详情卡。
- 在 `AntigravityModelTests.swift` 增加开关持久化、其他组独立性和不同周期的卡片布局回归。执行完整 `swift test` 和签名 Release 构建，具体结果见[验收](ACCEPTANCE.md)。

### 2026-12-15 发布后本机入口清理（codex/minget-single-entry）

确认个人目录链接指向正式包后用 unlink 删除。scripts/build.sh 默认安装到 /Applications/Minget.app，同步更新 scripts/make-signing-identity.sh、README.md 和 StartupWindowTests.swift。两脚本 bash -n、测试文件 swiftc -parse、构建路径片段默认及自定义路径验证通过。codesign --verify --strict 通过，清理后 ps 确认正式进程仍在，旧链接不存在。未重装、未运行完整测试、未核验启动器图标缓存，未发布。
