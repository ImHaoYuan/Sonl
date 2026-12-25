# Sonl 验收自测记录（D6）

> 负责人：D 汇总；2026-12-25 单人收尾逐项校准（Step 8）。
> 状态图例：✅ 通过（已由自动化测试/构建/文档证据验证）｜⏳ 待用户手动真机验证｜❌ 未通过（需修复）｜— 不由 D 负责。
> 真机说明：按用户要求，真机安装与手动测试由用户执行，流程见 [`out/README.md`](../out/README.md)；涉及真机的条目在证据栏注明“自动化已通过/待手测”，不虚报真机结果。
> **验证基线（2026-12-25 Step 13 复跑）**：服务端 `dart analyze` 0 issue、`dart test` **101 项全通过**、临时库烟测 **SMOKE OK**；客户端 `flutter analyze` 0 error/warning（16 条既有 info）、`flutter test` **118 项全通过**（33 个测试文件）；release APK 构建成功并重建（74,017,629 字节 / 70.59MB，V2 签名校验通过，`out/app-release.apk`，含原创图标与页面切换动效）。

| 编号 | 验收项 | 主责 | 当前状态 | 证据/备注 |
|---|---|---|---|---|
| AC-01 | 注册、登录、自动登录 | B/A | ✅ 通过 | 服务端 `auth_test.dart`（注册/重名/非法参数/登录/错误口令/Token/资料修改，11 项）；客户端 `smoke_test.dart`（未登录进登录页、错误口令表单提示、登录成功、退出不可回退、持久化 Token 自动登录）、`api_client_test.dart`（data 解包、Bearer 注入、401 清 Token）。 |
| AC-02 | 会话列表正确排序与未读数 | B/C/D | ✅ 通过 | `conversation_list_test.dart`（按最后消息时间倒序、未读角标、预览、点击跳转）；服务端 `conversation_test.dart`（`lastMsgAt` 排序、unread 字段）；`local_message_repository_test.dart`（未读累加/清零、防重复）。 |
| AC-03 | 好友搜索与申请 | A/B | ✅ 通过 | 服务端 `friend_test.dart`（用户搜索、发送申请校验/幂等、申请列表、同意/拒绝、双向好友与单聊生成、删除好友、WS 推送）；客户端 `contacts_pages_test.dart`（好友列表与在线状态、添加好友页搜索并发送申请、申请页同意后清空）。 |
| AC-04 | 群聊列表与群详情 | A/B/C | ✅ 通过 | 服务端 `group_test.dart`（建群校验/群主、`GET /api/groups`、邀请/退群/群主转移、`conversation.new` 推送）；客户端 `groups_pages_test.dart`（群列表群名与成员数、勾选好友建群）、`group_chat_test.dart`（成员展示、邀请去重、退群确认）。 |
| AC-05 | 主题色、圆角、云朵装饰统一 | B | ✅ 通过 | `theme_test.dart`（浅/深色令牌）、`ui_audit_test.dart`（语义色对比度、导航栏解析、13 个页面 360×740 无溢出）；`docs/ui-audit.md` 记录模板对照与收口结论；原创应用图标（粉渐变底 + 白色云朵聊天气泡 + 三点，含自适应与 Android 13 单色主题图标）与页面转场/底部 Tab 切换动效见 Step 11~12（`page_transitions_test.dart`、`home_tab_transition_test.dart` 共 5 项），真机观感待用户手动确认。 |
| AC-06 | 组件库复用 ≥8 个 | B | ✅ 通过 | `core_widgets_test.dart` 覆盖 `PrimaryButton`、`AppTextField`、`UserAvatar`、`AppUnreadBadge`、`EmptyState`、`SectionTitle`、`CloudHeader`、`LoadingView`、`ErrorRetryView` 等 ≥8 个通用组件；`InAppBanner`、`MessageBubble` 等业务组件复用见 `docs/ui-audit.md`。 |
| AC-07 | 空态/加载态/错误态 | B/C/D | ✅ 通过 | `search_page_test.dart`（引导态/加载/错误重试/空结果）；`profile_pages_test.dart`（加载失败错误态并可重试）；`chat_history_ui_test.dart`（历史加载失败重试）；`core_widgets_test.dart`（`EmptyState`/`LoadingView`/`ErrorRetryView`）；空态接入 `empty_state.riv`。 |
| AC-08 | 小屏适配无溢出 | B | ✅ 通过 | `ui_audit_test.dart` 在 360×740 浅/深色下遍历 13 个关键页面（含登录、会话、聊天、联系人、群聊、搜索、个人、设置等），无 RenderFlex 溢出。 |
| AC-09 | 深色模式可读 | B | ✅ 通过 | `theme_test.dart`（深色令牌与浅色区分）；`ui_audit_test.dart`（浅/深关键语义色对比度均达 4.5:1、容器与导航栏解析）；`settings_page_test.dart`（跟随系统/浅色/深色切换与持久化）。 |
| AC-10 | WS 连接建立与鉴权 | A/C | ✅ 通过 | 服务端 `ws_test.dart`（`auth`→`auth.ok`、非法/缺失 Token 4001、5s 鉴权超时、重复 auth 校验、同账号顶替、心跳 4003、`presence` 广播）；客户端 `ws_client_test.dart`（认证帧、`auth.ok`、`AUTH_INVALID`、4002 不重连、心跳、退避重连）；烟测与临时库验证通过。 |
| AC-11 | 单聊消息 300ms 内到达 | A/C | ✅ 通过（自动化） | 服务端 `ws_message_test.dart` 断言发送者收 `msg.ack`、对端 300ms 内收 `msg.new`；客户端 `ws_chat_transport_test.dart`（`msg.send`/`msg.ack`/`msg.new`）。双机真人计时待用户按 `out/README.md` §4.3 复测。 |
| AC-12 | 断网重连与离线补拉 | A/C/D | ✅ 通过（自动化） | 服务端 `conversation_test.dart`/`read_test.dart`（`afterSeq` 增量补齐不重复）；客户端 `ws_chat_transport_test.dart`（断线重连触发 reconnects、`afterSeq` 分页补拉直至不足一页）、`local_message_repository_test.dart`（服务端补拉 `INSERT OR IGNORE` 去重）。真机断网 30s 复测见 `out/README.md` §4.5。 |
| AC-13 | 心跳与掉线检测 | A/C | ✅ 通过（自动化） | 服务端 `ws_test.dart`（`ping` 回传 `ts`、超 `idleTimeout` 4003 关闭）；客户端 `ws_client_test.dart`（每 20s 发 `ping`、重连退避 1/2/4/8s、连接状态流）；状态栏连接提示由 `WsConnectionBanner` 展示。真机断网识别待按 `out/README.md` §4.5 复测。 |
| AC-14 | 私聊发送/接收/状态 | C/D | ✅ 通过 | `ws_chat_transport_test.dart`（`msg.send`→`msg.ack`、`err.refId` 置失败、未连接抛错）；`chat_controller_hooks_test.dart`（发送/确认/失败/重试/接收落库钩子）；`chat_interaction_test.dart`（连续发送、失败重试保留原气泡、切换会话忽略旧结果）；`local_message_repository_test.dart`（sending→sent/failed 状态流转）。 |
| AC-15 | 群聊三人广播 | A/C | ✅ 通过（自动化） | 服务端 `ws_message_test.dart`/`group_test.dart`/`typing_test.dart`（群会话向其他在线成员推送、离线成员与局外人不受影响）；客户端 `group_chat_test.dart`（不同发送者展示、邀请/退群）；`image_message_test.dart` 与 `mock_connection_test.dart`（多人/群消息路由与排队）。三端真机同时接收待按 `out/README.md` §4.4 复测。 |
| AC-16 | 未读角标与清零 | C/D | ✅ 通过 | `unread_notifications_test.dart`（按会话计数、去重、清零、角标隐藏/数字/99+）；`ws_inbox_bridge_test.dart`（`msg.new` 进入收件箱累加未读、非当前会话横幅）；进入会话调用 `markRead` 清零（`chat_page.dart`/`chat_activity_provider.dart`）。 |
| AC-17 | 应用内横幅提示 | C | ✅ 通过 | `unread_notifications_test.dart`（横幅替换旧消息、点击打开对应会话并自动消失、当前会话不弹横幅）；`ws_inbox_bridge_test.dart`（非当前会话触发）；`InAppBanner` 接入 `bell.riv` 并支持点击跳转。 |
| AC-18 | 后台系统通知 | C | ⏳ 待真机手动验证 | 自动化已有：`unread_notifications_test.dart`（通知点击、拒绝/不可用仍加未读）、`ws_inbox_bridge_test.dart`（后台收到消息走本地通知、授权被拒保留角标）、`settings_page_test.dart`（通知权限入口与说明）；Android 通知插件真实授权/后台弹出/点击跳转需真机按 `out/README.md` §4.4 验证。 |
| AC-19 | 长列表滚动流畅 | C | ✅ 通过（组件级） | `chat_history_ui_test.dart`（1000 条消息按需构建、长文本换行、历史失败重试、退出忽略未完成请求）；真机帧率与键盘遮挡待用户按 `out/README.md` §4.4 复测。 |
| AC-20 | 本地持久化 | D/C | ✅ 通过 | `local_message_repository_test.dart`（乐观插入→ACK→补拉去重→按 seq 排序，**重开数据库仍保留**；queued 图片消息落库后更新）；`search_dao_test.dart`/`local_models` 校验本地表结构；sqflite 本地库路径由 `app_database.dart` 管理。 |
| AC-21 | 会话内搜索高亮与定位 | D/C | ✅ 通过 | `search_dao_test.dart`（会话内只返回当前会话消息并保留定位 id）；`search_page_test.dart`（聊天页高亮定位消息、`msgId` 传入、会话内搜索入口）；`chat_page.dart` 滚动定位与高亮。 |
| AC-22 | 全局搜索分组展示 | D | ✅ 通过 | `search_dao_test.dart`（消息/联系人/群聊三组、时间倒序、`%`/`_` 转义）；`search_controller_test.dart`（300ms 防抖、丢弃过期结果、空关键字清空、异常写入 error）；`search_page_test.dart`（分组高亮、点击消息跳转 `/chat/:convId?msgId=`）；路由 `/search` 已注册（`app_router.dart`）。 |
| AC-23 | 原创 Rive 资产 | D | ✅ 通过 | 4 个 `.riv`（`login_success`/`empty_state`/`send_delight`/`bell`）均由 OpenRive 0.2.14 从 blank 模板自制，含 `idle`/`action` 时间线、State Machine、trigger 输入与 click listener；`docs/rive/rive-projects.json` 记录工程 ID/编辑器 URL/状态机清单，全部通过 `diagnose_project`（`valid=true`、字节往返一致）。说明：未保留编辑器过程截图，以工程元数据与诊断记录为原创证据。 |
| AC-24 | 4 处 Rive 交互 | D+B/C | ✅ 通过 | `sonl_rive_integration_test.dart`（4 项：资源缺失降级占位、`EmptyState` 接入并点击 `poke`、`InAppBanner` 接入 `bell.riv` 换消息重新 `ring`、登录成功庆祝层读取触发并自动消失）；`docs/rive/README.md` 记录 4 处最终接入位置与输入名。 |
| AC-25 | 动画与业务状态联动 | D+B/C | ✅ 通过 | 登录成功→`LoginSM/play`（`login_page.dart` + `login_success_celebration.dart`）；发送成功（`msg.ack`/sent）→`SendSM/burst`（`chat_page.dart`/`MessageBubble`）；空态/搜索无结果→`EmptySM/poke`；收到新消息横幅→`BellSM/ring`。对应测试见 AC-24 及 `chat_interaction_test.dart`。 |
| AC-26 | release APK 真机安装 | D | ⏳ 待真机安装 | release APK 已重建成功：`out/app-release.apk`，74,017,629 字节（70.59MB ≤80MB），`apksigner` 验证 V2 签名通过（CN=Sonl/OU=SW1005，RSA 2048），主 Manifest 已含 `INTERNET`/`ACCESS_NETWORK_STATE`/`POST_NOTIFICATIONS`、`usesCleartextTraffic=true` 与 `roundIcon`；`aapt2` 确认 5 套 mipmap（含 `anydpi-v26`/`anydpi-v33` 自适应/单色图标），`libapp.so` 检出 `SonlPageTransitionsBuilder`/`AnimatedIndexedStack` 与 `API_BASE`；安装截图/启动结果/图标与转场观感待用户手动测试。 |
| AC-27 | 真机完整链路 | 全员 | ⏳ 待真机手动验证 | 自动化与烟测主链路通过（注册登录、单聊/群聊、未读、搜索、Rive、typing、图片、离线排队）；真机“登录→私聊→群聊→未读/通知→搜索定位→Rive”手动步骤见 `out/README.md` §4。 |
| AC-28 | 演示环境可复现 | A/D | ⏳ 待热点实测 | 服务端 `server/run.ps1`、`dart run tool/seed.dart`、`tool/smoke.dart`（本次 `SMOKE OK`）、`docs/deploy.md` 与 `out/README.md`（启动/防火墙/seed/换 IP 重打/排障）就绪；热点拓扑与真机连通待用户按 `out/README.md` 实测。 |
| AC-29 | 报告章节完整 | D | ✅ 通过 | [`docs/report.md`](report.md) 全部 10 节已定稿，无 `【待填】` 占位；覆盖项目概述、架构、协议 v1.1、功能实现、原创 Rive 证据、安卓部署与构建结果、分工工作量、四人反思与交付检查；`docs/worklog_D.md` 已追加至 2026-12-25。 |
| AC-30 | 源码包规范 | D | ✅ 通过 | `tool/package.ps1` 先 `flutter clean`，再打包 `app/`、`server/`、`docs/`、`README.md`、`LICENSE`、`.gitignore`；排除 `memory/`、`build/`、`.dart_tool/`、`.gradle/`、`.kotlin/`、`local.properties`、`key.properties`、`*.jks`、`*.db*`、`uploads/`、日志等并自检压缩包条目。最终版 `Sonl_src.zip`（文件数、字节数与 SHA-256 见 `out/README.md` §8）已重新打包并解压扫描无禁用项；包内含原创图标资源、转场与 Tab 动效代码与新增测试；解压后服务端 `dart pub get --offline`/`dart analyze` 0 issue/`dart run tool/seed.dart`/启动 health 200/`smoke.dart` `SMOKE OK`，客户端 `flutter pub get --offline`/`flutter analyze --no-fatal-infos --no-pub` 0 error/warning（16 条既有 info）。FTP 上传与回读待用户单独确认后执行。FTP 上传与回读待用户单独确认后执行。 |

## 遗留问题登记

| 日期 | 问题 | 影响 | 责任人 | 状态 |
|---|---|---|---|---|
| 2026-12-21 | `app/` 工程由 B 创建，D 的 DAO/搜索/Rive 代码尚未进入可编译工程 | D0~D4 无法 analyze | B | ✅ 已解决（代码已合入并通过 `flutter analyze/test`） |
| 2026-12-21 | 安卓真机打包与 FTP 上传需用户确认后执行 | D5/D7 | D | 部分解决：APK 已构建并放 `out/`；**真机测试改由用户手动执行**；FTP 上传待用户单独确认 |
| 2026-12-25 | 真机安装/主链路/后台通知/1000 条帧率/热点连通待实测 | AC-11、AC-13、AC-18、AC-19、AC-26、AC-27、AC-28 的最终真机结论 | 用户（D 提供 `out/README.md`） | ⏳ 待用户手动验证 |
| 2026-12-25 | 4 个原创 Rive 仅保留工程元数据/诊断记录，未保留编辑器过程截图 | AC-23 原创证据形式 | D | 已在证据栏如实说明（工程 ID/编辑器 URL/诊断结果可复核） |
| 2026-12-25 | `docs/report.md` 仍含 `【待填】` 占位；源码包尚未打包复验 | AC-29、AC-30 | D | ✅ 已解决（Step 9：报告补齐无占位；最终版 `Sonl_src.zip` 已生成并解压复验，服务端启动+烟测通过、客户端 analyze 0 error/warning；FTP 上传待用户确认） |
| 2026-12-25 | 本机 release 构建需覆盖 `PUB_HOSTED_URL`/`FLUTTER_STORAGE_BASE_URL` 并关闭 Kotlin 增量缓存 | 仅影响本机重新打包，不影响 APK 运行 | D | ✅ 已写入 `docs/deploy.md` 与 `out/README.md` |
