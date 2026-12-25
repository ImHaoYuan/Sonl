# Sonl 实施清单（单人收尾 · 2026-12-25 起）

> 课程：SW1005 Flutter 移动应用开发（2026-2027 第一学期期末考查）
> 演示：12/28、12/29 课堂（S104）；提交：12/27（周日）前，报告 + `flutter clean` 后源码包 → FTP `172.16.3.242` / `upload_2907` / `SW1005/教学班/`
> 现状：A/B/C/D 四部分代码均已合入 `main`（`05b28d7`）；自 2026-12-25 起由单人完成全部剩余工作。
> **真相源优先级**：代码与测试 > `docs/protocol.md` > 本文档 > 旧 `steps_*.md` / `docs/plan.md` / 历史归档。
> 旧总清单已归档：[`docs/archive/steps-2026-12-24.md`](archive/steps-2026-12-24.md)（含原里程碑、Step 0~58 方案与执行记录）；`docs/archive/steps-2026-12-21.md`、`docs/archive/steps-2026-12-22.md` 保持不动。
> 维护规则：每完成一步即更新下表状态并追加「执行记录」；协议变更须记入 `docs/protocol.md` 变更记录；修改文件前先给方案并等用户确认（见 `AGENTS.md`）。

## 当前基线（2026-12-25）

| 项 | 状态 |
|---|---|
| 服务端 `server/` | A0~A7 + A3b + Step 5 图片上传 + Step 6 typing 完成；`dart analyze` 0 issue，`dart test` 101 项通过，烟测 `SMOKE OK` |
| 客户端 `app/` | `flutter test` **118 项全通过**（33 个测试文件），`flutter analyze` 0 error/warning（16 条既有 info）；B0~B7、C0~C7、D0~D4 + Step 5 图片/离线排队 + Step 6 typing 默认启用完成；Step 11~13 完成原创应用图标（自适应 + Android 13 单色）、全局页面转场与底部 Tab 切换动效，release APK 已重建（`out/app-release.apk`，74,017,629 字节 / 70.59MB，V2 签名，SHA-256 `1ABE88087A8B01E456097ECFCC8451FBAC7387988BAFC44B8434C1F84C9F9F35`） |
| 交付物 | `docs/report.md` 已定稿并同步图标/动效与重建结果；`Sonl_src.zip` 已重新打包并解压复验（文件数、字节数与 SHA-256 见 `out/README.md` §8）；`out/app-release.apk` + `out/README.md` + `out/icon_preview.png` 已就绪；`docs/steps.md` / `agent-context.md` / `index.md` / `steps_*.md` 已校准，相对链接全部有效 |
| 剩余工作 | 全部计划步骤（Step 0~13）完成；待用户执行/确认：真机手动测试（`out/README.md`，含新图标与转场观感）、FTP 上传与回读（需单独同意）、演示录屏与课堂彩排 |

## 步骤总览

| Step | 对应阶段 | 内容 | 状态 |
|---|---|---|---|
| 0 | 文档 | 归档旧 steps 并重构文档体系 | ✅ 2026-12-25 |
| 1 | B6 | 个人页/编辑资料/设置页 + “我的”Tab | ✅ 2026-12-25 |
| 2 | C5 | 联系人列表实时在线状态接入 | ✅ 2026-12-25 |
| 3 | D4 | 其余 3 处 Rive 业务集成 | ✅ 2026-12-25 |
| 4 | B7 | 样式、三态、360dp、深色模式收口 | ✅ 2026-12-25 |
| 5 | C6 | 图片消息/缓存与离线排队发送 | ✅ 2026-12-25 |
| 6 | A Step58 | typing 服务端支持 + 客户端启用 | ✅ 2026-12-25 |
| 7 | D5 | 安卓权限/签名/release APK/真机验证 | ✅ 2026-12-25（构建完成；真机由用户手动测试，见 `out/README.md`） |
| 8 | D6 | AC-01~AC-30 验收自测与缺陷收敛 | ✅ 2026-12-25（真机项待用户手动验证） |
| 9 | D7 | 报告、打包、提交与演示彩排 | ✅ 2026-12-25（报告/打包/复验完成；FTP 上传与彩排待用户确认/执行） |
| 10 | DOC | 最终文档校准与记忆收尾 | ✅ 2026-12-25 |
| 11 | UI·图标 | 原创应用图标与自适应图标资源 | ✅ 2026-12-25 |
| 12 | UI·动效 | 路由转场与底部 Tab 切换平滑动效 | ✅ 2026-12-25 |
| 13 | 交付 | 重建 APK、同步交付物与文档记忆 | ✅ 2026-12-25 |

## 决策点（2026-12-25 已确认）

1. **文档归档**：同意把旧 `docs/steps.md` 移入 `docs/archive/steps-2026-12-24.md`，四份 `steps_*.md` 精简为“已完成基线 + 交接”。
2. **Step 5 范围**：图片消息/图片缓存与断网排队发送均纳入实现（如涉及协议补充，执行前给出细化方案并确认）。
3. **Step 6 typing**：纳入本轮执行。
4. **Step 7 签名**：生成新的本地 keystore（`key.properties` 与 `*.jks` 不入库）。
5. **旧分支**：`feat/A-server` 保留，不删除。
6. **记忆**：按既有方式追加 `memory/2026-12-25.md` 并同步 `memory/index.md`；本次不优化既有记忆。

## 执行约定

- 执行顺序：Step 0 → 1 → 2 → 3 → 4 → 5 → 6 → 7 → 8 → 9 → 10；Step 8 依赖 1~7，Step 9 依赖 8。
- 每步流程：只读摸底 → 补全该步方案（必要时更新本文档）→ 执行 → 跑测试/静态检查 → 汇报结果 → 更新状态与执行记录。
- 禁止未经告知执行 adb 命令；FTP 上传、联网安装依赖等操作先说明并取得确认。

---

## Step 0 · 文档重构

- 目标：把文档体系切成“单人剩余工作”入口，旧清单完整归档；导航与现状文档同步。
- 涉及文件：`docs/archive/steps-2026-12-24.md`、`docs/steps.md`、`docs/steps_server.md`、`docs/steps_core.md`、`docs/steps_chat.md`、`docs/steps_extras.md`、`docs/agent-context.md`、`docs/index.md`、`README.md`、`docs/plan.md`、`docs/acceptance.md`、`docs/deploy.md`、`docs/report.md`、`docs/local-search.md`、`docs/rive/README.md`、`docs/worklog_D.md`、记忆文件。
- 完成判据：旧 `steps.md` 完整归档；新 `docs/steps.md` 含步骤总览表与 Step 0~10 定义；四份分部清单为“基线摘要 + 交接”；导航/现状文档与仓库一致；相对链接无失效。

## Step 1 · B6 个人页、编辑资料、设置页与“我的”Tab

- 目标：补齐用户体验闭环所需的个人中心页面与底部“我的”Tab。
- 涉及文件：`app/lib/features/profile/**`、`app/lib/features/settings/**`、`app/lib/core/router/app_router.dart`、`app/lib/features/home/home_shell.dart`、`app/lib/data/repositories/user_repository.dart`、`app/lib/features/auth/auth_controller.dart`（按需）、`app/test/features/profile/**`、`app/test/features/settings/**`。
- 关键内容：新增 `/profile`（头像/昵称/签名、编辑资料入口、设置入口）、`/profile/edit`（昵称/签名/头像修改，调 `PATCH /api/me`）、`/settings`（提示音开关、深色模式 system/light/dark 持久化、通知权限入口、退出登录、关于）；底部导航按 `requirements.md` §5.2 改为“消息 / 联系人 / 我的”，群聊入口保留可达；修改资料后聊天页/联系人/会话显示同步；退出清 Token、断 WS、不可回退。
- 完成判据：页面与路由齐全；改资料后多处显示同步；退出后不可回退；`flutter analyze` 0 error/warning；`flutter test` 全通过（含新增测试）。

## Step 2 · C5 联系人列表实时在线状态

- 目标：联系人页不再只依赖 REST 快照，接入 `chatActivityProvider` 的 `presence` 实时更新在线状态。
- 涉及文件：`app/lib/features/contacts/contacts_page.dart`、`app/lib/features/chat/chat_activity_provider.dart`（按需）、`app/lib/core/ws/presence_handler.dart`（按需）、`app/test/features/contacts/**`。
- 完成判据：模拟 `presence` 帧后联系人项在线状态实时变化；断线时状态合理回退；新增测试通过；`flutter analyze` 0 error/warning。

## Step 3 · D4 其余 3 处 Rive 业务集成

- 目标：把已就绪但未接入的 3 个 Rive 资产接到业务状态，补齐 `docs/rive/README.md` 的 4 处契约。
- 涉及文件：`app/lib/features/auth/login_page.dart`（`login_success.riv` / `LoginSM` / `play`）、`app/lib/core/widgets/empty_state.dart` 或列表/搜索空态接入点（`empty_state.riv` / `EmptySM` / `poke`）、`app/lib/core/notifications/in_app_banner.dart` 或未读/通知入口（`bell.riv` / `BellSM` / `ring`）、`app/lib/rive/sonl_rive_view.dart`（按需）、相关测试。
- 完成判据：4 处（含已有 `send_delight.riv`）均可由业务状态触发且可演示；资源缺失时降级不崩溃；组件/业务测试通过；`docs/rive/README.md` 更新实际接入状态。

## Step 4 · B7 样式、三态、360dp 与深色模式收口

- 目标：逐页检查加载/空/错误三态、360dp 无溢出、深色模式对比度与主题令牌一致性；补齐 B1 模板对照与 B2 组件示例。
- 涉及文件：`app/lib/core/theme/**`、`app/lib/core/widgets/**`、各 feature 页面、`app/test/**`、`docs/**`（对照记录）。
- 完成判据：`flutter analyze` 0 error/warning；关键页 360dp 与深色模式 widget 测试无溢出；模板对照结论留档；无硬编码颜色遗漏。

## Step 5 · C6 图片消息/缓存与离线排队发送（1 个决策点）

- 目标：按已确认范围实现图片消息/图片缓存与断网离线提示、排队发送、失败重试。
- 涉及文件：`docs/protocol.md`（如需新增文件上传接口则升版本）、`server/lib/rest/**` 与静态资源（按需）、`server/test/**`、`app/lib/features/chat/**`、`app/lib/core/network/**`、`app/lib/data/local/**`（如需迁移）、`app/test/**`。
- 完成判据：图片消息可发送/接收/缓存，失败有降级；断网时输入栏提示离线并允许排队，恢复后按序发送，可重试；相关测试通过；`dart analyze/test`、`flutter analyze/test` 与检查全通过。
- 待定决策（执行前细化并确认）：图片上传实现方式（如服务端新增 `POST /api/files` + 静态访问路径、协议升 v1.1）、图片大小/类型限制与本地缓存策略。

## Step 6 · A Step58 typing 服务端支持 + 客户端启用

- 目标：实现协议中已定义但未上线的 `typing` 帧（服务端 + 客户端默认启用）。
- 涉及文件：`server/lib/ws/handlers/typing_handler.dart`（新增）、`server/lib/ws/ws_gateway.dart`、`server/lib/app.dart`、`server/test/typing_test.dart`（新增）、`docs/protocol.md`、`app/lib/features/chat/chat_activity_provider.dart`（默认启用与开关调整）、`app/test/**`。
- 完成判据：服务端校验成员身份、向会话内其他在线成员广播、最后一次 `typing=true` 后 3 秒自动补发 `false`、重复 `true` 重置计时、断线/替换连接清理、非成员报错；`docs/protocol.md` 状态改为“已上线”并记变更；客户端可发送并展示“正在输入…”；`dart analyze/test`、`flutter analyze/test` 全通过。

## Step 7 · D5 安卓权限、签名、release APK 与真机验证

- 目标：补齐 release 构建缺口并真机跑通主链路。
- 涉及文件：`app/android/app/src/main/AndroidManifest.xml`、`app/android/app/build.gradle.kts`（签名配置、按需 desugaring/minSdk）、`app/android/key.properties`（本地生成，不入库）、本地 keystore（不入库）、`docs/deploy.md`。
- 关键内容：补 release 主 Manifest 缺失的 `INTERNET`、`POST_NOTIFICATIONS`（及通知所需权限）；配置 release signing；生成新 keystore；`flutter build apk --release --dart-define=API_BASE=http://<电脑IP>:8080`；真机安装并验证登录→单聊→群聊→未读/通知→搜索定位→Rive 主链路；验证热点/局域网方案。
- 完成判据：release APK 构建成功且包体 ≤80MB；真机安装启动并跑通主链路；`--dart-define=API_BASE` 生效；`docs/deploy.md` 更新为实际步骤与结果。
- 注意：任何 adb 命令执行前单独告知并取得同意；keystore 与口令仅本地保存。

## Step 8 · D6 验收自测与缺陷收敛

- 目标：按 `docs/requirements.md` §9 逐项自测 AC-01~AC-30，登记并收敛缺陷。
- 涉及文件：`docs/acceptance.md`、`app/test/features/chat/ACCEPTANCE.md`、缺陷相关代码与测试、`docs/protocol.md`（如协议已变更）。
- 完成判据：AC-01~AC-30 实际状态与证据全部更新；P0 项全绿或有明确说明；遗留问题登记；`dart analyze/test`、`flutter analyze/test`、服务端烟测全通过并留档。

## Step 9 · D7 报告、打包、提交与演示彩排

- 目标：完成综合报告、源码包打包与提交、演示准备。
- 涉及文件：`docs/report.md`、`docs/worklog_D.md`、`tool/package.ps1`、`docs/handbook.md`、演示脚本/录屏、FTP（经确认后执行）。
- 关键内容：补完报告（架构图、协议说明、功能实现与截图、Rive 原创证据、分工与工作量、个人总结反思）；运行打包脚本并解压复验；FTP 上传并回读核对；准备 5 分钟演示脚本/录屏清单与设备检查。
- 完成判据：报告无 `【待填】` 占位；源码包解压后 `dart pub get` + 启动可用、`flutter pub get` + `flutter analyze` 通过；`memory/`、`build/`、`.dart_tool/`、`key.properties`、`*.jks`、`server/data/*.db` 不入包；FTP 回读核对完成；彩排清单完成。

## Step 10 · DOC 最终文档校准与记忆收尾

- 目标：全量校准文档与仓库实际一致，收尾记忆。
- 涉及文件：`docs/agent-context.md`、`docs/index.md`、`README.md`、`docs/steps*.md`、`docs/acceptance.md`、`docs/deploy.md`、`docs/report.md`、记忆文件。
- 完成判据：文档状态与代码/测试一致；相对链接无失效；`memory/2026-12-25.md` 与 `memory/index.md` 记录实际改动与未决事项；复核 `git status`/`git diff --stat` 仅涉及计划内文件。

---

## 执行记录

- 2026-12-25：Step 0 完成：旧 `docs/steps.md` 完整归档为 `docs/archive/steps-2026-12-24.md`；重写 `docs/steps.md` 为单人收尾清单（Step 0~10）；四份 `steps_*.md` 精简为基线摘要 + 交接；同步 `agent-context.md`、`index.md`、`README.md`、`plan.md`、`acceptance.md`、`deploy.md`、`report.md`、`local-search.md`、`rive/README.md`、`worklog_D.md`；追加 `memory/2026-12-25.md` 并同步 `memory/index.md`（未优化既有记忆）。
- 2026-12-25：Step 1 完成：新增 `core/storage/app_settings.dart`（提示音/主题模式持久化）；`SonlApp` 主题模式改为读取设置；新增 `features/profile/profile_page.dart`、`edit_profile_page.dart`、`features/settings/settings_page.dart`；路由补 `/profile`、`/profile/edit`、`/settings`，`/groups` 改为独立带返回栏页面；底部导航改为 消息/联系人/我的，消息页顶栏保留群聊与搜索入口；`UserAvatar` 支持 6 个内置头像底色；`AuthController.updateCurrentUser` 同步资料；`ApiUserRepository.updateMe` 显式提交三字段以支持清空；新增 profile/settings 测试 7 项，`flutter test` 93 项全通过，`flutter analyze` 0 error/warning（18 条既有 info）。
- 2026-12-25：Step 2 完成：`ContactsPage` 监听 `chatActivityProvider.presence` 与 `wsClientProvider` 连接状态，WS 已连接且收到 presence 时覆盖 REST 快照，断线/未知回退 REST；新增实时在线与断线回退测试，`flutter test` 94 项通过。
- 2026-12-25：Step 3 完成：`SonlRiveView` 支持自定义 `fallback`、加载失败/状态机异常降级、测试环境跳过原生 Rive 解码避免 rive_common 缺失崩溃；`login_success.riv` 登录成功后触发并由 `LoginSuccessCelebration` 在首页短暂展示（冷启动自动登录不触发）；`empty_state.riv` 接入 `EmptyState` 并支持点击 `poke`；`bell.riv` 接入 `InAppBanner` 每次新横幅/换消息触发 `ring`；`docs/rive/README.md` 更新接入状态；新增 4 项 Rive 集成测试，`flutter test` 98 项全通过，`flutter analyze` 0 error/warning（18 条既有 info）。
- 2026-12-25：Step 4 完成：`colors.dart` 新增浅/深语义容器、错误与 accent 令牌；`app_theme.dart` 显式设置 `primaryContainer/onPrimaryContainer`、`secondaryContainer/onSecondaryContainer`、`error*`、`onSurfaceVariant`、`outline`、`surfaceContainerHighest`，NavigationBar 按选中态解析颜色，`AppTokens` 新增 `accent`；`CloudHeader/InAppBanner/MessageBubble/ErrorRetryView/UserAvatar` 等组件改用主题语义色与 `textTheme`；`SearchPage` 三态改用 `LoadingView/EmptyState/ErrorRetryView` 并支持错误重试，`ChatPage` 空态改用 `EmptyState`；清理页面硬编码 `AppColors`/`Colors.transparent`/临时 `TextStyle`（仅保留内置头像色板与连接状态语义色）。新增 `test/core/theme/ui_audit_test.dart`（对比度、导航栏解析、360×740 浅/深 13 个页面无溢出）与搜索错误重试测试；输出 `docs/ui-audit.md` 并同步 `docs/index.md`；`flutter test` 103 项全通过，`flutter analyze` 0 error/warning（17 条既有 info）。
- 2026-12-25：Step 5 完成（方案 A，协议升 v1.1）：服务端新增 `uploadsDir` 配置、`files` 表、`http/multipart.dart` 单文件解析、`services/file_service.dart`（jpg/jpeg/png/webp/gif 类型、Content-Type、魔数、≤5MB 校验；原子落盘 `server/data/uploads/`；`files` 表读写；静态名严格匹配防穿越）、`rest/file_routes.dart` 与 `app.dart` 挂载 `POST /api/files`、`GET /api/files/:fileId`、`GET /files/:fileName`；`message_service.dart` 开放 `type=image` 并校验图片 `content`；`server/data/uploads/` 加入 `.gitignore`；`docs/protocol.md` 升 v1.1（§1.1/§1.5/§2.3/§2.6/§3.1/§3.6/§6/§8）；新增 `server/test/file_test.dart`（3 项）。客户端安装 `image_picker 1.2.4`；新增 `Env.resolveUrl`、`UploadedFile`、`ApiClient.upload`、`FileRepository`/`ApiFileRepository`、`ImageCacheService`（按 URL 文件名去重、并发去重、≤5MB、LRU 清理）与 `image_validation.dart`；`ChatMessage` 增 `type` 与 `MessageStatus.queued`，`WsChatTransport` 按 `message.type` 发送；`ChatController` 支持图片发送、离线排队、恢复后按序发送（任一失败停止并保留其余排队）与重试；本地 `LocalMessage` 增加 `queued` 状态与 `insertQueued`；`ChatPage`/`ChatRoutePage` 接入相册选择、上传、离线提示、排队气泡、落库与缓存注入；`MessageBubble`/`GroupMessageBubble` 支持图片缓存展示、占位、失败降级重试与点击预览；会话列表与群列表预览图片显示 `[图片]`；新增 `image_message_test.dart`（7 项）并补 `ws_chat_transport_test.dart`、`local_message_repository_test.dart` 用例，更新 `mock_connection_test.dart` 离线排队语义；`server` `dart analyze` 0 issue、`dart test` 94 项通过；`app` `flutter analyze` 0 error/warning（16 条既有 info）、`flutter test` 112 项全通过。
- 2026-12-25：Step 6 完成：服务端新增 `ws/handlers/typing_handler.dart`（`TypingHandler` 校验 `convId`/`typing` 类型与成员身份，向会话内其他在线成员广播 `{convId, userId, typing}`，最后一次 `typing=true` 后 `autoStopDelay` 自动补发 `false`，重复 `true` 取消旧计时重新计时，显式 `false` 立即广播并取消计时，断线/替换连接清理计时器，`dispose` 释放全部计时）；`ConversationService.memberIds` 新增；`WsGatewayOptions.typingTimeout`（默认 3 秒）与 `WsGateway.typingHandler` 接入 `typing` 帧分发，`_finalizeConnection` 无论连接是否仍为当前连接都先清理 typing 计时器；`SonlApp` 装配 `typingHandler` 并在 `dispose` 释放；新增 `server/test/typing_test.dart`（7 项：成员校验/广播/错误码、群聊扇出与离线成员、自动补发 false、重复 true 重置计时、显式 false、断线清理、替换连接清理与新连接可用）；`docs/protocol.md` §4.1 typing 两行改为“已上线”、§4.4 补错误语义与清理规则、§8 记变更。客户端 `chat_activity_provider.dart` 移除 `SONL_TYPING_SUPPORTED` 开关，默认发送 `typing` 帧；新增 `chat_activity_provider_test.dart`（1 项，校验 Provider 发送 typing 帧、接收输入状态与已读转发）；`server` `dart analyze` 0 issue、`dart test` 101 项全通过；`app` `flutter test` 113 项全通过，`flutter analyze` 0 error/warning（16 条既有 info）。
- 2026-12-25：Step 7 完成（构建部分；真机由用户手动执行）：主 Manifest 补 `INTERNET`、`ACCESS_NETWORK_STATE`、`POST_NOTIFICATIONS`，开启 `usesCleartextTraffic="true"`；`app/build.gradle.kts` 改用 `compileSdk = 37`、开启 core library desugaring（`desugar_jdk_libs:2.1.4`）、`ndkVersion = "30.0.16138531"`、release 读取 `app/android/key.properties` 签名（缺失兜底 debug）、指定 Kotlin JVM 17；`app/android/gradle.properties` 增加 `kotlin.incremental=false` 解决 C:/D: 跨盘 Kotlin 增量缓存报错；用 `keytool` 本地生成 `app/android/sonl-release.jks` 与 `key.properties`（均被 `.gitignore` 忽略，不入库）。打包时 `app/pubspec.lock` 的包源改为 `https://pub.flutter-io.cn`（原清华镜像路径含 `%47` 导致 `rive_common` CMake/ninja 失败），并用 `FLUTTER_STORAGE_BASE_URL=https://storage.flutter-io.cn` 获取引擎制品；Gradle 自动补装 NDK 28.2.13676358 与 25.1.8937393。执行 `flutter build apk --release --dart-define=API_BASE=http://10.190.35.92:8080` 成功，产物 73,794,820 字节（70.38MB，≤80MB），`apksigner` V2 签名校验通过，`libapp.so` 检出注入的 `API_BASE`；产物已复制到 `out/app-release.apk`，并写 `out/README.md`（服务端启动、seed 账号、手动测试流程、排障与换 IP 重打包说明）；`docs/deploy.md` 同步实际步骤与结果。按用户要求真机测试改由用户手动执行，未执行 adb。
- 2026-12-25：Step 8 完成：逐项校准 `docs/acceptance.md` AC-01~AC-30（自动化证据映射到具体测试文件/用例；真机安装、主链路、后台通知、热点与真机帧率等标注“待用户手动验证”并写入遗留问题表）；更新 `app/test/features/chat/ACCEPTANCE.md`（移除 `typing` 未上线与 `SONL_TYPING_SUPPORTED` 的过期说明，补图片消息/离线排队/typing 行）；Step 8 复跑验证：服务端 `dart analyze` 0 issue、`dart test` 101 项全通过、临时库 seed+启动+`tool/smoke.dart` 输出 `SMOKE OK`；客户端 `flutter analyze` 0 error/warning（16 条既有 info）、`flutter test` 113 项全通过（依赖源切换后重跑）。无新增缺陷需修代码。
- 2026-12-25：Step 9 完成（FTP 上传与彩排待用户执行/确认）：重写 `docs/report.md` 全部 10 节并清除 `【待填】`（修正客户端测试文件数 31 个、113 项；补架构图、协议 v1.1、功能实现、Rive 原创证据、实际 APK 构建结果、分工与四人反思）；`docs/worklog_D.md` 追加 2026-12-25 Step 1~9 记录；`docs/handbook.md` 更新提交检查现状与演示/录屏待办；`tool/package.ps1` 重写排除规则（`memory/`、`build/`、`.dart_tool/`、`.gradle/`、`.kotlin/`、`local.properties`、`key.properties`、`*.jks`/`*.keystore`、`*.db*`、`uploads/`、`backup/`、日志/锁文件、`.env*` 等），staging 改到系统临时目录并加 ZipFile 条目自检；执行脚本生成 `Sonl_src.zip`（277 文件；最终字节数与 SHA-256 见 `out/README.md` §8）；解压复验：顶层仅 app/docs/server/README.md/LICENSE/.gitignore，禁用项扫描 NONE，服务端 `dart pub get --offline` + `dart analyze` 0 issue + seed + 启动 health 200 + `smoke.dart` `SMOKE OK`，客户端 `flutter pub get --offline` + `flutter analyze --no-fatal-infos --no-pub` 退出码 0（0 error/warning，16 条既有 info）；同步更新 `docs/acceptance.md` AC-29/AC-30 与遗留问题、`docs/deploy.md` §7、`docs/report.md` 交付清单。未执行 FTP 上传，未运行 adb。
- 2026-12-25：Step 10 完成：校准 `README.md`（进度、功能、结构、文档导航、快速开始）、`docs/agent-context.md`（最终现状/目录/任务路由/命令/红线）、`docs/index.md`（协议 v1.1、四份 steps、report/handbook 描述）、`docs/steps_server.md` / `steps_core.md` / `steps_chat.md` / `steps_extras.md`（改为已完成基线与收尾交接）、`docs/handbook.md`（去掉“登录页可改地址”的不实描述）；全量检查活动文档 Markdown 相对链接 96 条、0 失效；文档校准后重新执行 `tool/package.ps1` 生成最终版 `Sonl_src.zip` 并再次解压扫描确认无禁用文件与顶层结构正确，最终字节数/SHA-256 写入 `out/README.md` §8（不写入包内文档以避免自引用）；追加 `memory/2026-12-25.md`（Step 1~10 实际改动、验证与待办）并同步 `memory/index.md`（状态、决策、待办、日期指针；未优化既有记忆）；`git status`/`git diff --stat` 复核改动仅涉及计划内文件与本地交付物（`out/`、`Sonl_src.zip` 均未入库）；未执行 git commit/push、未运行 adb、未上传 FTP。

---

## 新任务（2026-12-25 追加）：应用图标与页面切换动效

> 需求原话：给当前项目制作一个图标（当前 APK 默认图标仍是 Flutter 图标）；给 APK 的页面切换添加平滑特效。
> 状态：**已确认并完成（2026-12-25）**；Step 11~13 已按确认执行（采用推荐图标视觉、重建 release APK 并重新打包 `Sonl_src.zip`、记忆追加不优化）。

### 决策点（2026-12-25 已确认）

1. **图标视觉**：推荐「粉色渐变圆角底 + 白色云朵聊天气泡 + 3 个“正在输入”圆点」（呼应启动页云朵图标与 `#F06292`/`#FFF6F9` 主题）；可选「字母 S 组合」或用户提供参考。——已确认采用推荐视觉。
2. **交付范围**：是否重建 release APK（`out/app-release.apk`，沿用现有签名与 `API_BASE=http://10.190.35.92:8080`）并同步重新打包 `Sonl_src.zip`；推荐全部重建。不执行 adb。——已确认全部重建。
3. **记忆**：本次按既有方式追加 `memory/2026-12-25.md` 并同步 `memory/index.md`（不优化既有记忆）；需会话级同意。——已确认追加并同步、不优化。

### Step 11 · 原创应用图标与自适应图标

- 目标：替换 Flutter 默认图标为 Sonl 原创图标，补齐 Android 8+ 自适应图标与 Android 13 单色主题图标。
- 涉及文件：新增 `tool/generate_icon.py`（Pillow 可重复生成脚本）；覆盖 `app/android/app/src/main/res/mipmap-{mdpi,hdpi,xhdpi,xxhdpi,xxxhdpi}/ic_launcher.png`（48/72/96/144/192）；新增同目录 `ic_launcher_foreground.png`（108dp 各密度，内容位于 66dp 安全区）与 `ic_launcher_background.png`（或等价渐变背景资源）；新增 `app/android/app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml` 与 `mipmap-anydpi-v33/ic_launcher.xml`（monochrome）；按需 `app/android/app/src/main/res/values/colors.xml`；预览输出 `out/icon_preview.png`（不入库）。不改包名、版本号与签名配置。
- 关键内容：设计提案——粉渐变底（`#FF8FB1 → #F06292 → #E0457B`），白色云朵与聊天气泡融合造型，内含 3 个粉色圆点；主图 1024×1024 母版用 4× 超采样绘制后 LANCZOS 缩放；旧版圆角方形 `ic_launcher.png` 与自适应前景/背景分别输出；单色图标使用白色剪影作 alpha mask。不引入第三方图标依赖，不把图标母版打入 Flutter assets。
- 完成判据：各密度 PNG 尺寸、透明通道与安全区符合要求；Android 资源可编译；构建产物 APK 中 `ic_launcher` 资源已替换为原创图标；向用户展示预览图并确认。

### Step 12 · 页面切换平滑转场

- 目标：为 go_router 路由切换（含 `context.push` 的聊天、搜索、群聊、资料编辑、设置等）与底部三 Tab 切换加入统一、轻量、平滑的过渡动效，保持返回逻辑与 Tab 页面状态不丢失。
- 涉及文件：
  - 新增 `app/lib/core/router/sonl_page_transitions.dart`：自定义 `PageTransitionsBuilder`（新页约 260ms 淡入 + 轻微上移/缩放入场，返回约 220ms 淡出；`Curves.easeOutCubic`/`easeInCubic`；系统关闭动画时直接呈现；不透明度与位移用 `FadeTransition`/`SlideTransition`）。
  - 修改 `app/lib/core/theme/app_theme.dart`：`ThemeData.pageTransitionsTheme` 在 Android/iOS 等平台挂载自定义 builder，`MaterialPageRoute` 与 go_router 默认 `MaterialPage` 全局生效；Dialog/BottomSheet 不受影响。
  - 新增 `app/lib/core/widgets/animated_indexed_stack.dart`：保留全部子页状态（保活），切换时旧/新页约 220ms 交叉淡入淡出 + 轻微位移；隐藏页禁用交互、语义与 Ticker，避免误触与后台动画耗电。
  - 修改 `app/lib/features/home/home_shell.dart`：`IndexedStack` 替换为新动效容器，`NavigationBar` 点击仍更新 `_index`。
  - 新增 `app/test/core/router/page_transitions_test.dart`、`app/test/features/home/home_tab_transition_test.dart`（或并入现有测试）；必要时为受动画影响的既有测试补 `pumpAndSettle`。
- 不改动路由表路径/重定向守卫，不新增第三方依赖。
- 完成判据：`flutter analyze` 0 error/warning（不新增既有 info）；新增测试验证：push/pop 存在中间过渡帧且结束后页面与返回栈正确、Tab 切换存在中间过渡帧且原 Tab 状态保留、隐藏 Tab 不响应点击；`flutter test` 全量通过（原 113 项 + 新增）。

### Step 13 · APK 重建与交付物同步

- 目标：把新图标与页面切换动效打入 release APK，同步交付物、文档与记忆。
- 涉及文件：`out/app-release.apk`、`out/README.md`、`out/icon_preview.png`、`Sonl_src.zip`（决策点 2 确认后）、`docs/steps.md`、`docs/deploy.md`/`docs/report.md`（按需简述图标与转场）、`memory/2026-12-25.md`、`memory/index.md`。
- 关键内容：按既有环境变量与 `flutter build apk --release --dart-define=API_BASE=http://10.190.35.92:8080` 构建，复制为 `out/app-release.apk`；记录字节数/SHA-256；`apksigner` 校验 V2；解压检查新图标资源与转场代码已打入（不运行 adb）；重新执行 `tool/package.ps1` 生成 `Sonl_src.zip` 并解压复验、更新 `out/README.md` §8；更新 `docs/steps.md` 状态与执行记录、按需同步 `docs/agent-context.md`/`docs/report.md`；追加记忆并同步索引。
- 完成判据：APK 构建成功、≤80MB、V2 签名通过、APK 内含新图标与动效；`Sonl_src.zip` 解压复验通过且哈希回写；文档/记忆记录实际结果；未执行 adb、git commit/push 或 FTP 上传。

### 执行记录（新任务）

- 2026-12-25 Step 11 完成：新增 `tool/generate_icon.py`（Pillow 3× 超采样、1024 逻辑画布，可重复生成图标）；设计为粉色渐变底（`#FF9ABB → #F06292 → #E0457B`）+ 白色云朵聊天气泡 + 三枚粉色圆点；覆盖 `mipmap-{mdpi,hdpi,xhdpi,xxhdpi,xxxhdpi}/ic_launcher.png`（48/72/96/144/192）并新增 `ic_launcher_round.png`、自适应 `ic_launcher_background.png` / `ic_launcher_foreground.png` / `ic_launcher_monochrome.png`（108/162/216/324/432，前景最大半径 131.2px ≤ 安全区 132px）；新增 `mipmap-anydpi-v26/{ic_launcher,ic_launcher_round}.xml` 与 `mipmap-anydpi-v33/` 单色版本；`AndroidManifest.xml` 增加 `android:roundIcon="@mipmap/ic_launcher_round"`；预览图 `out/icon_preview.png` 展示旧版圆角方形/圆形自适应/深色主题单色图标及 48~144px 可读性。APK 资源编译由 Step 13 release 构建验证；未执行 adb。
- 2026-12-25 Step 12 完成：新增 `app/lib/core/router/sonl_page_transitions.dart`（`SonlPageTransitionsBuilder`：新页淡入 + 上移 `Offset(0, 0.04)` + 缩放 0.985→1.0，`easeOutCubic`，进入 260ms / 返回 220ms；被覆盖旧页同步淡化至 0.86 并缩放至 0.97；`MediaQuery.disableAnimations` 时直接返回 child），并在 `AppTheme.light()/dark()` 的 `pageTransitionsTheme` 为全平台挂载；新增 `app/lib/core/widgets/animated_indexed_stack.dart`（`AnimatedIndexedStack`：Stack 保活子页 + 每页 `IgnorePointer`/`ExcludeSemantics` 隐藏态禁用 + 淡入淡出与 2.5% 位移 220ms；`TickerMode` 置于外层动画与页面内容之间，仅静音隐藏/退场页自身 Ticker，不阻断退场淡出），替换 `app/lib/features/home/home_shell.dart` 的 `IndexedStack`；新增测试 `app/test/core/router/page_transitions_test.dart`、`app/test/features/home/home_tab_transition_test.dart`（共 5 项，覆盖全平台挂载、push/pop 中间帧与结束态、disableAnimations 直出、Tab 保活/隐藏页禁交互与 Ticker、HomeShell 底部三 Tab 切换）。验证：`flutter analyze` 0 error/warning（16 条既有 info 未增）；`flutter test` 118 项全部通过；未改路由路径/重定向守卫，未新增依赖。
- 2026-12-25 Step 13 完成：重建 release APK——首次因 `app/pubspec.lock` 与包配置回退到清华镜像 `%47` 缓存目录，导致 `rive_common` CMake/ninja 失败；设 `PUB_HOSTED_URL=https://pub.flutter-io.cn` 执行 `flutter pub get` 恢复（`pubspec.lock` 与已提交版本一致）后，以 `FLUTTER_STORAGE_BASE_URL=https://storage.flutter-io.cn` 执行 `flutter build apk --release --dart-define=API_BASE=http://10.190.35.92:8080` 成功；`out/app-release.apk` 74,017,629 字节（70.59MB，≤80MB），SHA-256 `1ABE88087A8B01E456097ECFCC8451FBAC7387988BAFC44B8434C1F84C9F9F35`；`apksigner` 校验 V2 通过（1 个签名者，CN=Sonl, OU=SW1005, RSA 2048）；`aapt2` 确认 5 套 mipmap（`ic_launcher`/`round`/`background`/`foreground`/`monochrome`，含 `anydpi-v26` 与 `anydpi-v33` 单色自适应 XML）、Manifest `icon`/`roundIcon` 已写入；APK 内 13 个图标 PNG 与 `tool/generate_icon.py` 生成文件字节一致；3 个 ABI 的 `libapp.so` 均检出 `SonlPageTransitionsBuilder`、`AnimatedIndexedStack`、`animated-indexed-stack-item` 与 `API_BASE` 字面量。同步更新 `out/README.md`、`README.md`、`docs/agent-context.md`、`docs/deploy.md`、`docs/report.md`、`docs/acceptance.md`、`docs/handbook.md`、`docs/steps_core.md`、`docs/steps_chat.md`；重新执行 `tool/package.ps1` 生成 `Sonl_src.zip` 并解压复验（顶层结构、禁用项 NONE、含新增源码/图标资源/测试；服务端 `dart pub get --offline`/`dart analyze` 0 issue/seed/健康检查 200/`smoke.dart` `SMOKE OK`；客户端 `flutter pub get --offline`/`flutter analyze --no-fatal-infos --no-pub` 0 error/warning，16 条既有 info），最终文件数/字节数/SHA-256 写入 `out/README.md` §8；追加 `memory/2026-12-25.md` 并同步 `memory/index.md`（仅追加不优化）；未执行 adb、git commit/push 或 FTP 上传。
