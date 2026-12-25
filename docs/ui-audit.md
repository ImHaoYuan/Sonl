# UI 审查记录（B7 收口 · 2026-12-25）

> 对应：`docs/steps.md` Step 4；需求依据 `docs/requirements.md` FR-7.1~7.6、AC-05~AC-09。
> 结论：主题令牌、深浅色对比度、关键页三态、360dp 适配与硬编码颜色清理已收口；`flutter analyze` 0 error/warning（17 条既有 info），`flutter test` 103 项全通过。

## 1. 主题与令牌收口

- 色板唯一来源：`app/lib/core/theme/colors.dart`（全项目仅此处出现 `Color(0x...)` 字面量）。
- 语义容器与状态色改为显式浅/深映射（`app/lib/core/theme/app_theme.dart`）：
  - `primaryContainer` / `onPrimaryContainer`、`secondaryContainer` / `onSecondaryContainer` 不再在深色模式沿用浅粉底。
  - 新增深色 `darkPrimaryContainer`、`darkOnPrimaryContainer`、`darkSecondaryContainer`、`darkOnSecondaryContainer`、`darkError`、`darkOnError`、`darkAccent`，并显式设置 `surfaceContainerHighest`、`outline`、`onSurfaceVariant`、`errorContainer` / `onErrorContainer`。
  - `AppTokens` 新增 `accent`（搜索分组标题与关键字高亮），按主题解析为浅色 `#C2185B` / 深色 `#FFB1C8`。
- `NavigationBarTheme` 改为 `WidgetStateProperty.resolveWith`：选中态指示器 `primaryContainer`、图标 `onPrimaryContainer`、标签 `onSurface`；未选中态图标/标签 `onSurfaceVariant`。
- `CloudHeader` 渐变改为 `[primaryContainer, tokens.cloud]`、图标改为 `onPrimaryContainer`；`InAppBanner`、`MessageBubble`、`ErrorRetryView`、`UserAvatar`、`GroupAvatar`、`SearchPage` 均随语义容器色适配深浅色。
- 硬编码颜色清理结果：
  - `lib/` 下除 `core/theme/` 外无 `Color(0x...)`、无 `Colors.*`（原 `Colors.transparent` 已改为 `colors.surface`）。
  - 仍使用 `AppColors` 的仅剩：`home_shell.dart` 连接状态点（`success/warning/danger` 语义色）与 `user_avatar.dart`（内置头像底色色板、状态点语义色），均集中在唯一色板，不再出现散落颜色值。
  - 显式 `TextStyle(...)` 已改为 `theme.textTheme.*.copyWith(...)`（`MessageBubble`、`InAppBanner`、连接提示条、`SearchPage` 高亮、`UserAvatar`、导航栏标签按主题构建）。

### 对比度复核（WCAG 相对亮度，正文阈值 4.5:1）

| 语义配对 | 浅色 | 深色 |
|---|---|---|
| `onSurface / surface` | 12.48 | 12.90 |
| `onSurfaceVariant / surface` | 5.35 | 6.66 |
| `onPrimaryContainer / primaryContainer` | 9.68 | 9.44 |
| `onSecondaryContainer / secondaryContainer` | 10.66 | 11.01 |
| `onErrorContainer / errorContainer` | 9.77 | 9.68 |
| `error / surface` | 6.54 | 8.95 |
| `accent / card` | 5.87 | 8.96 |

> 品牌主色 `#F06292` 与白色前景的对比度受品牌色约束，保留课程模板粉色主色；主要文本、气泡、提示与错误信息均使用上表达到 4.5:1 的容器配色。

## 2. 逐页三态审查

| 页面 | 加载态 | 空态 | 错误态 | 360dp / 深色结论 |
|---|---|---|---|---|
| `SplashPage`（`/splash`） | 内置“正在恢复登录状态…”+进度条 | 不适用（无列表） | 自动登录失败由鉴权重定向回登录页 | 令牌取色；已替换硬编码 `AppColors.primary` |
| `LoginPage`（`/login`） | 提交按钮内 spinner | 不适用（表单页） | 表单校验 + 内联 `login-error` | 360dp 深/浅实测无溢出；错误色用 `colorScheme.error` |
| `RegisterPage`（`/register`） | 提交按钮内 spinner | 不适用（表单页） | 表单校验 + 内联错误 | 360dp 深/浅实测无溢出 |
| `ConversationListPage`（首页消息） | `LoadingView` | `EmptyState` + `RefreshIndicator` | `ErrorRetryView`，本地缓存可用时回退缓存 | 360dp 深/浅实测无溢出 |
| `ContactsPage`（首页联系人） | `LoadingView` | `EmptyState` + 下拉刷新 | `ErrorRetryView`，实时在线状态接入 `chatActivityProvider` | 360dp 深/浅实测无溢出 |
| `AddFriendPage`（`/contacts/add`） | `LoadingView` | 未搜索引导 `EmptyState`；无结果 `EmptyState` | `ErrorRetryView` 可重试 | 360dp 深/浅实测无溢出 |
| `FriendRequestsPage`（`/contacts/requests`） | `LoadingView` | `EmptyState` + 下拉刷新 | `ErrorRetryView` 可重试 | 360dp 深/浅实测无溢出 |
| `GroupsPage`（`/groups`） | `LoadingView` | `EmptyState` + 下拉刷新 | `ErrorRetryView` 可重试 | 360dp 深/浅实测无溢出 |
| `CreateGroupPage`（`/groups/create`） | 好友加载 `LoadingView`；提交按钮 spinner | 无好友 `EmptyState` | `ErrorRetryView` 可重试 | 360dp 深/浅实测无溢出 |
| `ProfilePage`（`/profile`） | `LoadingView` | 无独立空态（默认“还没有个性签名”占位） | `ErrorRetryView` 可重试 | 360dp 深/浅实测无溢出 |
| `EditProfilePage`（`/profile/edit`） | 保存按钮 spinner | 不适用（表单页） | 校验与保存错误内联提示 | 头像 Wrap 与未选中边框改用 `colors.surface` |
| `SettingsPage`（`/settings`） | 持久化读写同步，无阻塞加载 | 不适用（设置列表） | 通知权限失败 SnackBar 提示 | 360dp 深/浅实测无溢出；SegmentedButton 随主题 |
| `SearchPage`（`/search`） | 改为 `LoadingView` | 改为 `EmptyState`（引导态 / 无结果） | 改为 `ErrorRetryView`，点击重试重新查询 | 360dp 深/浅实测无溢出 |
| `ChatPage`（`/chat/:convId`） | 历史加载底部 spinner + 历史错误重试按钮 | 改为 `EmptyState`（“暂无消息，发一条试试吧”） | 历史加载失败可重试；连接异常显示顶部提示条 | 360dp 深/浅实测无溢出（含长消息） |
| `ChatRoutePage` | `LoadingView` | 由 `ChatPage` 承载 | `ErrorRetryView` 后进入聊天页 | 复用令牌；深色下错误/加载组件已适配 |
| `GroupDetailPage` / `InboxDemoPage` / `ChatHistoryPage` | 复用 `LoadingView` 或内联进度 | 复用 `EmptyState` / 占位文案 | 复用 `ErrorRetryView` 或 SnackBar | 对齐主题令牌，无裸颜色 |

## 3. 360dp 与深色模式实测

- 新增测试：`app/test/core/theme/ui_audit_test.dart`
  - 语义颜色对比度断言（浅/深各 9 组 ≥ 4.5:1）。
  - 深色容器与浅色区分、`NavigationBarTheme` 选中/未选中解析断言。
  - 在 360×740 逻辑视口、浅色/深色两种主题下依次渲染 13 个关键页面/状态：登录、注册、搜索（空态）、聊天（空态与长消息）、会话列表（空态）、联系人、添加好友、好友申请、个人页、设置、群列表、建群页；每次 `pumpAndSettle` 后断言 `takeException() == null`。
- 现有页面测试（`flutter test`）继续覆盖错误重试、深色模式切换、搜索高亮与重试等交互。

## 4. 课程模板对照（B1 收口）

对照 `docs/require.docx` 中的课程模板截图与 `docs/requirements.md` FR-7.1：

| 模板要素 | 本实现落点 | 结论 |
|---|---|---|
| 粉色主色 | `AppColors.primary = #F06292`、按钮/焦点边框/NavigationBar 选中指示器 | 一致 |
| 浅粉背景 | `#FFF6F9` 作为 `scaffoldBackgroundColor` | 一致 |
| 白色圆角卡片 | `CardTheme`：`surface` 白底、`AppRadii.lg = 24`、无默认阴影，辅以 `AppTokens.cardShadow` | 一致 |
| 云朵装饰边/头图 | `CloudHeader` 渐变色 + 云朵图标；启动/登录页云朵标识 | 一致，且适配深色 |
| 统一字号层级 | `AppTypography.textTheme`（headline/title/body/label） | 一致 |
| 深色模式 | `AppTheme.dark()` 完整语义色映射 | 模板外增强，满足 FR-7.4 |

> 说明：未对模板位图做逐像素复刻；以课程模板视觉语言 + 统一令牌体系落地，后续如课程给出精确色值/尺寸，可在 `colors.dart` / `decorations.dart` 单点调整。

## 5. 组件库示例（B2 收口）

| 组件 | 位置 | 使用示例 / 页面 |
|---|---|---|
| `PrimaryButton` | `app/lib/core/widgets/primary_button.dart` | `PrimaryButton(label: '登录', icon: Icons.login, onPressed: ...)`；表单提交 |
| `AppTextField` | `app/lib/core/widgets/app_text_field.dart` | `AppTextField(controller: c, hint: '输入用户名或昵称搜索', prefixIcon: Icons.search_rounded)`；添加好友、建群 |
| `UserAvatar` | `app/lib/core/widgets/user_avatar.dart` | `UserAvatar(name: user.displayName, avatar: user.avatar, radius: 24, online: online)`；联系人、会话、个人页 |
| `AppUnreadBadge` | `app/lib/core/widgets/unread_badge.dart` | `AppUnreadBadge(count: unread, child: Icon(...))`；首页 NavigationBar 消息角标 |
| `EmptyState` | `app/lib/core/widgets/empty_state.dart` | `EmptyState(icon: Icons.inbox_outlined, title: '暂无内容', description: '稍后再试', actionLabel: '刷新', onAction: ...)`；各列表空态 |
| `CloudHeader` | `app/lib/core/widgets/cloud_header.dart` | `CloudHeader(title: 'Sonl', subtitle: '在云端遇见你')`；组件测试与后续头部复用 |
| `SectionTitle` | `app/lib/core/widgets/section_title.dart` | `SectionTitle(title: '好友申请', actionLabel: '全部', onAction: ...)`；好友申请分组 |
| `LoadingView` / `ErrorRetryView` | `app/lib/core/widgets/loading_view.dart` | `LoadingView(message: '正在加载…')`、`ErrorRetryView(message: '加载失败', onRetry: ...)`；列表三态 |
| `InAppBanner`（业务组件） | `app/lib/core/notifications/in_app_banner.dart` | 前台新消息横幅，接入 `bell.riv` 与 `primaryContainer` 语义色 |

## 6. 遗留与后续

- `AppColors.primarySoft` / `onPrimarySoft` / `darkPrimarySoft` / `darkOnPrimarySoft` 为旧令牌别名，保留兼容；新代码统一使用 `primaryContainer` / `onPrimaryContainer` 或 `AppTokens`。
- 深色模式下品牌主色按钮（白字粉底）保持课程模板品牌色，不额外改动主色；其余文本与提示对比度均满足 4.5:1。
- 后续 Step 5~6 新增图片气泡、输入中提示时须继续复用本文件中的语义容器与 `textTheme`，不得引入裸颜色。
