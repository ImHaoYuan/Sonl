# B 部分：客户端框架与账号 — 基线摘要与交接

> 负责人：B（原分工）；2026-12-25 起由单人收尾并完成收尾工作。
> 原清单与历史明细：`docs/archive/steps-2026-12-24.md`（默认不读）。
> 当前状态与执行记录见 [`docs/steps.md`](steps.md)；页面需求见 [`docs/requirements.md`](requirements.md) §5；样式收口见 [`docs/ui-audit.md`](ui-audit.md)。

## 已完成基线（2026-12-25）

| Step | 内容 | 状态 |
|---|---|---|
| B0 | Flutter 工程骨架与依赖（`app/`、lint、`--dart-define` 配置） | ✅ 2026-12-21 |
| B1 | 主题设计系统与视觉规范（色板/语义令牌/深浅色/圆角/间距/阴影） | ✅ 2026-12-23（收口见 `docs/ui-audit.md`） |
| B2 | 通用组件库（PrimaryButton/AppTextField/UserAvatar/AppUnreadBadge/EmptyState/CloudHeader/SectionTitle/LoadingView/ErrorRetryView/InAppBanner/MessageBubble 等 ≥8 个） | ✅ 2026-12-23 |
| B3 | 网络层与仓储接口（dio、Token 注入、401 处理、错误映射、auth/user/friend/conversation/file 仓储） | ✅ 2026-12-23 |
| B4 | 登录、注册、自动登录、路由守卫 | ✅ 2026-12-23 |
| B5 | 会话列表、好友列表、群列表+建群、申请页；底部三 Tab | ✅ 2026-12-23（B3~B5 由集成修复补入） |
| B6 | 个人页 `/profile`、编辑资料 `/profile/edit`、设置页 `/settings`、底部“我的”Tab；`AppSettings` 持久化提示音与主题三态；`AuthController.updateCurrentUser` 同步资料 | ✅ 2026-12-25（Step 1） |
| B7 | 样式、加载/空/错误三态、360×740 深/浅色无溢出、语义色对比度、模板对照与组件示例 | ✅ 2026-12-25（Step 4） |
| C5 协作 | 联系人页监听 `chatActivityProvider.presence` 与 WS 连接状态，实时在线/断线回退 REST | ✅ 2026-12-25（Step 2） |

当前验证基线：`flutter test` **113 项通过**（31 个测试文件）、`flutter analyze` 0 error/warning（16 条既有 info）。

## 收尾交接结论

| 项 | 状态 | 说明 |
|---|---|---|
| B6 个人中心与设置闭环 | ✅ 2026-12-25（Step 1） | 路由、页面、偏好持久化与测试齐备 |
| B7 完整打磨与 360dp/深色模式 | ✅ 2026-12-25（Step 4） | `ui_audit_test.dart` 覆盖 13 个关键页面，详见 `docs/ui-audit.md` |
| 真机页面走查（字体、键盘、深色外观） | ⏳ 待用户手动验证 | 按 [`out/README.md`](../out/README.md) 执行；不需 Agent 执行 adb |
