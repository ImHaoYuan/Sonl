# Sonl

基于 Flutter 的即时通信软件。

Sonl 由 Flutter 客户端与自建 WebSocket 服务端组成：登录后可与好友单聊、建群群聊，消息实时到达并带未读提示；支持图片消息与断网排队、聊天记录本地留存与搜索；关键交互由原创 Rive 动画承载；界面采用统一的粉色系圆角卡片风格。

> 当前进度（2026-12-25）：单人收尾 Step 0~13 已完成。服务端 A0~A7 + A3b + 图片上传 + `typing` 完成，`dart analyze` 0 issue、`dart test` **101 项通过**、烟测 `SMOKE OK`；客户端 B0~B7、C0~C7、D0~D4 + 图片/离线排队 + `typing` 完成，并完成原创应用图标（自适应 + Android 13 单色主题）与路由转场/底部 Tab 切换动效，`flutter test` **118 项通过**、`flutter analyze` 0 error/warning（16 条既有 info）；release APK 已重建（`out/app-release.apk`，70.59MB，V2 签名），源码包 `Sonl_src.zip` 已重新打包并解压复验；报告见 [docs/report.md](docs/report.md)。真机手动测试、FTP 上传与课堂彩排待用户执行/确认，手动测试流程见 [out/README.md](out/README.md)。

## 功能特性

- **账号**：注册、登录、自动登录、个人资料查看与编辑、设置（提示音/深色模式/通知权限/退出）
- **好友**：搜索用户、发送/处理好友申请、好友列表与实时在线状态
- **即时通信**：WebSocket 双向实时收发，断线自动重连、心跳、离线消息补拉、`typing` 输入状态
- **会话**：私聊、群聊（建群、邀请、退群）、发送状态与失败重发
- **图片与离线队列**：`POST /api/files` 上传（jpg/png/webp/gif，≤5MB，魔数校验）、本地缓存（去重/LRU）、断网排队与恢复后按序补发
- **消息提示**：未读角标、应用内横幅、Android 本地通知
- **记录与搜索**：本地 SQLite 持久化，会话内/全局搜索、关键字高亮与定位
- **原创 Rive 动画**：登录成功、空状态、发送惊喜、通知铃铛 4 处状态机交互
- **主题样式**：统一色板与组件库、深色模式、360dp 小屏适配
- **图标与动效**：原创粉色渐变云朵聊天气泡应用图标（旧版圆角/圆形 + Android 8+ 自适应 + Android 13 单色主题图标）；全局页面转场（淡入 + 轻微上移/缩放）与底部 Tab 切换交叉淡入淡出（保活页面状态）

## 技术栈

| 端 | 技术 |
|---|---|
| 客户端 | Flutter · Riverpod · go_router · dio · web_socket_channel · sqflite · image_picker · Rive |
| 服务端 | Dart · shelf · shelf_web_socket · sqlite3 · JWT |
| 平台 | Android 8.0+（真机部署演示） |

## 仓库结构

```
Sonl/
├─ app/            # Flutter 客户端
├─ server/         # Dart WebSocket 服务端（REST + WS + SQLite + 上传目录）
├─ docs/           # 全部项目文档（入口见 docs/index.md）
├─ tool/           # package.ps1 源码提交包脚本、generate_icon.py 应用图标生成脚本
├─ out/            # 本地交付物：app-release.apk + 手动测试 README（不入库）
├─ Sonl_src.zip    # 源码提交包（打包产物，不入库）
├─ README.md
└─ LICENSE
```

## 文档导航

完整文档总目录（每篇讲什么、给谁看、维护人、是否默认必读）见 **[docs/index.md](docs/index.md)**。最常用的入口：

| 文档 | 内容 |
|---|---|
| [docs/agent-context.md](docs/agent-context.md) | Agent/新人最小入口：当前状态、目录地图、任务路由表、常用命令 |
| [docs/steps.md](docs/steps.md) | 单人收尾实施清单：Step 0~13 状态、判据与执行记录 |
| [docs/requirements.md](docs/requirements.md) | 需求文档：评分映射、功能/非功能需求、页面清单、验收清单 |
| [docs/protocol.md](docs/protocol.md) | 通信协议与数据模型 v1.1（冻结，唯一真相源） |
| [docs/development.md](docs/development.md) | 开发文档：目录结构、启动方式、接口边界、规范、排障 |
| [docs/deploy.md](docs/deploy.md) | 安卓打包、权限/签名、局域网部署与源码包步骤 |
| [docs/acceptance.md](docs/acceptance.md) | 验收自测 AC-01~AC-30 与遗留问题 |
| [docs/report.md](docs/report.md) | 课程综合报告（定稿） |
| [out/README.md](out/README.md) | 真机手动测试流程、seed 账号、排障与换 IP 重打包 |
| [docs/handbook.md](docs/handbook.md) | 协作与演示手册、答辩问答与提交检查 |
| [docs/require.docx](docs/require.docx) | 课程期末考查方案原件 |

## 团队分工

| 部分 | 职责 |
|---|---|
| A 服务端与通信 | WebSocket 网关、鉴权、消息路由、离线补拉、文件上传、`typing`、落库、部署脚本 |
| B 框架与账号 | 工程骨架、主题与组件库、登录注册、个人页、好友/会话/群列表页、设置页 |
| C 聊天核心 | WS 客户端、会话页、私聊/群聊收发、未读提示、输入中/已读、图片与离线排队 |
| D 记录搜索 + Rive + 部署 + 报告 | 本地持久化与搜索、原创 Rive 资产与集成、安卓打包、验收、记忆与报告 |

## 开发进度

- [x] 需求文档、统一开发文档、四份分部步骤、逐日时间线
- [x] 通信协议冻结并增量升级至 v1.1（`docs/protocol.md`：REST / WebSocket 帧 / 文件上传 / 数据表）
- [x] 服务端 A0~A7 + A3b：账号鉴权、WS 网关、单聊、群聊、好友 REST、已读回执、seed、局域网部署、日志与异常加固、烟测（`dart test` 101 项通过）
- [x] 服务端图片上传（`POST /api/files`、`GET /api/files/:fileId`、`GET /files/:fileName`）与 `typing` 帧支持（3 秒自动补 `false`、断线/替换清理）
- [x] 客户端主体：框架账号（B0~B7：登录/注册/路由守卫/个人页/编辑资料/设置页/“我的”Tab）、聊天核心（C0~C7：真实 WS + 单聊/群聊 + 未读/横幅/通知 + `typing` + 图片消息/缓存/离线排队）、本地记录与搜索（D0~D3）、4 个原创 Rive 资产与 4 处业务集成（D4）；原创应用图标（自适应 + Android 13 单色）与页面转场/底部 Tab 切换动效；`flutter test` 118 项通过
- [x] 安卓 release 打包与复验（`out/app-release.apk` 70.59MB，本地 keystore V2 签名，含新图标与动效；`--dart-define=API_BASE` 注入）
- [x] 验收自测 AC-01~AC-30（自动化项全通过；真机项待用户手动验证）、综合报告定稿、`Sonl_src.zip` 打包与解压复验
- [ ] 待用户：真机手动测试（`out/README.md`）、FTP 上传与回读（`172.16.3.242 / upload_2907 / SW1005/教学班/`）、演示录屏与课堂彩排

## 快速开始

```powershell
# 服务端（默认监听 0.0.0.0:8080，局域网友好）
cd server
dart pub get
dart run tool/seed.dart        # 幂等 seed：demo1/demo2/demo3，口令均为 123456
dart run bin/server.dart

# 客户端（本机打包/运行；镜像与依赖源见 docs/deploy.md）
cd app
flutter pub get
flutter analyze
flutter test
flutter run --dart-define=API_BASE=http://<电脑IP>:8080

# release APK（产物复制到 out/app-release.apk）
flutter build apk --release --dart-define=API_BASE=http://<电脑IP>:8080
```

- 本机网络/镜像注意：`PUB_HOSTED_URL=https://pub.flutter-io.cn`、`FLUTTER_STORAGE_BASE_URL=https://storage.flutter-io.cn`（详见 `docs/deploy.md` 与 `out/README.md` 排障）。
- 源码提交包：`powershell -ExecutionPolicy Bypass -File tool\package.ps1`（先 `flutter clean`，自动排除敏感文件/本地库/上传目录并自检）。

## 许可

见 [LICENSE](LICENSE)。
