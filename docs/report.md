# Sonl 即时通信软件期末考查综合报告

| 项目 | 内容 |
|---|---|
| 课程 | SW1005 Flutter 移动应用开发 |
| 学期 | 2026-2027 学年第一学期 |
| 团队 | 4 人：A 服务端与通信 / B 客户端框架与账号 / C 聊天核心交互 / D 记录搜索 + Rive + 部署 + 报告 |
| 报告状态 | 定稿（2026-12-25，单人统稿；代码/测试/构建结果为准） |
| 提交要求 | 报告电子版 + `flutter clean` 后源码包 → FTP `172.16.3.242` / `upload_2907` / `SW1005/教学班/`（上传待用户确认） |

> 说明：本报告按仓库实际代码、自动化测试、服务端烟测与 release 构建结果整理；真机手动测试与 FTP 上传的最终结果以 [`out/README.md`](../out/README.md) 和 [`docs/acceptance.md`](acceptance.md) 的待办/遗留问题登记为准，不臆造未执行的结果。

---

## 1. 项目概述

Sonl 是一款基于 Flutter 的即时通信应用，采用 **Flutter 客户端 + 自建 Dart WebSocket 服务端** 架构。项目以 `docs/protocol.md` v1.1 为唯一通信契约，覆盖账号体系、好友与群聊、实时消息、未读提示、本地记录与搜索、原创 Rive 动画、安卓 release 部署与演示。

核心功能：

- **账号与资料**：注册、登录、自动登录、Token 持久化、个人资料查看与编辑（昵称/签名/内置头像）、设置（提示音/主题三态/通知权限/退出登录）。
- **好友与群聊**：用户搜索、好友申请/同意/拒绝、好友列表实时在线状态、建群、邀请成员、退群与群主转移。
- **即时通信**：WebSocket 鉴权、心跳、断线重连、离线 `afterSeq` 补拉、`clientMsgId` 幂等去重、单聊/群聊发送状态与失败重试、`typing` 输入状态、已读进度。
- **图片消息与离线排队**：`POST /api/files` 上传（jpg/png/webp/gif，≤5MB，魔数校验）、图片缓存（文件名去重 + LRU）、离线排队发送、恢复后按序补发与失败重试。
- **消息提示**：未读角标与清零、应用内横幅（铃铛 Rive）、本地系统通知（Android 13+ 通知权限）。
- **记录与搜索**：SQLite 本地持久化、会话内/全局搜索、分组展示、关键字高亮与消息定位。
- **原创 Rive 动画**：登录成功、空状态、发送惊喜、通知铃铛 4 处状态机交互。
- **主题与适配**：统一粉色系色板/圆角/云朵装饰、组件库、深色模式、360dp 小屏适配。
- **图标与动效**：原创粉色渐变云朵聊天气泡应用图标（旧版圆角/圆形 + Android 8+ 自适应 + Android 13 单色主题图标）；全局页面转场（新页淡入 + 轻微上移/缩放、旧页淡出，返回约 220ms）与底部三 Tab 切换交叉淡入淡出（保活页面状态，隐藏页禁交互/语义/Ticker）。

**评分对应**：及时通信 10（A）、页面 10（B）、安卓部署 10（D）、私聊群聊与提示 10（C）、记录搜索 10（D）、Rive 10（D）、样式 10（B）、综合报告 10（D 汇总）、工作量 20（全员）。

## 2. 架构设计

```mermaid
flowchart LR
  subgraph Client[Flutter 客户端]
    UI[features/* 页面] --> Riverpod[Riverpod Provider]
    Riverpod --> Repo[Repository]
    Repo --> Api[dio REST]
    Repo --> WS[WebSocket 客户端 WsClient]
    Repo --> Local[(sqflite 本地库)]
    UI --> Rive[原创 Rive 动画组件]
    UI --> Cache[图片缓存 ImageCacheService]
  end
  subgraph Server[Dart 服务端]
    Rest[shelf REST 路由] --> Service[业务 Service]
    Gateway[WS 网关 WsGateway] --> Handlers[帧处理器 auth/msg/read/typing]
    Handlers --> Service
    Service --> DB[(SQLite)]
    Service --> Uploads[(data/uploads 图片目录)]
  end
  Api --> Rest
  WS --> Gateway
  Cache --> Uploads
```

分层约定：

- 客户端 `lib/core/` 为公共层（配置、网络、WS、主题、通用组件、通知、缓存）；`lib/data/` 为模型、本地库与仓储；`lib/features/` 按 `auth/chat/contacts/groups/home/profile/search/settings` 拆分；`lib/rive/` 为 Rive 包装组件。
- 服务端 `lib/rest/` 与 `lib/ws/` 只做协议解析、校验与分发；业务集中在 `lib/services/`（auth/friend/conversation/message/file）；`lib/db/` 负责建表与 seed；`lib/http/` 提供统一信封、异常处理、日志中间件与 multipart 解析。
- 通信边界：REST 负责 CRUD 与分页/补拉，WS 负责实时推送与低延迟收发；同一消息在本地以 `clientMsgId` 做唯一键，服务端以 `messages.client_msg_id` 做幂等键。

## 3. 通信协议说明

协议全文与字段/错误码/校验规则见 [`docs/protocol.md`](protocol.md)（v1.1，2026-12-25 增量：文件上传与图片消息；并登记 `typing` 上线）。

### 3.1 统一约定

- REST 成功 `{ "data": ... }`，失败 `{ "code": "ERROR_CODE", "message": "中文提示" }`；HTTP 状态码覆盖 400/401/403/404/409/500。
- 除 `/api/health`、`/api/auth/register`、`/api/auth/login`、`/files/<fileName>` 外均需 `Authorization: Bearer <token>`。
- JWT 为 HS256，载荷 `{sub, username, iat, exp}`，有效期 7 天；口令使用加盐慢哈希（PBKDF2-HMAC-SHA256，随机 16 字节盐），数据库不存明文。
- WS 端点 `/ws`，首帧 5 秒内必须发送 `auth`；统一帧信封 `{t, id?, ts, d}`。

### 3.2 WebSocket 帧

| 方向 | 帧 | 作用 |
|---|---|---|
| C→S / S→C | `auth` / `auth.ok` / `err` | 鉴权、错误回传（`err.refId` 关联请求 `id`）、顶替通知 `AUTH_REPLACED` |
| C→S / S→C | `ping` / `pong` | 客户端每 20 秒心跳；服务端每 10 秒扫描，超过 60 秒无帧以 4003 关闭 |
| C→S / S→C | `msg.send` / `msg.ack` / `msg.new` | 发送消息、给发送者确认、给会话内其他在线成员广播 |
| C→S / S→C | `msg.read` | 已读进度上报与广播 |
| C→S / S→C | `typing` | 输入状态；服务端 3 秒自动补发 `false`，重复 `true` 重置计时，断线/顶替清理计时器 |
| S→C | `presence` | 好友上下线实时状态 |
| S→C | `friend.request` | 新申请、同意/拒绝结果推送 |
| S→C | `conversation.new` | 新建/被拉入会话或群 |

消息处理关键点（`server/lib/services/message_service.dart`、`server/lib/ws/handlers/message_handler.dart`）：校验参数与成员身份→单聊检查好友关系→按 `clientMsgId` 幂等（重复只重发 `msg.ack`，不重复推送 `msg.new`）→会话内 `seq = max+1` 单调递增→事务写入消息与更新 `last_msg_at`→向除发送者外的在线成员逐个推送。离线成员上线后按 `afterSeq` 分页补拉（`limit=100`，直到不足一页），客户端以 `clientMsgId`/`id` 去重。

### 3.3 文件与图片消息（v1.1）

- `POST /api/files`（需登录）：`multipart/form-data` 字段 `file`；仅 `jpg/jpeg/png/webp/gif`，校验扩展名、Content-Type、文件头魔数与 ≤5MB（总请求体上限 5MB+64KB）；先写临时文件再原子改名落盘 `server/data/uploads/`，写入 `files` 表并返回 `UploadedFile {fileId, url, name, size, mime, createdAt}`。
- `GET /api/files/:fileId`（需登录）返回元数据；`GET /files/:fileName`（免登录）仅允许严格匹配 `file_<16hex>.<ext>` 且表中有记录/文件存在，返回图片二进制与 `Cache-Control: public, max-age=86400`，防止路径穿越与枚举。
- 图片消息 `type=image` 的 `content` 为上传返回的 `/files/...` 相对地址或 http(s) 图片地址；客户端 `Env.resolveUrl` 按 REST origin 补全，缓存按 URL 文件名去重并设置 LRU 上限。

### 3.4 就绪状态

REST 与 WS 帧已全部上线；`docs/protocol.md` §3.1、§4.1 的状态列均为“已上线”，§8 变更记录登记了 v1.1 的文件上传、图片消息与 `typing` 状态更新。

## 4. 功能实现

### 4.1 账号、好友与页面（B）

**页面与路由**（`app/lib/core/router/app_router.dart`）：

- 认证：`/login`（登录 + 成功 Rive 动画）、`/register`；
- 主框架 `/home` 三个 Tab：消息、联系人、我的（底部导航）；
- 消息：会话列表 `/home`、聊天页 `/chat/:convId`、群聊列表 `/groups`、全局搜索 `/search`；
- 联系人：`/contacts`、添加好友 `/contacts/add`、好友申请 `/contacts/requests`；
- 个人：`/profile`、编辑资料 `/profile/edit`、设置 `/settings`。

**实现要点**：

- Token 持久化与 401 失效清理（`core/network/api_client.dart`、`core/storage/`），自动登录与路由守卫（`features/auth/auth_controller.dart`）。
- 会话列表按最后消息时间倒序、未读角标、最后消息预览（图片显示 `[图片]`）、点击带名称跳转。
- 联系人页监听 `chatActivityProvider.presence` 实时覆盖 REST 快照，断线回退 REST。
- 个人页/编辑资料：`PATCH /api/me` 只提交修改字段以支持清空签名/头像；`AuthController.updateCurrentUser` 同步聊天页/联系人/会话显示；设置页持久化提示音、三态深色模式、通知权限说明与退出登录。
- 样式与适配：`core/theme/` 语义色令牌与 `ThemeExtension`，深浅色对比度 ≥4.5:1；统一圆角、云朵装饰与通用组件库（按钮/输入框/头像/角标/空态/标题/云朵头/加载/错误重试/横幅/气泡 ≥8 个）；`ui_audit_test.dart` 在 360×740 浅/深色下遍历 13 个关键页面无溢出。详细对照结论见 [`docs/ui-audit.md`](ui-audit.md)。

**验证证据**：`smoke_test.dart`（未登录/错误口令/登录成功/退出不可回退/自动登录）、`profile_pages_test.dart`、`settings_page_test.dart`、`contacts_pages_test.dart`、`groups_pages_test.dart`、`conversation_list_test.dart`、`core_widgets_test.dart`、`theme_test.dart`、`ui_audit_test.dart`。

### 4.2 聊天核心与消息提示（C）

**单聊/群聊收发**：

- `features/chat/ws_chat_transport.dart`：连接 `WsClient.frames`，发送 `msg.send` 并按 `refId`/`clientMsgId` 匹配 `msg.ack`/`err`，把 `msg.new` 转为收到的消息；重连成功后通知上层，触发 `ChatHistorySync` 按 `afterSeq` 分页补拉。
- `features/chat/chat_controller.dart`：本地先插入 `sending` 气泡，收到 ack 置 `sent`，失败置 `failed` 可重试且保留原消息 ID；发送前检查连接，未连接时进入 `queued` 排队，连接恢复后按序发送（任一失败即停止，保留其余排队）。
- `features/chat/chat_page.dart`：消息列表、输入栏、历史加载、失败重试、会话内搜索定位、已读上报、typing 输入状态节流发送（2 秒节流、停止 3 秒后补发 `false`）、收到成功触发 `send_delight.riv`；对话内支持图片选择/上传/发送与离线排队提示。
- 图片消息：`core/files/image_cache_service.dart` 按 URL 文件名缓存/并发去重/5MB 上限/LRU 清理；`MessageBubble`/`GroupMessageBubble` 展示占位、失败降级与点击重试、点击预览大图。
- `typing`：服务端新增 `TypingHandler`（成员校验、广播、3 秒自动补 `false`、断线/替换连接清理）；客户端移除开关默认发送 `typing` 帧，`TypingNotifier` 3 秒本地超时清空。

**消息提示**：

- 未读：`ChatInbox` 按会话计数、去重、进入会话清零；`AppUnreadBadge` 展示数字与 99+；会话列表角标同步。
- 应用内横幅：`InAppBanner` 非当前会话收到 `msg.new` 时展示，点击跳转对应会话并自动消失；接入 `bell.riv`（换消息重新 `ring`）。
- 系统通知：`LocalNotifier` + `AndroidNotificationBackend`（`flutter_local_notifications`），授权被拒或不可用时仍保留未读角标；通知点击携带会话 ID 跳转。
- 连接状态：`WsClient` 状态流驱动顶部连接提示，断线重连按 1/2/4/8 秒退避。

**验证证据**：`ws_chat_transport_test.dart`、`chat_controller_hooks_test.dart`、`chat_interaction_test.dart`、`chat_activity_test.dart`、`chat_activity_provider_test.dart`、`image_message_test.dart`、`mock_connection_test.dart`、`unread_notifications_test.dart`、`ws_inbox_bridge_test.dart`、`inbox_demo_test.dart`、`chat_history_ui_test.dart`、`group_chat_test.dart`。

### 4.3 本地持久化与搜索（D）

**实现位置**：`app/lib/data/local/`、`app/lib/data/repositories/local_message_repository.dart`、`app/lib/features/search/`。

- 本地表：`messages_local`、`conversations_local`、`contacts_local`（`app_database.dart` 建表/索引，卸载可重建）；消息以 `client_msg_id` 为唯一键去重，按 `seq` 排序。
- 状态流转：本地先写 `status=sending` → 收到 `msg.ack` 更新正式 `id/seq/createdAt` 并置 `sent` → 失败置 `failed` 可重发；离线排队使用 `queued` 状态与 `MessageDao.insertQueued`，恢复发送时更新为 `sending`；图片消息保留 `type=image` 与 `content=url`。
- 接收/补拉：`msg.new` 与 `afterSeq` 结果统一 `upsertFromServer`（`INSERT OR IGNORE` 幂等去重）；断网重开仍可从本地库读取历史。
- 分页：上滑按 `beforeSeq` 读本地库，不依赖网络；历史请求失败可重试且不把列表滚回底部，退出页面忽略未完成请求。
- 搜索：300ms 防抖（`SearchController`）；全局分组为消息/联系人/群聊，每组最多 50 条；会话内只搜当前会话；关键字做 `%`/`_` 转义后 `LIKE` 匹配并高亮；点击消息跳 `/chat/<convId>?msgId=<msgId>` 定位并高亮。
- 性能：1000 条消息使用按需构建（`ListView.builder`）与长文本换行处理，`chat_history_ui_test.dart` 覆盖组件级测试；真机帧率与键盘遮挡列入手动测试清单。

**验证证据**：`local_message_repository_test.dart`（含重开数据库仍保留、queued 图片消息落库）、`search_dao_test.dart`、`search_controller_test.dart`、`search_page_test.dart`、`chat_history_ui_test.dart`。

### 4.4 服务端与通信（A）

**实现位置**：`server/lib/`。

- 入口 `bin/server.dart`：加载 `ServerConfig.fromEnv()`（支持 `SONL_HOST/SONL_PORT/SONL_DB_PATH/SONL_UPLOADS_DIR/SONL_JWT_SECRET`），初始化 SQLite、`SonlApp`，监听失败/流错误处理；启动打印局域网访问地址与防火墙提示（`network_info.dart`）。
- REST：`rest/auth_routes.dart`、`friend_routes.dart`、`conversation_routes.dart`、`file_routes.dart`；统一信封与异常兜底（`http/`）、请求日志中间件（方法/路径/状态码/耗时）、JSON 解析错误统一 400。
- WS：`ws/ws_gateway.dart` 负责连接生命周期（5 秒鉴权超时、同账号顶替 4002、心跳 4003、好友 `presence` 广播）、帧校验与分发；处理器拆分为 `auth_handler.dart`、`message_handler.dart`、`read_handler.dart`、`typing_handler.dart`。
- 服务层：`auth_service.dart`（注册/登录/JWT/资料）、`friend_service.dart`（搜索/申请/同意拒绝/删除）、`conversation_service.dart`（单聊/群聊/成员/未读）、`message_service.dart`（消息校验/幂等/seq/推送/分页/补拉/已读）、`file_service.dart`（上传校验/落盘/查询/静态读）。
- 数据库：`db/schema.dart` 定义 users/friendships/friend_requests/conversations/conversation_members/messages/files 等表与索引，建表幂等；`db/seed.dart` 生成演示账号 demo1/demo2/demo3（口令 123456）、互为好友、3 个单聊 + 1 个三人群聊、50 条历史消息，支持 `SONL_SEED_MESSAGE_COUNT` 幂等扩容。
- 工具与保障：`server/run.ps1`、`tool/seed.dart`、`tool/smoke.dart` 烟测（健康检查→登录→会话→WS 收发→补拉/已读等），以及 15 个测试文件共 101 项测试覆盖鉴权、好友、群聊、消息、已读、文件、typing、异常处理、日志、网络信息与 seed。

**验证证据**：`dart analyze` 0 issue；`dart test` 101 项全通过；临时库启动服务端后 `dart tool/smoke.dart` 输出 `SMOKE OK`；接口完整列表见 `docs/protocol.md` §3.1。

## 5. 原创 Rive 动画说明（D）

使用本机 OpenRive 0.2.14 从 blank 模板新建四个工程，图形、时间线、状态机、触发条件均为自定义，未使用官方/示例动画。每个文件包含 `idle` 循环时间线、`action` 一次性时间线、State Machine、trigger 输入与点击 listener；动画为纯图形、文案由 UI 层提供（避免 OpenRive 默认字体缺少 CJK 字形导致方块字并减小体积）。

| 文件 | 场景 | 状态机 | 触发输入 | 接入位置 |
|---|---|---|---|---|
| `app/assets/rive/login_success.riv` | 登录成功 | `LoginSM` | `play` | `features/auth/login_page.dart` + `login_success_celebration.dart`（首页短暂播放，冷启动自动登录不触发） |
| `app/assets/rive/empty_state.riv` | 空状态 | `EmptySM` | `poke` | `core/widgets/empty_state.dart`（聊天/搜索等空态，支持点击 `poke`） |
| `app/assets/rive/send_delight.riv` | 发送惊喜 | `SendSM` | `burst` | `features/chat/chat_page.dart`（发送成功/ack 触发） |
| `app/assets/rive/bell.riv` | 通知铃铛 | `BellSM` | `ring` | `core/notifications/in_app_banner.dart`（每次新横幅/换消息触发） |

原创证据：四个 `.riv` 均通过 OpenRive `diagnose_project`（`valid=true`、字节往返一致）；工程 ID、编辑器 URL、状态机/属性/时间线清单记录在 [`docs/rive/rive-projects.json`](rive/rive-projects.json)；制作与接入说明见 [`docs/rive/README.md`](rive/README.md)。`SonlRiveView` 支持自定义 `fallback`、资源缺失/状态机异常降级占位，测试环境跳过原生解码避免缺少 `rive_common` 时崩溃。未保留编辑器过程截图（已在验收费遗留问题中如实登记，以工程元数据、编辑器 URL 与诊断记录作为可复核证据）。

**验证证据**：`app/test/rive/sonl_rive_integration_test.dart` 4 项（资源缺失降级、EmptyState `poke`、InAppBanner 换消息 `ring`、登录庆祝层触发与消失）。

## 6. 安卓部署与演示（D）

**环境**：Flutter 3.47.2、JDK 26、Android SDK（compileSdk 37、build-tools 37.0.0、NDK 30.0.16138531 本机安装 + 自动补装 NDK 28.2/25.1）、服务端 Dart shelf 监听 `0.0.0.0:8080`。

**release 构建配置与修复**：

- `app/android/app/src/main/AndroidManifest.xml`：补 `INTERNET`、`ACCESS_NETWORK_STATE`、`POST_NOTIFICATIONS`，开启 `android:usesCleartextTraffic="true"`（局域网 HTTP 演示必需）。
- `app/android/app/build.gradle.kts`：`compileSdk = 37`（`flutter_local_notifications 23.2.0` 要求）、开启 core library desugaring 并引入 `desugar_jdk_libs:2.1.4`、release 读取 `app/android/key.properties` 使用本地 keystore 签名（缺失时兜底 debug，仅本地）、Kotlin JVM 17。
- 本地签名：`keytool` 生成新 keystore `app/android/sonl-release.jks`（别名 `sonl`，RSA 2048）与 `key.properties`，均被 `.gitignore` 忽略，不入库。
- 构建环境问题与解决：清华 Pub 镜像路径含 `/dart-pub` 导致缓存目录含 `%47`，使 `rive_common` 的 CMake/ninja 构建失败 → 改用 `PUB_HOSTED_URL=https://pub.flutter-io.cn` 并同步 `app/pubspec.lock`；清华 Flutter 存储镜像缺少当前引擎制品 → 改用 `FLUTTER_STORAGE_BASE_URL=https://storage.flutter-io.cn`；C:/D: 跨盘 Kotlin 增量缓存报错 → `gradle.properties` 设 `kotlin.incremental=false`。

**实际构建结果**：

- 命令：`flutter build apk --release --dart-define=API_BASE=http://10.190.35.92:8080`
- 产物：`out/app-release.apk`，74,017,629 字节（70.59MB，≤80MB）
- 签名校验：`apksigner verify` 通过（APK Signature Scheme v2，1 个签名者，证书 `CN=Sonl, OU=SW1005, O=Sonl, L=Local, ST=Local, C=CN`，RSA 2048）
- API 地址注入：`lib/arm64-v8a/libapp.so` 中可检出 `http://10.190.35.92:8080`
- 图标与动效（2026-12-25 Step 11~13 重建）：原创图标由 `tool/generate_icon.py` 生成，覆盖 5 套密度 `ic_launcher`/`ic_launcher_round`/`ic_launcher_background`/`ic_launcher_foreground`/`ic_launcher_monochrome` 与 `mipmap-anydpi-v26|v33` 自适应/单色 XML，Manifest 写入 `roundIcon`；APK 内 13 个图标 PNG 与生成文件字节一致，`aapt2` 确认 5 个 mipmap 条目及 `anydpi-v26`/`anydpi-v33` 配置；3 个 ABI 的 `libapp.so` 均检出 `SonlPageTransitionsBuilder`、`AnimatedIndexedStack`；`flutter analyze` 0 error/warning（16 条既有 info）、`flutter test` 33 个文件 118 项全通过。
- SHA-256：`1ABE88087A8B01E456097ECFCC8451FBAC7387988BAFC44B8434C1F84C9F9F35`

**演示与手动测试**：

- 服务端：`cd server; dart pub get; dart run tool/seed.dart; dart run bin/server.dart`（监听 8080，启动日志打印局域网地址与防火墙提示）；防火墙放行 8080；健康检查 `http://<IP>:8080/api/health`。
- 真机测试按用户要求由用户手动执行：完整流程（服务端启动、seed 账号、安装 APK、通知/图片/离线排队/typing/断网重连/Rive/常见问题与换 IP 重打包）见 [`out/README.md`](../out/README.md)。
- 演示网络首选手机热点：电脑连热点 → `ipconfig` 获取热点网段 IP → 用 `--dart-define=API_BASE=http://<IP>:8080` 重打 APK → 手机浏览器先验证 health → 多端登录验证。若校园网 AP 隔离，使用手机热点兜底；建议提前录制 3 分钟完整链路视频备份。
- 当前状态：release APK 已产出并放入 `out/`；真机安装、完整链路、热点连通、后台通知与帧率结论待用户手动验证（见 `docs/acceptance.md` 遗留问题表）。

## 7. 分工与工作量

| 角色 | 成员 | 主要交付 | 完成情况与量化证据 |
|---|---|---|---|
| A 服务端与通信 | 成员 A（服务端与通信） | WebSocket 网关、鉴权、消息路由、离线补拉、文件上传、typing、日志/加固/seed/烟测 | A0~A7 + A3b 全部实现；`server/` 15 个测试文件 **101 项全通过**，`dart analyze` 0 issue，烟测 `SMOKE OK`；协议 v1.1 维护与变更记录 |
| B 客户端框架与账号 | 成员 B（客户端框架与账号） | 工程骨架、主题组件、登录注册、个人/设置、会话/联系人/群/搜索页面与深色/360dp 收口 | B0~B7 全部实现；`flutter test` 118 项通过中的 smoke/profile/settings/contacts/groups/conversation/widgets/theme/ui_audit 等用例；`docs/ui-audit.md` 对照记录 |
| C 聊天核心交互 | 成员 C（聊天核心交互） | WS 客户端、会话页、单聊/群聊收发、未读/横幅/通知、typing、图片消息与离线排队 | C0~C7 全部实现；`flutter test` 118 项通过中的 chat/ws/image/unread/history/group 等用例；`app/test/features/chat/ACCEPTANCE.md` 自查表 |
| D 记录搜索 + Rive + 部署 + 报告 | 成员 D（记录搜索 + Rive + 部署 + 报告） | 本地 SQLite 持久化与搜索、4 个原创 Rive、样式/离线排队单人收尾、安卓打包部署、验收与综合报告 | D0~D4 + 单人收尾 Step 0~13（含原创应用图标与页面切换动效、APK 重建）；本地/搜索/Rive/图标动效测试通过；release APK 70.59MB 签名通过；验收表 AC-01~AC-30 逐项证据；本报告与源码打包脚本 |

说明：报告不虚构成员真实姓名；提交前可由各成员在封面/反思处自行替换为本人姓名。工作量评分依据为提交记录、每日工作日志与答辩情况；D 的工作日志见 [`docs/worklog_D.md`](worklog_D.md)，其余角色工作见 `docs/archive/`、git 提交记录与 `docs/steps.md` 执行记录。

## 8. 个人总结反思

### 成员 A（服务端与通信）

本次负责服务端与通信，核心体会是“协议先行让并行开发成为可能”。在动手前先把 REST 信封、WS 帧、幂等键、排序规则和表结构写进 `docs/protocol.md`，并约定任何字段变更必须升版本通知全员，B/C/D 才能各自按契约推进。实现中遇到的关键问题包括：同账号重连时要先登记新连接再清理旧连接，避免向好友误播离线 `presence`；消息发送必须按 `clientMsgId` 在单事务内完成幂等判断与 `seq` 分配，重复请求只重发 `msg.ack` 而不重复推送；`typing` 的 3 秒自动补发需要在断线或替换连接时清理计时器，否则会向其他成员发送幽灵状态。加固阶段补齐了统一异常信封、请求日志、WS 未预期异常兜底、启动链路与 `tool/smoke.dart` 烟测。回头看，测试覆盖比“接口写完”更重要：101 项服务端测试基本覆盖了错误路径和并发边界，后续新增图片上传与 typing 也能在同一套真库/临时库测试上快速回归。不足是对真机弱网与防火墙环境的实际验证依赖用户手动完成，文档中对部署参数的说明仍需保持与实际环境同步。

### 成员 B（客户端框架与账号）

B 部分承担了 Flutter 工程骨架、主题与通用组件、账号体系及主要页面。最有价值的经验是先把“公共层”收紧：`ApiClient` 统一解包 `data` 信封、注入 Token、把 401 转成登录失效回调；路由守卫与 Token 持久化决定了冷启动与退出登录是否可靠；`core/theme` 用语义色令牌与 `ThemeExtension` 管住页面颜色，避免各页各写一套色值。收尾阶段补齐了个人页、编辑资料、设置页和底部“我的”Tab，并处理了两个容易忽略的同步问题：修改资料只提交变动的字段才能支持清空签名/头像；更新后要让会话列表、联系人、聊天页同时刷新。样式收口时用 360×740 的浅/深色全页面遍历测试检查溢出与对比度，比逐个肉眼翻页更可靠。反思不足：前期有些页面依赖 mock 数据，接口字段变化时需要回头同步模型与测试；少量 `flutter analyze` 的 lint info（如初始化形参、directive 排序）未全部清零，后续应在提交前把 info 也当作待清理项。

### 成员 C（聊天核心交互）

C 部分负责 WS 客户端、会话页、单聊/群聊收发、提示与后续图片/离线排队。最大的收获是把“发送状态机”和“重连补拉”当成一个整体设计：本地先乐观插入 `sending`，收到 `msg.ack` 才写正式 `id/seq` 并置 `sent`；`err.refId` 要与请求 `id` 对应，失败重试保留原 `clientMsgId` 才能让服务端幂等去重；重连成功后按 `afterSeq` 分页补拉，并以 `clientMsgId` 在本地去重，才能做到不丢不重。提示链路要区分“当前会话/非当前会话/后台”：当前会话不弹横幅，非当前会话触发应用内横幅并播放铃铛 Rive，后台走本地通知且授权被拒时仍保留未读角标。后期增加的图片消息需要把上传、缓存、占位、失败重试与离线 `queued` 串起来，难度主要在异步释放与快速切换会话时忽略过期结果。测试上 `ws_chat_transport_test`、`image_message_test`、`unread_notifications_test` 等帮助发现了帧消费顺序和快速失败未捕获问题。不足是 Android 后台通知与长列表帧率只能在真机验证，当前以组件测试与手动测试清单覆盖，后续需要根据真机反馈继续调优。

### 成员 D（记录搜索 + Rive + 部署 + 报告）

D 部分覆盖本地记录与搜索、4 个原创 Rive、样式与图片/离线排队收尾、安卓打包部署、验收与报告。前期在 B/C 尚未合入时先把本地表结构、搜索契约和 Rive 状态机输入写成文档，使后续接入不必反复改接口；搜索上把 `%`/`_` 转义、300ms 防抖、过期结果丢弃、分组限制与 `msgId` 定位做进 DAO/Controller 测试，避免只靠页面手测。Rive 方面用 OpenRive 从空白模板搭建四个工程并逐个诊断，过程中发现默认字体缺 CJK 字形导致内嵌中文显示方块且体积膨胀，于是改成“动效纯图形、文案由 UI 层提供”，导出体积降到 1~5KB，同时把 4 处业务触发全部接入并补集成测试。后期单人收尾还补齐了个人/设置页、联系人实时在线、图片消息与离线排队、typing 与发布配置。部署阶段最大的教训是“环境问题也是交付问题”：镜像路径中的 `%47`、引擎制品缺失、跨盘 Kotlin 缓存都会让看起来就绪的工程打不出 release，必须把修复写进 `docs/deploy.md` 与 `out/README.md` 才能复现。目前 release APK 70.59MB 已生成并放入 `out/`，签名校验通过；收尾阶段还补齐了原创应用图标（旧版/自适应/Android 13 单色）与全局页面转场、底部 Tab 平滑切换（测试增至 33 个文件 118 项）并重建 APK；真机测试与 FTP 上传由用户后续完成，报告中已如实登记未完成项与证据边界。

## 9. 交付清单

- [x] `app/` Flutter 客户端源码（`flutter clean` 后由 `tool/package.ps1` 打包）
- [x] `server/` 服务端源码
- [x] `docs/report.md` 综合报告（已补齐占位）
- [x] release APK（`out/app-release.apk`，70.59MB，本地 keystore 签名，含原创图标与页面切换动效，已复制到 `out/`）
- [ ] 演示录屏备份（待用户真机演示时录制，建议 3 分钟完整链路）
- [x] 4 个原创 `.riv` 资产与制作记录（`app/assets/rive/`、`docs/rive/`）
- [x] 源码包 `Sonl_src.zip` 已由 `tool/package.ps1` 生成并解压复验（已排除 `memory/`、`build/`、`.dart_tool/`、`key.properties`、`*.jks`、数据库与上传目录；解压后 `dart pub get --offline` + 启动 / `flutter pub get --offline` + `flutter analyze` 通过）
- [ ] 源码包 `Sonl_src.zip` 与报告电子版经 FTP 上传到 `172.16.3.242 / upload_2907 / SW1005/教学班/` 并回读核对（**FTP 上传需用户单独确认后执行**）
- [ ] 真机手动测试按 `out/README.md` 执行并回填截图/结论（安装、主链路、通知、热点等）

## 10. 验收与测试证据索引

- 验收自测表（AC-01~AC-30 逐项状态与证据）：[`docs/acceptance.md`](acceptance.md)
- 服务端测试：`server/test/` 15 个文件、101 项；最近复跑：`dart analyze` 0 issue、`dart test` 101 项全通过、临时库烟测 `SMOKE OK`。
- 客户端测试：`app/test/` 33 个测试文件、118 项；最近复跑：`flutter analyze` 0 error/warning（16 条既有 info）、`flutter test` 118 项全通过。
- Rive 资产与原创记录：[`docs/rive/README.md`](rive/README.md)、[`docs/rive/rive-projects.json`](rive/rive-projects.json)
- 部署与构建记录：[`docs/deploy.md`](deploy.md)、[`out/README.md`](../out/README.md)
- 样式/主题对照：[`docs/ui-audit.md`](ui-audit.md)
- 协议契约：[`docs/protocol.md`](protocol.md) v1.1
- 实施过程与执行记录：[`docs/steps.md`](steps.md)
