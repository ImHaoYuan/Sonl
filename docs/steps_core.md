# B 部分：客户端框架与账号 — 执行清单

> 负责人：B
> 目标：搭出全队共用的 Flutter 工程底座（主题、组件、网络、路由），并交付账号相关页面与好友/会话/群列表页。
> 技术栈：Flutter 3.x + Riverpod + go_router + dio + shared_preferences
> 覆盖评分：页面 10 分、样式 10 分（主责）。

> **阅读指引**：仅负责 B 部分时读本文件 + `docs/development.md` §2/§4.2/§6；跨部分接口见 `docs/protocol.md`；查当前任务看「步骤总览」。

## 步骤总览

| Step | 对应阶段 | 内容 | 状态 |
|---|---|---|---|
| B0 | M0 | Flutter 工程骨架与依赖 | ✅ 2026-12-21 |
| B1 | M0 | 主题设计系统与视觉规范 | ✅ 2026-12-21（模板像素级对照待补） |
| B2 | M0 | 通用组件库（≥8 个） | ✅ 2026-12-22 |
| B3 | M1 | 网络层与仓储接口 | ✅ 2026-12-22（401 页面跳转待 B5 接入） |
| B4 | M1 | 登录、注册、自动登录 | ✅ 2026-12-22（真机/真实服务手动复验待做） |
| B5 | M1 | 会话列表、好友列表、群列表页 | ✅ 2026-12-22（与真实服务端的交互复验待手动走查） |
| B6 | M2 | 个人页、编辑资料、设置页 | ✅ 2026-12-22（头像编辑 P1 未做） |
| B7 | M3 | 路由守卫、空态与深色模式 | ✅ 2026-12-22 |

---

## B0 Flutter 工程骨架与依赖

- 目标：`app/` 可运行，目录分层、lint、依赖与 `--dart-define` 配置就位。
- 涉及文件：`app/pubspec.yaml`、`app/analysis_options.yaml`、`app/lib/main.dart`、`app/lib/core/config/env.dart`。
- 完成判据：`flutter run` 出现占位首页；`flutter analyze` 无 error；`API_BASE` 可通过 `--dart-define` 覆盖。
- 依赖：无（可与 A0 并行）。
- 评分项：工程规范、安卓部署 10（前提）。

## B1 主题设计系统与视觉规范

- 目标：集中定义色板、字号、圆角、间距、阴影，落地粉色系视觉。
- 涉及文件：`app/lib/core/theme/colors.dart`、`typography.dart`、`app_theme.dart`、`decorations.dart`。
- 完成判据：主色/浅粉背景/白卡片/24dp 圆角与模板一致；页面无硬编码 `Color(0x...)`；`ThemeExtension` 暴露自定义令牌。
- 依赖：B0。
- 评分项：样式 10、AC-05。

## B2 通用组件库（≥8 个）

- 目标：封装可复用组件，避免各页面各写一套。
- 涉及文件：`app/lib/core/widgets/`（`primary_button.dart`、`app_text_field.dart`、`user_avatar.dart`、`unread_badge.dart`、`empty_state.dart`、`cloud_header.dart`、`section_title.dart`、`loading_view.dart`）。
- 完成判据：8 个组件均有示例页或单测；组件接受主题令牌而非写死样式；云朵装饰头图可在多页复用。
- 依赖：B1。
- 评分项：样式 10、AC-06。

## B3 网络层与仓储接口

- 目标：dio 封装、Token 注入、统一错误模型、仓储抽象（便于 mock）。
- 涉及文件：`app/lib/core/network/api_client.dart`、`error_mapper.dart`、`app/lib/data/repositories/*.dart`。
- 完成判据：401 自动跳登录；网络异常转为可读提示；仓储接口齐全（auth/user/friend/conversation），C/D 可直接调用。
- 依赖：A1 契约（可先按 `docs/protocol.md` mock）。
- 评分项：页面 10、可维护性。

## B4 登录、注册、自动登录

- 目标：三页流程闭环，Token 持久化，启动判断登录态。
- 涉及文件：`app/lib/features/auth/`、`app/lib/core/storage/token_store.dart`、`app/lib/features/splash/`。
- 完成判据：注册→登录→首页；错误口令有提示；杀进程重开保持登录；退出后无法回退进入首页。
- 依赖：B3、A1。
- 评分项：页面 10、AC-01。

## B5 会话列表、好友列表、群列表页

- 目标：底部三 Tab 主框架 + 三个列表页，含搜索入口与未读角标位。
- 涉及文件：`app/lib/features/home/`、`features/contacts/`、`features/groups/`、`core/router/app_router.dart`。
- 完成判据：列表按最后消息时间倒序；好友页显示在线状态；群页显示群名与成员数；点击进入对应会话/详情；下拉刷新可用。
- 依赖：B2、B3。
- 评分项：页面 10、AC-02、AC-03、AC-04。

## B6 个人页、编辑资料、设置页

- 目标：展示与修改个人资料，设置项集中管理。
- 涉及文件：`app/lib/features/profile/`、`features/settings/`。
- 完成判据：修改昵称/签名后列表与聊天页同步；设置页含提示音、深色模式、退出、关于。
- 依赖：B4。
- 评分项：页面 10、AC-01。

## B7 路由守卫、空态与深色模式

- 目标：鉴权重定向、页面占位态齐全、深色主题可用。
- 涉及文件：`app/lib/core/router/`、`core/theme/app_theme.dart`、各页 `*_empty.dart`。
- 完成判据：未登录访问深链跳登录；每页有空/加载/错误三态；深色模式下文字对比度达标。
- 依赖：B4、B5。
- 评分项：样式 10、AC-07、AC-08、AC-09。

---

## B2 执行计划（2026-12-22 起）

> 状态：已完成（2026-12-22）：8 个组件 + 示例页 + 单测，`flutter analyze` 0 issue、`flutter test` 12 项通过。

| Step | 内容 | 涉及文件 | 完成判据 | 状态 |
|---|---|---|---|---|
| B2.1 | 8 个通用组件实现 | `app/lib/core/widgets/*.dart` | 8 个组件齐全，样式全部取自主题令牌 | ✅ 2026-12-22 |
| B2.2 | 组件示例页与入口 | `app/lib/features/home/widget_gallery_page.dart`、`home_page.dart` | 逐组件可见、可交互 | ✅ 2026-12-22 |
| B2.3 | 组件单测 | `app/test/core_widgets_test.dart` | 8 个组件均有测试覆盖 | ✅ 2026-12-22 |
| B2.4 | 验证与登记 | `docs/steps_core.md`、`memory/` | `flutter analyze` 0 issue、`flutter test` 全过；B2 状态改 ✅ | ✅ 2026-12-22 |

---

## B3 执行计划（2026-12-22 起）

> 状态：已完成（2026-12-22）：Token/错误模型、ApiClient、7 个模型、4 个仓储 + REST 实现 + Provider；`flutter analyze` 0 issue、`flutter test` 22 项通过。401 的页面跳转待 B5 路由接入。

| Step | 内容 | 涉及文件 | 完成判据 | 状态 |
|---|---|---|---|---|
| B3.1 | TokenStore 与统一错误模型 | `app/lib/core/storage/token_store.dart`、`core/network/error_mapper.dart` | Token 可读写清除；错误码映射为可读中文 | ✅ 2026-12-22 |
| B3.2 | ApiClient（dio 封装） | `app/lib/core/network/api_client.dart`、`session_events.dart` | Token 注入、信封解包、401(`AUTH_INVALID`) 清 Token 并通知 | ✅ 2026-12-22 |
| B3.3 | 数据模型 | `app/lib/data/models/*.dart` | User / Message / Conversation / FriendRequest / AuthSession 可按协议解析 | ✅ 2026-12-22 |
| B3.4 | 仓储接口 + REST 实现 + Provider | `app/lib/data/repositories/**` | auth/user/friend/conversation 方法齐全，Provider 可直接取用 | ✅ 2026-12-22 |
| B3.5 | 测试与登记 | `app/test/network_test.dart`、`models_test.dart` | `flutter analyze` 0 issue、`flutter test` 全过；B3 标 ✅ | ✅ 2026-12-22 |

---

## B4 执行计划（2026-12-22 起）

> 状态：已完成（2026-12-22）：登录态控制器、启动分流、登录/注册页、首页退出；`flutter analyze` 0 issue、`flutter test` 29 项通过。路由暂用 Navigator，B5 统一换 go_router。

| Step | 内容 | 涉及文件 | 完成判据 | 状态 |
|---|---|---|---|---|
| B4.1 | 登录态控制器 | `app/lib/features/auth/auth_controller.dart` | 自动登录、登录、注册、退出；Token 持久化 | ✅ 2026-12-22 |
| B4.2 | 启动页自动登录分流 | `app/lib/features/splash/splash_page.dart`、`app.dart` | 有 Token → 首页；无/失效 → 登录页 | ✅ 2026-12-22 |
| B4.3 | 登录页与注册页 | `app/lib/features/auth/login_page.dart`、`register_page.dart`、`auth_validators.dart` | 表单校验、错误提示、成功后进首页 | ✅ 2026-12-22 |
| B4.4 | 首页登录态与退出 | `app/lib/features/home/home_page.dart` | 显示昵称；退出清 Token 且无法回退 | ✅ 2026-12-22 |
| B4.5 | 测试与登记 | `app/test/auth_test.dart` | `flutter analyze` 0 issue、`flutter test` 全过；B4 标 ✅ | ✅ 2026-12-22 |

---

## B5 执行计划（2026-12-22 起）

> 状态：已完成（2026-12-22）：go_router + 三 Tab、会话/好友/群列表、添加好友、申请页、建群、我的页；`flutter analyze` 0 issue、`flutter test` 31 项通过。聊天/搜索为占位路由，分别待 C/D 替换。

| Step | 内容 | 涉及文件 | 完成判据 | 状态 |
|---|---|---|---|---|
| B5.1 | go_router 路由表与登录守卫 | `app/lib/core/router/app_router.dart`、`app.dart` | 路由齐全；未登录访问内页跳登录 | ✅ 2026-12-22 |
| B5.2 | 三 Tab 主框架与总未读角标 | `app/lib/core/router/main_shell.dart` | 消息/联系人/我的可切换，消息 Tab 显示总未读 | ✅ 2026-12-22 |
| B5.3 | 会话列表页 | `app/lib/features/home/conversation_list_page.dart`、`conversation_providers.dart` | 按时间倒序、未读角标、下拉刷新、搜索/群入口 | ✅ 2026-12-22 |
| B5.4 | 好友列表 + 添加好友 + 申请页 | `app/lib/features/contacts/**` | 在线状态、搜索申请、同意/拒绝 | ✅ 2026-12-22 |
| B5.5 | 群列表 + 建群页 | `app/lib/features/groups/**` | 群名与成员数、建群可用 | ✅ 2026-12-22 |
| B5.6 | 我的页与占位页清理 | `app/lib/features/profile/profile_page.dart` | 展示资料、退出登录；旧 HomePage 删除 | ✅ 2026-12-22 |
| B5.7 | 测试与登记 | `app/test/*.dart` | `flutter analyze` 0 issue、`flutter test` 全过；B5 标 ✅ | ✅ 2026-12-22 |

---

## B6 执行计划（2026-12-22 起）

> 状态：已完成（2026-12-22）：设置持久化、编辑资料、设置页、我的页与路由；`flutter analyze` 0 issue、`flutter test` 33 项通过。头像编辑为 P1，暂未开放。

| Step | 内容 | 涉及文件 | 完成判据 | 状态 |
|---|---|---|---|---|
| B6.1 | 设置状态与持久化 | `app/lib/features/settings/settings_controller.dart`、`app.dart` | 提示音/主题模式持久化，切主题即时生效 | ✅ 2026-12-22 |
| B6.2 | 编辑资料页 | `app/lib/features/profile/edit_profile_page.dart`、`auth_controller.dart` | 昵称/签名保存后我的页同步，失败有提示 | ✅ 2026-12-22 |
| B6.3 | 设置页 | `app/lib/features/settings/settings_page.dart` | 提示音、深色模式、关于、退出登录 | ✅ 2026-12-22 |
| B6.4 | 我的页改版与路由 | `app/lib/features/profile/profile_page.dart`、`core/router/app_router.dart` | 编辑资料/设置入口齐全，退出后回登录 | ✅ 2026-12-22 |
| B6.5 | 测试与登记 | `app/test/profile_settings_test.dart`、`auth_test.dart` | `flutter analyze` 0 issue、`flutter test` 全过；B6 标 ✅ | ✅ 2026-12-22 |

---

## B7 执行计划（2026-12-22 起）

> 状态：已完成（2026-12-22）：401 联动脉由守卫、个人页三态、深色对比度与渲染测试；`flutter analyze` 0 issue、`flutter test` 39 项通过。B 部分 B0~B7 全部完成。

| Step | 内容 | 涉及文件 | 完成判据 | 状态 |
|---|---|---|---|---|
| B7.1 | 401 失效联动脉由守卫 | `app/lib/core/router/app_router.dart`、`auth_controller.dart` | `AUTH_INVALID` 清态后自动回登录页 | ✅ 2026-12-22 |
| B7.2 | 页面三态补齐 | `app/lib/features/profile/profile_page.dart` 等 | 个人页补 loading/error，列表三态齐全 | ✅ 2026-12-22 |
| B7.3 | 深色模式对比度与渲染 | `app/lib/core/theme/app_theme.dart`、测试 | 深色正文对比度 ≥ 4.5，暗色渲染无异常 | ✅ 2026-12-22 |
| B7.4 | 守卫与错误态测试 | `app/test/b7_guard_theme_test.dart` | 深链跳登录、401 回登录、错误态可重试 | ✅ 2026-12-22 |
| B7.5 | 登记与验收 | `docs/steps_core.md`、`memory/` | `flutter analyze` 0 issue、`flutter test` 全过；B7 标 ✅ | ✅ 2026-12-22 |

---

## 本轮执行计划（B0 细化，2026-12-21 起）

> 状态：B0、B1 已完成；B2 进行中（见上表）。

| Step | 内容 | 涉及文件 | 完成判据 | 状态 |
|---|---|---|---|---|
| B0.1 | 创建 Flutter 工程（android/windows） | `app/`（`flutter create` 产物） | `app/` 生成，可被 Flutter 工具识别 | ✅ 2026-12-21 |
| B0.2 | 依赖与 lint 配置 | `app/pubspec.yaml`、`app/analysis_options.yaml` | `flutter pub get` 成功；含 riverpod / go_router / dio / shared_preferences | ✅ 2026-12-21 |
| B0.3 | 目录骨架与环境配置 | `app/lib/core/**`、`app/lib/data/**`、`app/lib/features/**`、`app/assets/**`、`core/config/env.dart` | 目录齐全；`API_BASE` 可用 `--dart-define` 覆盖，`WS_BASE` 自动派生 | ✅ 2026-12-21 |
| B0.4 | 入口与占位首页 | `app/lib/main.dart`、`app/lib/app.dart`、`app/test/smoke_test.dart`、`AndroidManifest.xml`（应用名 Sonl） | 占位页显示 Sonl 与当前 `API_BASE`；`flutter test` 通过 | ✅ 2026-12-21 |
| B0.5 | 验证、登记与分支 | `docs/steps_core.md`、`memory/`（新建） | `flutter analyze` 0 error；Windows 桌面构建成功；建 `feat/B-shell` 分支；B0 状态改 ✅ | ✅ 2026-12-21 |

**本轮约定与决策点**

1. 验证平台：本机 `flutter doctor` 显示 Android toolchain 缺失（未定位 Android SDK），B0 先用 Windows 桌面验证占位页；安卓真机/模拟器待配置 SDK 后或借用 D 的机器。
2. 依赖版本：用 `flutter pub add` 解析与 Flutter 3.47.8 / Dart 3.13.7 兼容的最新版，不手写版本号。
3. 不引入代码生成（json_serializable / freezed），模型手写 `fromJson`，降低复杂度。
4. 分支 `feat/B-shell`，提交信息 `B: ...`；是否 push 到远端按用户确认。
5. 按 `AGENTS.md` 新建 `memory/2026-12-21.md` 与 `memory/index.md` 记录本次会话，不优化已有内容。
6. `docs/steps.md` 总览由 A 维护，本轮不改。

