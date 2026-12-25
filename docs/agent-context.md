# Sonl Agent 上下文入口

> 先读本文件，再按「任务 → 最小必读」只读所需章节，勿通读全部文档。进度看 `docs/steps.md` 与 `memory/index.md`；规则见 `AGENTS.md`。

## 现状快照（2026-12-25 收尾）

- 技术栈：Flutter 客户端 `app/` + Dart shelf 服务端 `server/`。原 4 人分工（A 服务端 / B 框架账号 / C 聊天 / D 搜索+Rive+部署+报告）的代码已全部合入 `main`（`05b28d7`），**2026-12-25 起由单人完成剩余工作**；Step 0~13 已完成（含原创应用图标、路由转场与底部 Tab 切换动效、APK 重建与交付物同步），待用户执行真机手动测试、FTP 上传与课堂彩排。
- 服务端 `server/`：A0~A7 + A3b + 图片上传 + `typing` 全部完成——账号鉴权（JWT/PBKDF2）、WS 网关/心跳（5s 鉴权、同账号顶替 4002、60s 空闲 4003、同账号重连不误广播离线 `presence`）、单聊/群聊 `msg.send→ack/new`（`clientMsgId` 幂等、`seq` 单调）、`msg.read`、好友 REST + `friend.request`、建群/成员管理 + `conversation.new`、消息分页/`afterSeq` 补拉、`POST /api/files` + `GET /api/files/:fileId` + `GET /files/:fileName`（jpg/jpeg/png/webp/gif、Content-Type、魔数、≤5MB、原子落盘 `server/data/uploads/`、`files` 表）、`typing`（成员校验、广播、3 秒自动补 `false`、重复 `true` 重置、断线/替换清理）；A6 启动打印局域网地址、`server/run.ps1`、`server/README.md`；A7 请求日志、REST/WS 异常兜底、进程级保护、`server/tool/smoke.dart`；`db/seed.dart` 为 demo1/2/3 互为好友 + 3 单聊 + 1 三人群 + 50 条历史（`SONL_SEED_MESSAGE_COUNT` 幂等扩容）。基线：`dart analyze` 0 issue、`dart test` **101 项通过**、烟测 `SMOKE OK`、`dart format` 通过。
- 客户端 `app/`：B0~B7（框架/主题令牌/组件库/登录注册/自动登录/路由守卫/会话/好友/群/申请/建群/搜索、个人页 `/profile`、编辑资料 `/profile/edit`、设置页 `/settings`、底部“我的”Tab、深色三态与 360dp 适配）、C0~C7（真实 WS/重连/心跳、单聊/群聊收发与失败重试、`typing` 默认启用、已读/在线、未读角标/应用内横幅/本地通知、历史分页与千条消息、发送成功 `send_delight.riv`、图片消息上传/缓存/预览/失败重试、断网离线提示与 `queued` 排队发送）、D0~D4（本地 SQLite 持久化、`/search` 分组高亮与 `msgId` 定位、4 个原创 `.riv` 且 4 处业务均接入）全部完成；Step 11~12 完成原创应用图标（粉渐变底 + 白色云朵聊天气泡 + 三点；旧版圆角/圆形 + 自适应 + Android 13 单色主题图标，`tool/generate_icon.py` 可重复生成）与页面动效（`core/router/sonl_page_transitions.dart` 全局转场、`core/widgets/animated_indexed_stack.dart` 底部三 Tab 保活切换）。基线：`flutter test` **118 项通过**（33 个测试文件）、`flutter analyze` 0 error/warning（16 条既有 info）。
- 交付物：`docs/protocol.md` **v1.1** 为唯一通信契约（文件上传 + 图片消息 + `typing` 已上线）；`docs/report.md` 定稿无占位；`docs/acceptance.md` AC-01~AC-30 已校准（自动化项通过，真机项标待用户手动验证）；`docs/deploy.md` 记录实际权限/签名/构建排障；`out/app-release.apk`（74,017,629 字节 / 70.59MB，V2 签名，SHA-256 `1ABE88087A8B01E456097ECFCC8451FBAC7387988BAFC44B8434C1F84C9F9F35`，`API_BASE=http://10.190.35.92:8080`，含新图标与动效）与 `out/README.md`（手动真机测试流程）就绪；`Sonl_src.zip`（文件数、字节数与 SHA-256 见 `out/README.md` §8）已重新打包并解压复验。
- 文档状态：`docs/steps.md` 为 Step 0~13 收尾清单（全部完成/待用户项注明）；旧总清单归档在 `docs/archive/steps-2026-12-24.md`；四份 `steps_*.md` 为“已完成基线 + 收尾交接”；`docs/plan.md` 为原排期参考，不再是执行依据。加载记忆默认只读本文件 + `memory/index.md` + 当日 `memory/2026-12-25.md`。

## 目录速查

- `server/`：Dart 服务端——`bin/`、`lib/{rest,ws,services,models,db,middleware,http}/`、`lib/ws/handlers/{auth,message,read,typing}_handler.dart`、`lib/rest/file_routes.dart`、`lib/services/file_service.dart`、`test/`（15 个测试文件 101 项）、`tool/{seed.dart,smoke.dart}`、`run.ps1`、`README.md`。
- `app/`：Flutter 客户端（分层见 `docs/development.md` §2/§6；`lib/core/{theme,router,network,storage,widgets,ws,notifications,files}`、`lib/features/{splash,auth,home,contacts,groups,chat,profile,settings,search}`、`lib/data/{models,repositories,local}`、`lib/rive/`、`assets/rive/`、`test/` 33 个测试文件 118 项）；新增 `core/router/sonl_page_transitions.dart`、`core/widgets/animated_indexed_stack.dart` 与 `android/app/src/main/res/mipmap-anydpi-v26|v33/` 自适应/单色图标资源；本地签名 `android/key.properties` + `android/sonl-release.jks`（已 gitignore，不入库）。
- `docs/`：全部项目文档——完整分类与说明见唯一全量目录 `docs/index.md`；`protocol.md` 为唯一真相源；归档默认不加载。
- 根目录：`README.md`、`LICENSE`、`AGENTS.md`（本地规则，已 gitignore）、`memory/`（本地记忆）、`tool/package.ps1`、`tool/generate_icon.py`、`out/`（本地 APK 与测试说明，不入库）、`Sonl_src.zip`（打包产物，不入库）；`app/`、`server/`。
- 真机手动测试：见 `out/README.md`；**不要执行任何 adb 命令**（用户已明确真机测试手动完成；若确有需要必须先单独告知并获明确同意）。

## 任务 → 最小必读

| 任务 | 先读 | 再按需 |
|---|---|---|
| 任何开场 | 本文件 + `memory/index.md` | `docs/index.md`（按任务查文档）、当日 `memory/YYYY-MM-DD.md` |
| 剩余工作 / 下一步做什么 | `docs/steps.md` | 对应 `steps_*.md`（基线摘要）、`docs/requirements.md` §5/§9 |
| 真机手动测试 / 换 IP 重打 | `out/README.md` | `docs/deploy.md` §3~§6 |
| 服务端接口/WS | `docs/protocol.md` §1~§4 + 相关 `server/` 代码 | 协议 §5~§6、`docs/development.md` §4.3 |
| 改协议/模型 | `docs/protocol.md` 全文 | 更新协议版本与变更记录，同步 `docs/steps.md` |
| 客户端框架/UI | `docs/development.md` §2/§4.2/§6/§7 + `docs/steps_core.md` | `docs/requirements.md` §5、`docs/ui-audit.md` |
| 聊天核心 | `docs/protocol.md` §4 + `docs/steps_chat.md` | `docs/development.md` §4.2 |
| 搜索/Rive/安卓/报告 | `docs/steps_extras.md` + `docs/development.md` §8 | `docs/local-search.md`、`docs/rive/README.md`、`docs/deploy.md`、`docs/report.md`、`docs/acceptance.md` |
| 源码包复验 / 提交 | `tool/package.ps1` + `docs/deploy.md` §7 | `docs/handbook.md` §4（FTP 上传需先告知并取得同意） |
| 历史细节（按需） | `docs/archive/`（默认不加载） | `memory/archive/` |

## 常用命令

```powershell
cd server
dart pub get; dart analyze; dart test
dart run tool/seed.dart        # 幂等 seed：demo1/2/3，口令 123456
dart run bin/server.dart       # 0.0.0.0:8080，默认 DB data/sonl.db
dart tool/smoke.dart           # 服务端运行时（需先 seed）；或设 SONL_SMOKE_BASE
curl.exe --noproxy "*" http://127.0.0.1:8080/api/health

cd app
$env:PUB_HOSTED_URL = 'https://pub.flutter-io.cn'
$env:FLUTTER_STORAGE_BASE_URL = 'https://storage.flutter-io.cn'
flutter pub get; flutter analyze; flutter test
flutter build apk --release --dart-define=API_BASE=http://<电脑IP>:8080
```

- 本机验证用 `curl.exe --noproxy "*"` 访问 `127.0.0.1`；构建镜像/跨盘 Kotlin 缓存等坑见 `docs/deploy.md` §3 与 `out/README.md` §6。
- 源码包：`powershell -ExecutionPolicy Bypass -File tool\package.ps1`（先 `flutter clean`，自动排除 `memory/`、`build/`、`.dart_tool/`、签名、数据库、上传目录等并自检）。

## 红线

- 协议冻结：契约以 `docs/protocol.md`（v1.1）为准，修改须记录版本与变更；如新增接口/字段须同步客户端与服务端。
- 改任何文件前先方案 + 等确认；禁止未经告知执行 adb 命令；`memory/` 规则见 `AGENTS.md`；FTP 上传/联网安装等先说明并取得确认。
- 可信度：代码与测试 > `docs/protocol.md` > `docs/steps.md` > `steps_*.md` / 历史文档。
- 已完成步骤明细已归档，不默认读入上下文；只在用户要求或排查历史时查阅 `docs/archive/`。
