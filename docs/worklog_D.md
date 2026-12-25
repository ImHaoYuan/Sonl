# D 部分工作日志（记录搜索 + Rive + 部署 + 报告）

> 用于工作量评分与答辩佐证。按日期追加，不覆盖。

## 2026-12-21

- 克隆仓库并只读梳理 A/B/C/D 边界：确认 A 独占 `server/`、B 独占 `app/lib/core/` 与主要 features、C 独占 `core/ws` 与 `features/chat/`；D 仅写 `app/lib/data/local/`、`features/search/`、`assets/rive/`、`docs/report.md` 等。
- 读取考查方案文档与 `docs/steps_extras.md`，确认 D 评分覆盖：聊天记录保存与搜索 10、原创 Rive 动画 10、安卓部署 10、综合报告 10。
- 完成 D0~D2 代码：
  - `app_database.dart`：sqflite 建表 v1、三张本地表与索引、卸载可重建；
  - `message_dao.dart` / `conversation_dao.dart` / `search_dao.dart` / `local_models.dart`；
  - `local_message_repository.dart`：对 C 暴露消息落库与搜索接口；
  - `search_page.dart` / `search_controller.dart`：300ms 防抖、分组、高亮、跳转定位。
- 完成 D3/D4 资产与组件：
  - 用本机 OpenRive 0.2.14 的本地编辑接口从 blank 模板创建 4 个工程，导出 `login_success.riv`、`empty_state.riv`、`send_delight.riv`、`bell.riv`；
  - 每个工程含 idle/action 时间线、State Machine、trigger 输入与点击 listener；四个文件均通过 `diagnose_project`；
  - 新增 D 独占组件 `app/lib/rive/sonl_rive_view.dart`，支持计数触发与资源缺失降级。
- 完成部署与报告准备：`docs/deploy.md`、`tool/package.ps1`、`docs/acceptance.md`、`docs/report.md` 初稿、`docs/local-search.md`、`docs/rive/README.md`。
- 所有新增 Dart 文件通过 `dart format` 语法检查；未修改 A/B/C 任何文件。
- 待办：B 建好 `app/` 后补依赖与路由；C 接入本地仓储；真机打包与 FTP 上传需用户确认后执行。

## 2026-12-22

- 用 Rive 官方 Web Runtime 加载四个 `.riv` 做可视化验收，发现 OpenRive 默认字体不含 CJK 字形，内嵌中文文本被渲染成方块，且每个文件因内嵌字体膨胀到约 344 KB。
- 修复：从四个 OpenRive 工程中移除中文文本对象及对应关键帧，图形重新居中，重新导出并复验；四个 `.riv` 体积降至 1.3~2.5 KB，画面干净无乱码，`diagnose_project` 全部 `valid=true`，状态机/触发输入/listener 契约不变。
- 更新 `docs/rive/README.md` 与 `docs/rive/rive-projects.json`，明确「动画纯图形、文案由 UI 层提供」的设计约定；在工作区生成独立预览页 `rive-preview.html` 供直观查看。

## 2026-12-25

- 项目转为单人收尾：A/B/C/D 代码已合入 `main`（`05b28d7`）；完成文档重构（旧 `docs/steps.md` 归档为 `docs/archive/steps-2026-12-24.md`，新 `docs/steps.md` 为 Step 0~10 收尾清单）。
- 确认剩余 D 部分工作：D4 其余 3 处 Rive 集成（Step 3）、D5 权限/签名/release APK/真机验证（Step 7）、D6 验收自测（Step 8）、D7 报告/打包/提交（Step 9）；签名采用新生成 keystore（本地保存，不入库）。
- 完成 Step 1~4 收尾：补齐个人页/编辑资料/设置页与“我的”Tab、联系人实时在线、4 处 Rive 集成、主题令牌/深色模式/三态/360dp 适配；新增/更新 profile、settings、contacts、rive、ui_audit 等测试。
- 完成 Step 5 图片消息与离线排队：服务端升协议 v1.1（`POST /api/files`、`GET /api/files/:fileId`、`GET /files/:fileName`、`files` 表与上传校验/原子落盘）；客户端 `image_picker`、`ImageCacheService`（去重/5MB/LRU）、`FileRepository`、图片消息气泡/预览/重试与离线 `queued` 发送；服务端 94 项、客户端 112 项测试全通过。
- 完成 Step 6 typing：服务端新增 `TypingHandler`（成员校验/广播/3 秒自动补 `false`/重复 `true` 重置/断线清理），客户端移除开关默认发送 `typing` 帧；新增服务端 7 项与客户端 1 项测试，服务端 101 项、客户端 113 项测试全通过；协议状态改为“已上线”。
- 完成 Step 7 release 构建：补 Android 权限与 `usesCleartextTraffic`、`compileSdk 37`、core library desugaring、本地新 keystore 签名；解决 Pub 镜像路径 `%47` 导致 `rive_common` CMake 失败、引擎制品 404 与跨盘 Kotlin 增量缓存问题；成功生成 70.38MB `app-release.apk`（V2 签名校验通过，`API_BASE` 已注入）并放入 `out/`，写 `out/README.md` 手动真机测试流程；真机测试由用户手动执行，未运行 adb。
- 完成 Step 8 验收自测：逐项校准 `docs/acceptance.md` AC-01~AC-30 与 `app/test/features/chat/ACCEPTANCE.md`，复跑服务端 `dart analyze`/101 项 `dart test`/临时库烟测与客户端 `flutter analyze`/113 项 `flutter test` 全部通过；真机项与热点实测如实登记为待用户手动验证。
- 完成 Step 9 报告与打包：补齐 `docs/report.md` 全部章节并清除 `【待填】`；完善 `tool/package.ps1` 排除规则（`memory/`、`build/`、`.dart_tool/`、`.gradle/`、`.kotlin/`、`local.properties`、`key.properties`、`*.jks`、数据库/日志/上传目录等）并加压缩包内容自检；生成 `Sonl_src.zip`（277 个文件；最终字节数与 SHA-256 见 `out/README.md` §8），解压扫描无禁用文件，服务端 `dart pub get --offline`/`dart analyze`/seed/启动/健康检查/`smoke.dart` 返回 `SMOKE OK`，客户端 `flutter pub get --offline`/`flutter analyze --no-fatal-infos` 0 error/warning（16 条既有 info）；Step 10 文档校准后已重新打包以纳入最终版文档，并再次解压校验。更新 `docs/handbook.md` 演示与提交检查现状；FTP 上传与课堂彩排待用户执行/确认。
