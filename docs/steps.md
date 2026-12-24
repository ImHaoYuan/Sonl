# Sonl 项目实施清单（总览）

> 课程：SW1005 Flutter 移动应用开发（2026-2027 第一学期期末考查）
> 演示：12/28、12/29 课堂（S104）；提交：12/27（周日）前，报告 + `flutter clean` 后源码包 → FTP `172.16.3.242` / `upload_2907` / `SW1005/教学班/`
> 团队：4 人（A 服务端与通信 / B 框架与账号 / C 聊天核心 / D 记录搜索+Rive+部署+报告）
> 历史明细：D1/D2 见 `docs/archive/steps-2026-12-21.md`；方案 B、D3 与 A 部分已完成明细见 `docs/archive/steps-2026-12-22.md`；逐日任务见 `docs/plan.md`。
> 维护规则：本文件只保留总览、待办与归档索引；**已完成步骤明细默认不加载**，仅在需要查历史时按需查阅 `docs/archive/`。

## 文档入口

- **全量文档目录**（每篇用途 / 读者 / 维护人 / 默认必读）：[`docs/index.md`](index.md)
- Agent / 新人最小入口：`docs/agent-context.md`
- 今天 / 接下来做什么：`docs/plan.md` 对应日期卡片
- 未完成步骤：`docs/steps_server.md`（A6、A7）与 `steps_core/chat/extras.md`
- 已完成明细归档（**默认不读**，仅查历史时按需打开）：
  - `docs/archive/steps-2026-12-21.md`：D1/D2、A0~A3 明细
  - `docs/archive/steps-2026-12-22.md`：方案 B（Step 11~17）、D3 A 部分（Step 18~23）、D3 收尾修复（Step 24~28）、A 部分已完成步骤明细

## 步骤总览

| Step | 对应阶段 | 内容 | 状态 |
|---|---|---|---|
| 0~4 | M0~M1 | 文档体系与协议冻结 + 服务端 A0~A3（账号/WS/单聊） | ✅ 2026-12-21 |
| 5 | M1 | 客户端骨架 + 登录 + 列表页（B0 ~ B5、C0 ~ C2） | ⏳ 待开始 |
| 6 | M2 | 群聊 + 未读提示 + 本地记录搜索（A4 ~ A5、C3 ~ C5、D0 ~ D2） | ⏳ 待开始 |
| 7 | M2 | 原创 Rive 资产与集成（D3 ~ D4） | ⏳ 待开始 |
| 8 | M3 | 局域网部署 + 真机 APK（A6、D5） | ⏳ 待开始 |
| 9 | M3 | 交互打磨、验收自测（C6 ~ C7、D6、A7） | ⏳ 待开始 |
| 10 | M4 | 报告、打包、FTP 提交与彩排（D7） | ⏳ 待开始 |
| 29 | D3 集成 | 合并 B/C/D 三个 PR 到本地 main | ✅ 2026-12-23 |
| 30 | D3 集成 | 基线验证并评估与预期一致性 | ✅ 2026-12-23 |
| 31 | DOC | 追加本次会话记忆（待授权） | ✅ 2026-12-23 |
| 32 | 集成修复 | 工程基线与依赖兼容修复 | ✅ 2026-12-23 |
| 33 | B3 | 网络层、模型、仓储与 Token | ✅ 2026-12-23 |
| 34 | B4 | 登录注册、自动登录与路由守卫 | ✅ 2026-12-23 |
| 35 | B2/B5 | 核心组件与会话列表主框架 | ✅ 2026-12-23 |
| 36 | B5/B7 | 好友群列表页与路由守卫初版 | ✅ 2026-12-23 |
| 37 | C0 | 真实 WebSocket 客户端与重连 | ✅ 2026-12-23 |
| 38 | C1/C2 | 单聊真实收发与失败重试 | ✅ 2026-12-23 |
| 39 | C3/C4 | 群聊与未读横幅通知接入 | ✅ 2026-12-23 |
| 40 | D1 | 本地落库与离线同步接入 | ✅ 2026-12-23 |
| 41 | D2 | 搜索页接线与定位测试 | ✅ 2026-12-23 |
| 42 | 集成收尾 | 阶段回归验证与文档同步 | ✅ 2026-12-23 |
| 43 | 文档目录 | 新建 `docs/index.md` 文档总目录 | ✅ 2026-12-23 |
| 44 | 文档导航 | 收敛 README/入口/步骤的重复导航 | ✅ 2026-12-23 |
| 45 | 文档标注 | 标注历史/专项文档并校验链接 | ✅ 2026-12-23 |
| 46 | 文档收尾 | 追加会话记忆并复核改动 | ✅ 2026-12-23 |
| 47 | 依赖修复 | 修复 Pub Cache 残包并重建依赖解析 | ✅ 2026-12-24 |
| 48 | PR 验证 | 临时副本验证 PR #4 | ✅ 2026-12-24 |
| 49 | PR 合并 | 合并 PR #4 到本地 main | ✅ 2026-12-24 |
| 50 | 文档收尾 | 同步 C5~C7 文档与记忆 | ✅ 2026-12-24 |
| 51 | A6 | 启动输出局域网地址 | ✅ 2026-12-24 |
| 52 | A6 | run.ps1 一键启动脚本 | ✅ 2026-12-24 |
| 53 | A6 | 服务端说明文档与联调 | ✅ 2026-12-24 |
| 54 | A7 | 统一请求日志中间件 | ✅ 2026-12-24 |
| 55 | A7 | 错误兜底与 WS 加固 | ✅ 2026-12-24 |
| 56 | A7 | 服务端烟测脚本 | ✅ 2026-12-24 |
| 57 | A7 | 验证与文档记忆收尾 | ✅ 2026-12-24 |
| 58 | A4+ | typing 帧服务端支持（可选） | ⏳ 待开始（本次未做，可选） |

## 已完成批次（已归档）

| Step | 对应阶段 | 内容 | 状态 |
|---|---|---|---|
| 11~17 | DOC | Agent 上下文优化（方案 B） | ✅ 2026-12-21（已归档） |
| 18~23 | D3 | A 部分：好友 REST / 群聊 / 已读 / seed | ✅ 2026-12-22（已归档） |
| 24~28 | D3 修复 | WS 重连 / 群主判断 / 格式化 / 文档同步 | ✅ 2026-12-22（已归档） |

> 以上批次的目标、涉及文件、完成判据与执行记录见 `docs/archive/steps-2026-12-22.md`；A0~A5 + A3b 的 `steps_server.md` 明细也已并入该归档。

## 分部步骤索引

| 部分 | 步骤文件 | 步骤数 | 对应评分 |
|---|---|---|---|
| A 服务端与通信 | `docs/steps_server.md` | 9（A0~A7 + A3b） | 及时通信 10、支撑私聊群聊与部署 |
| B 框架与账号 | `docs/steps_core.md` | 8（B0~B7） | 页面 10、样式 10 |
| C 聊天核心 | `docs/steps_chat.md` | 8（C0~C7） | 私聊群聊与提示 10 |
| D 记录搜索+Rive+部署+报告 | `docs/steps_extras.md` | 8（D0~D7） | 记录搜索 10、Rive 10、安卓 10、报告 10 |

## 里程碑（12/21 – 12/27）

> 逐日任务、分工、集成检查点与兜底见 `docs/plan.md`（D1~D8）。

| 日期 | 阶段 | 目标 |
|---|---|---|
| 12/21（一） | M0 | 选型、需求、契约冻结、文档体系；A0~A3 已提前完成 |
| 12/22（二） | M1 | 客户端骨架、注册登录、会话列表、单聊实时收发打通（B/C/D） |
| 12/23（三） | M2 | 建群、群广播、未读角标、应用内提示、好友 REST、记录搜索 |
| 12/24（四） | M2 | 本地库 + 搜索页、Rive 4 处集成、竖向切片 |
| 12/25（五） | M3 | release APK 真机跑通完整链路，服务端局域网可用 |
| 12/26（六） | M3 | 样式统一、异常路径、AC 清单全绿、20:00 封版 |
| 12/27（日） | M4 | 报告定稿、`flutter clean` 打包、FTP 上传、演示彩排 |

---

## 已完成计划（Step 29~31）

> 背景：已查到 3 个来自伙伴 fork 的开放 PR，均以 `cbe95bd` 为 base、与本地 `main` 无文件重叠、GitHub 标记 `mergeable=true`：
> - PR #1（B，`xiaoxinyyds6:feat/B-shell`）：Flutter 工程骨架 + 主题（B0~B1），仅新增 `app/` 与改 `docs/steps_core.md`。
> - PR #2（C，`B1gwisdom:member-c-chat`）：聊天页/群聊/未读通知（C0~C4），新增 `app/lib/core/notifications`、`app/lib/features/chat` 与 4 个测试；未改 pubspec/入口/路由。
> - PR #3（D，`zhoushangbing:feat/D-search-rive`）：本地库/搜索页/Rive 资产/部署与报告文档（D0~D4 部分），新增 `app/lib/data/local`、`app/lib/features/search`、`app/lib/rive`、`app/assets/rive`、`docs/*`、`tool/package.ps1` 并改 `docs/steps_extras.md`；未改 pubspec/入口/路由。
>
> 预检风险（验证时确认）：B 的 `app/pubspec.yaml` 要求 Dart `^3.13.7`，本机 Dart 为 3.13.2；C 需要 `flutter_local_notifications`，D 需要 `sqflite`/`path`/`path_provider`/`rive` 并注册 `assets/rive/`，两者均未加入 pubspec；三个模块均未接入 `main.dart`/`app.dart`/路由。

| Step | 目标 | 涉及文件 | 完成判据 |
|---|---|---|---|
| 29 | 按 B → C → D 顺序合并 PR #1/#2/#3 到本地 `main`，不推送远端 | 三个 PR 涉及的文件（`app/**`、`docs/steps_core.md`、`docs/steps_extras.md`、`docs/*`、`tool/package.ps1`）、`docs/steps.md` 状态列；记忆文件留到 Step 31 | 产生 3 个独立 merge commit（`--no-ff`），工作区干净；若冲突立即停止并汇报 |
| 30 | 做只读基线验证并评估“当前代码是否符合预期”：静态检查依赖/入口/路由/协议与预期缺口；在不改动仓库源码的前提下（必要时用临时副本）尝试 `flutter pub get`/`analyze`/`test` 并记录结果 | 只读检查仓库；临时副本仅放 `C:\Users\Administrator\AppData\Local\Temp\opencode\` | 输出验证结果与缺口清单（依赖、SDK 约束、路由/入口接入、模块完成度、文档状态一致性），给出结论与后续建议；不擅自修复 |
| 31 | 仅在用户同意后，按既有方式追加本次会话记忆并同步 `index.md` 当前状态/日期指针；不重构已有内容（除非用户明确要求优化） | `memory/2026-12-22.md`（追加）、`memory/index.md`（追加当日指针与同步状态）、`docs/steps.md` 状态列 | 记忆记录实际合并/验证结果；若用户未授权则跳过并保留状态说明 |

---

## D1~D3 补齐修复计划（待确认，2026-12-23 起，Step 32~42）

> 范围：**只补齐 B/C/D 按 `docs/plan.md` 在 D1~D3（12/21~12/23）应完成的量**，不把 D4~D7 的内容提前做完。
> 包含：B2 核心组件（先 3 个 + 页面所需）、B3、B4、B5 会话列表、好友/群列表与申请页、B7 初版路由守卫；C0 真实 WS、C1/C2 单聊真实收发、C3 群聊与群详情、C4 未读角标/应用内横幅/本地通知初版；D0/D1 本地落库同步、D2 搜索页可用与跳转定位、D3 已有 4 个 Rive 资产修复编译。
> 不包含（留到 D4 之后）：B6 个人/编辑资料/设置页、B7 完整打磨、C5 输入中/已读（P2）、C6/C7 打磨、D4 Rive 四处集成、D5 安卓打包、D6 验收、D7 报告提交、A6/A7。
> 执行边界：用户已确认授权直接修改 B/C/D 目录；版本策略按确认项执行（Riverpod 3.5.0 + D 搜索控制器 `legacy.dart`，`rive ^0.13.0`，SDK `^3.13.2`）；P0 优先，P2 不做，P1 简化或后置。

| Step | 目标 | 涉及文件 | 完成判据 |
|---|---|---|---|
| 32 | 工程基线与依赖兼容：SDK 放宽 `^3.13.2`；补 `flutter_local_notifications`/`sqflite`/`path`/`path_provider`/`rive ^0.13.0`/`web_socket_channel`；注册 `assets/rive/`；修复 D 搜索控制器 Riverpod legacy 导入与 Rive 版本文档 | `app/pubspec.yaml`、`app/pubspec.lock`、`app/lib/features/search/search_controller.dart`、`docs/rive/README.md` | 本机 `flutter pub get` 成功；`flutter analyze` 0 error；现有 17 项 `flutter test` 通过 |
| 33 | B3：按 `docs/protocol.md` 建客户端模型（User/Conversation/Message/FriendRequest 等）、dio `ApiClient`（Token 注入、401 处理、错误映射）、auth/user/friend/conversation 仓储与 `TokenStore` | `app/lib/core/network/**`、`app/lib/data/models/**`、`app/lib/data/repositories/**`、`app/lib/core/storage/**` | 模型/仓储可编译；基础单测通过；能调用本机 A 服务端 `/api/auth/login` 等接口 |
| 34 | B4：启动页、登录页、注册页、自动登录/退出；go_router 路由表与鉴权重定向，`main.dart`/`app.dart` 切 `MaterialApp.router` | `app/lib/features/splash/**`、`app/lib/features/auth/**`、`app/lib/core/router/app_router.dart`、`app/lib/app.dart`、`app/lib/main.dart` | 注册→登录→首页走真接口；错误口令有提示；杀进程重开保持登录；退出后不能回退进首页（AC-01） |
| 35 | B2 核心组件 + B5 主框架：主按钮/输入框/头像（及页面所需角标、空态等）、底部三 Tab、会话列表（倒序、最后消息、角标位、搜索入口） | `app/lib/core/widgets/**`、`app/lib/features/home/**`、`app/lib/core/router/app_router.dart` | 组件至少 3 个核心可用并套用主题令牌；登录后进入三 Tab；会话列表倒序展示；有加载/空/错误态（B2 剩余组件留 D4） |
| 36 | B5/B7 初版：联系人（好友列表+在线状态）、添加好友页、好友申请页、群聊列表/建群入口；好友搜索/申请/同意/拒绝/建群接 A 的 REST；深链未登录跳登录与空态 | `app/lib/features/contacts/**`、`app/lib/features/groups/**`、`app/lib/core/router/app_router.dart` | 搜用户→申请→同意→双方好友列表出现；群列表与建群可用；未登录访问深链跳登录；AC-02/03/04 基础可演示 |
| 37 | C0：`web_socket_channel` 真实 WS 客户端（连接、`auth`/`auth.ok`、心跳 20s、指数退避 1/2/4/8s、帧解析分发、连接状态 Provider） | `app/lib/core/ws/**`、`app/pubspec.yaml` | 登录后自动连本机服务端并收到 `auth.ok`；非法 Token 被拒；断网后自动重连；连接状态可在 UI 显示；单测覆盖帧解析/重连状态 |
| 38 | C1/C2：聊天页接真实数据与 `/chat/:convId` 路由；用真实 WS 传输替换 Mock，乐观发送 sending→ack→sent、失败可重发、重复 ACK 去重、接收追加；重连后 `afterSeq` 补拉 | `app/lib/features/chat/**`、`app/lib/core/router/app_router.dart` | 双端 demo 账号真实单聊 300ms 内出现；发送状态流转正确；断网发送失败可重发；重连补拉不重复（AC-11/14/12 基础） |
| 39 | C3/C4：群聊消息显示发送者昵称/头像；群详情（成员列表、邀请、退群）接 REST；未读角标（列表+Tab）进入清零、非当前会话应用内横幅可跳转；本地通知初版适配 | `app/lib/features/chat/**`、`app/lib/core/notifications/**`、`app/lib/features/groups/**`（与 B 协同） | 三端群聊消息均到；群成员/邀请/退群可用；未读正确累加与清零；非当前会话弹横幅并跳转（AC-15/16/17；AC-18 初版） |
| 40 | D1：`LocalMessageRepository` 接入 C 的发送/ACK/接收/重试/补拉链路；消息按 `clientMsgId` 幂等落库、按 `seq` 排序、未读/会话预览更新；清空会话按需最小实现 | `app/lib/data/repositories/local_message_repository.dart`、`app/lib/data/local/**`、`app/lib/features/chat/**`（C 接入点） | 收发消息写入 sqflite；重复消息不重复；断网重开/重连补拉历史完整（AC-20） |
| 41 | D2：搜索页接入 `/search` 路由与首页/会话入口；修复搜索控制器；分组展示消息/联系人/群、300ms 防抖、高亮、点击跳 `/chat/:convId?msgId=` 定位；补 DAO/搜索测试（可用 `sqflite_common_ffi` dev 依赖） | `app/lib/features/search/**`、`app/lib/data/local/dao/search_dao.dart`、`app/lib/core/router/app_router.dart`、`app/pubspec.yaml`（dev）、`app/test/**` | 关键字搜索出分组结果并高亮；点击定位到会话消息；D 侧单测通过（AC-21/22） |
| 42 | 阶段回归与文档同步：跑 `flutter analyze`/`flutter test`、`dart analyze`/`dart test`；启动服务端做 D1~D3 范围端到端检查；同步 `docs/steps_core.md`/`steps_chat.md`/`steps_extras.md` 状态、`agent-context.md`、`docs/rive/README.md`、`docs/local-search.md`；追加记忆并同步 `index.md` | 上述文档、`memory/2026-12-23.md`、`memory/index.md` | 测试/分析通过并留档；三端群聊、单聊、未读横幅、重开历史、搜索跳转按实际结果记录；文档状态与仓库一致；不优化既有记忆 |

---

## 文档导航优化计划（待确认，2026-12-23，Step 43~46）

> 目标：不移动、不改名现有文档，避免破坏课程材料与历史链接；只做“总目录 + 去重导航 + 边缘标注”，解决文档多、入口散、一眼看去乱的问题。
> 不做：删除文档、重写需求/协议/步骤正文、改变 `docs/archive/` 归档结构；如后续需要再单独出方案。

| Step | 目标 | 涉及文件 | 完成判据 |
|---|---|---|---|
| 43 | 新建文档总目录：按「入口导航 / 需求与契约 / 开发与实现 / 计划与步骤 / 交付与验收 / 专项说明 / 归档」分类，逐条说明每个 `.md` 讲什么、给谁看、何时更新、是否默认必读 | `docs/index.md` | 覆盖 `docs/` 及子目录全部 `.md`；含按角色/任务速查表；与 `docs/archive/` 关系说明清楚 |
| 44 | 收敛重复导航：总目录作为唯一全量导航，其余入口只保留最小指路，避免三处重复维护；同步修正 `README.md` 过期的进度快照 | `README.md`、`docs/agent-context.md`、`docs/steps.md` | README 文档导航指向总目录并保留核心入口；agent-context 引用总目录；steps 的「文档体系」表改为指向总目录；README 进度与 2026-12-23 现状一致 |
| 45 | 标注历史/专项文档：给历史跳转页加说明头，并在总目录归类；不移动、不改名；检查全部 Markdown 相对链接 | `docs/timeline.md`、`docs/index.md`（检查其他文档仅按需小修） | `timeline.md` 明确为“历史跳转页，仅防断链”；专项/交付/历史文档在目录中有清晰定位；相对链接检查无失效 |
| 46 | 收尾：追加本次会话记忆并同步索引；复核文档改动范围 | `memory/2026-12-23.md`、`memory/index.md` | 记录实际改动；`git diff --stat` 仅涉及计划内文件；是否优化记忆按用户明确指示（默认不优化） |

---

## PR #4 合并与 IDE 报错处理计划（待确认，2026-12-24，Step 47~50）

> 背景：
> - 开放 PR #4（C，`B1gwisdom:codex/c-chat-completion` → `main`）：1 个提交 `c3c13eb`，基于当前 `main`（`68b23ec`），仅改 `app/lib/core/ws/presence_handler.dart`、`app/lib/features/chat/**` 与新增 C 测试/验收文档，不改 pubspec/入口/路由；PR 自述 `flutter test` 86 项通过、`flutter analyze` 无 error/warning（仅 info）。
> - VS Code 红色报错根因：本机 Pub Cache（`C:\Users\Administrator\AppData\Local\Pub\Cache\hosted\mirrors.tuna.tsinghua.edu.cn%47dart-pub%47`）共 294 个包目录中 193 个目录只剩空文件夹、0 文件（含 `dio`/`flutter_riverpod`/`rive`/`sqflite`/`sqlite3`/`shelf_router` 等），而 `app/.dart_tool/package_config.json` 与 `server/.dart_tool/package_config.json` 仍指向这些残包，导致 `flutter analyze` 617 issues、`dart analyze` 976 issues（大量 `uri_does_not_exist`）。镜像源当前可访问（HTTP 200）。
> - 工作区现状：`app/windows/flutter/generated_plugin_registrant.cc` 与 `generated_plugins.cmake` 存在既有未提交改动（与本次 PR/报错无关），处理时保留，不擅自回滚。
> - 不包含：服务端 `typing` 协议实现、D4 Rive 其余三处集成、真机/安卓验收、无关重构。

| Step | 目标 | 涉及文件 | 完成判据 |
|---|---|---|---|
| 47 | 修复 Pub Cache 残包并重建依赖解析：仅删除 0 文件的残包目录，运行 `flutter pub get`（`app/`）与 `dart pub get`（`server/`），复核 lock 改动 | 本机 Pub Cache 残包目录、`app/.dart_tool/**`、`server/.dart_tool/**`、可能 `pubspec.lock`（无必要不改） | `flutter analyze` 与 `dart analyze` 均无 error（仅既有 info/warning）；依赖可正常解析；`pubspec.lock` 无非预期变更（如有则汇报） |
| 48 | 临时副本验证 PR #4：将 `pr/4` 导出到临时目录，执行 `flutter pub get`、`flutter analyze`、`flutter test`，并与 `main` 基线对比 | 仅临时目录 `C:\Users\Administrator\AppData\Local\Temp\opencode\pr4\**` | `flutter test` 全部通过（含 PR 新增 C 测试，预计 86 项）；analyze 无 error/warning（仅 info）；无回归；输出验证结论 |
| 49 | 合并 PR #4 到本地 `main`：`git merge --no-ff refs/remotes/pr/4`，如冲突立即停止汇报；合并后复跑 `app` 测试 | `app/lib/features/chat/**`、`app/lib/core/ws/presence_handler.dart`、`app/test/features/chat/**` | 产生 1 个 merge commit；工作区干净（除既有生成文件改动）；`flutter test` 全通过 |
| 50 | 文档与记忆收尾：更新 `docs/steps_chat.md`（C5~C7 状态与边界）、`docs/agent-context.md`、`docs/steps.md` 总览/执行记录；按确认追加 `memory/2026-12-24.md` 并同步 `memory/index.md` | 上述文档与记忆文件 | 文档与仓库实际一致；记忆记录实际结果；`git diff --stat` 仅涉及计划内文件 |

**需确认 / 拍板：**

1. 是否同意按 Step 47 清理 Pub Cache 中 0 文件的残包目录并重新 `pub get`（仅改本机缓存与 `.dart_tool`，不动仓库源码；镜像可访问）？
2. PR #4 合并后是否推送 `origin/main`（推送后 GitHub PR #4 会自动显示 merged 并关闭）？若不推送则仅保留本地 merge。
3. 是否同意本次按既有方式追加 `memory/2026-12-24.md` 并同步 `memory/index.md`？追加后是否需要优化记忆文件（默认不优化）？
4. `docs/steps_chat.md` 中 C5 是否按“已接入但 typing 发送默认关闭（服务端未支持）/等待 A 支持”记录；C6/C7 记为“自动化测试已覆盖，真机验证待 D5 联调”？

---

## A6/A7 服务端收尾与可选 typing 计划（待确认，2026-12-24，Step 51~58）

> 背景：服务端 A0~A5 + A3b 已上线并验证（`dart analyze` 0 issue、`dart test` 80 项通过、`dart format` 通过）；A 部分剩余 A6（局域网部署与联调）与 A7（加固、日志与演示保障）。`typing` 帧在协议 §4.1/§4.4 已定义但标记“未开始”，客户端 C5 发送由开关控制、默认关闭，待 A 支持。
> 范围：只改 `server/` 及与 A 状态相关的文档（`docs/steps.md`、`docs/steps_server.md`、`docs/agent-context.md`、`docs/development.md`、`docs/protocol.md`；不主动改 D 负责的 `docs/deploy.md` / `docs/report.md`）；不改客户端代码与协议字段语义。
> 验证边界：本机可验证 `0.0.0.0:8080` 监听、本机局域网 IP 的 health 请求、脚本启动、日志/错误/烟测/seed；手机浏览器访问与真机联调需手机或由用户确认后执行，防火墙放行命令需管理员权限。

| Step | 目标 | 涉及文件 | 完成判据 |
|---|---|---|---|
| 51 | A6 启动输出局域网信息：启动时打印监听地址、本机局域网 IPv4 的 health/WS 地址与防火墙放行提示；`ServerConfig` 保持默认 `0.0.0.0:8080`；拆出可测试的地址格式化函数 | `server/lib/network_info.dart`（新增）、`server/lib/config.dart`（按需）、`server/bin/server.dart`、`server/test/network_info_test.dart`（新增） | `dart analyze` 0 issue；新单测覆盖多网卡/无局域网地址/自定义端口的 URL 格式化；实际启动日志包含 `http://<局域网IP>:8080/api/health` |
| 52 | A6 提供 `server/run.ps1`：切到脚本目录、检查 `dart`、按需 `dart pub get`、启动服务端（可选 `-Seed` 先执行 seed）、出错暂停窗口保留提示 | `server/run.ps1`（新增） | PowerShell 语法解析通过；脚本实际启动服务端并打印局域网地址（可用带超时的后台启动验证）；双击运行出错时窗口不闪退 |
| 53 | A6 文档与联调：新增 `server/README.md`，写明 `run.ps1`/命令行启动、环境变量（`SONL_HOST/PORT/DB_PATH/JWT_SECRET/SONL_SEED_MESSAGE_COUNT`）、防火墙放行命令、手机访问 health 检查、真机/热点排查、seed 与演示账号、日志与统一错误码说明；同步 `docs/development.md` §3.2 指向 `server/README.md` 与 `docs/steps_server.md` A6 状态 | `server/README.md`（新增）、`docs/development.md`、`docs/steps_server.md` | 文档含完整启动/防火墙/验证命令；本机执行 `curl.exe --noproxy "*" http://<局域网IP>:8080/api/health` 返回 200；手机实测若当前无设备则如实标注待 D5/用户联调 |
| 54 | A7 请求日志中间件：记录每个 HTTP 请求的时间、方法、路径、状态码与耗时（毫秒）；异常路径同样记录；测试中可注入/捕获输出，避免刷屏 | `server/lib/middleware/logging_middleware.dart`（新增）、`server/lib/app.dart`、`server/test/logging_middleware_test.dart`（新增） | 单测验证成功/404/异常请求均输出含方法、路径、状态、耗时的日志；`dart analyze` 0 issue、`dart test` 全通过 |
| 55 | A7 错误兜底与 WS 加固：核对 REST 未知路径/非法 JSON/未预期异常均返回统一错误信封；WS 帧处理异常不导致连接/进程崩溃；`bin/server.dart` 增加进程级异常兜底与更明确的启动/端口占用错误提示 | `server/lib/middleware/error_middleware.dart`、`server/lib/ws/ws_gateway.dart`、`server/lib/ws/handlers/`（按需）、`server/bin/server.dart`、`server/test/error_handling_test.dart`（新增/并入既有测试） | 单测覆盖未预期异常返回 500 `INTERNAL`、WS 内部异常回 `err(INTERNAL)` 且连接可用；`dart analyze` 0 issue、`dart test` 全通过 |
| 56 | A7 服务端烟测脚本：新增 `server/tool/smoke.dart`，对运行中的服务端执行健康检查、demo 账号登录、WS `auth`/`ping-pong`、会话列表、单聊 `msg.send`→`ack`/`new` 等最小链路检查，失败返回非 0 并以 `SMOKE OK` 标示通过 | `server/tool/smoke.dart`（新增）、`server/README.md`（用法） | 本地启动服务端并 seed 后运行 `dart run tool/smoke.dart` 输出 `SMOKE OK` 且退出码 0；`dart analyze` 0 issue |
| 57 | A7 验证与收尾：复验 `dart run tool/seed.dart` 幂等生成 3 用户 + 1 群 + 50 条消息；运行 `dart format`、`dart analyze`、`dart test` 与烟测；更新 `docs/steps.md`/`docs/steps_server.md`/`docs/agent-context.md` 状态（A6/A7）；按确认追加 `memory/2026-12-24.md` 并同步 `memory/index.md`（是否优化默认否） | `server/**`（按前序步骤）、上述文档、`memory/2026-12-24.md`、`memory/index.md`（经确认） | 全量验证通过并留档；seed 重复执行新增消息为 0；文档状态与仓库一致；`git diff --stat` 仅涉及计划内文件 |
| 58 | （可选，待拍板）`typing` 帧服务端支持：校验成员身份，向会话内其他在线成员广播 `{convId, userId, typing}`；最后一次 `typing=true` 后 3 秒自动补发 `typing=false`，期间再次 `typing=true` 重置计时；连接关闭/替换时清理计时器；同步 `docs/protocol.md` 就绪状态与变更记录 | `server/lib/ws/handlers/typing_handler.dart`（新增）、`server/lib/ws/ws_gateway.dart`、`server/lib/app.dart`、`server/test/typing_test.dart`（新增）、`docs/protocol.md` | 单测覆盖非成员报错、广播给其他成员、3 秒自动 `false`、重复 `true` 重置计时、断开清理；`dart analyze` 0 issue、`dart test` 全通过；协议 `typing` 行改为“已上线” |

**需确认 / 拍板：**

1. 是否确认按 Step 51~57 执行 A6/A7，并顺带执行可选的 Step 58（`typing` 服务端支持，解锁 C5）？建议把 Step 58 一起做（范围小、有协议依据），若只想做 A6/A7 则跳过 Step 58。
2. 本机验证时是否需要我请管理员权限执行防火墙放行命令（`New-NetFirewallRule -DisplayName "Sonl 8080" ...`）？若不执行，我只写文档并验证本机回环/局域网 IP 访问，手机访问留待真机阶段。
3. 完成后是否提交本次改动（以及是否推送 `origin/main`）？记忆是否同意按既有方式追加 `memory/2026-12-24.md` 并同步 `memory/index.md`（追加后是否优化记忆文件，默认不优化）？

---

## 执行记录

- 2026-12-21：D1/D2（Step 3、4.1~4.4.5，含 A0~A3）完成 → 明细见 `docs/archive/steps-2026-12-21.md`。
- 2026-12-21：Agent 上下文优化（Step 11~17）完成 → 明细见 `docs/archive/steps-2026-12-22.md`。
- 2026-12-22：D3 A 部分（Step 18~23）完成；`dart analyze` 0 issue，`dart test` 78 项通过。
- 2026-12-22：D3 收尾修复（Step 24~28）完成；`dart analyze` 0 issue，`dart test` 80 项通过，`dart format` 通过。
- 2026-12-22：`docs/steps.md` 与 `docs/steps_server.md` 精简，已完成明细归档至 `docs/archive/steps-2026-12-22.md`。
- 2026-12-23：查询并合并 B/C/D 三个开放 PR（`dfd24fb`/`836f655`/`000e206`），完成只读与临时副本基线验证并追加记忆；未推送远端，集成缺口与后续方案见执行记录及 `memory/2026-12-23.md`。
- 2026-12-23：Step 32 完成：`app/pubspec.yaml` SDK 放宽 `^3.13.2`，补 `flutter_local_notifications`/`sqflite`/`path`/`path_provider`/`rive ^0.13.0`/`web_socket_channel` 并注册 `assets/rive/`；搜索控制器补 `legacy.dart`；`flutter pub get` 成功，`flutter analyze` 0 error（9 info/warning），`flutter test` 17 项通过。
- 2026-12-23：Step 33 完成：新增 `core/storage/token_store.dart`、`core/network/api_client.dart`/`error_mapper.dart`、`data/models/{user,friend_request,message,conversation}.dart`、`data/repositories/{auth,user,friend,conversation}_repository.dart` 与 `core/providers.dart`；新增 8 项单测（ApiClient Token 注入/401 清理/网络错误映射/模型解析）全部通过，`flutter analyze` 0 error。
- 2026-12-23：Step 34 完成：新增 `auth_controller.dart`、`splash_page.dart`、`login_page.dart`、`register_page.dart` 与 `core/router/app_router.dart`；`app.dart`/`main.dart` 切 `MaterialApp.router`；5 项认证/守卫 widget 测试通过（未登录跳登录、错误口令提示、登录进首页、退出后不可回退、自动登录）。
- 2026-12-23：Step 35 完成：新增 `core/widgets/` 8 个通用组件（PrimaryButton/AppTextField/UserAvatar/AppUnreadBadge/EmptyState/CloudHeader/SectionTitle/LoadingView+ErrorRetryView）；新增 `home_shell.dart`（底部三 Tab、搜索入口、退出登录）与 `conversation_list_page.dart`（倒序、最后消息、未读角标、下拉刷新、加载/空/错误态、本地缓存）；路由接入 `/search` 与 `/chat/:convId` 占位；新增组件与会话列表测试通过。
- 2026-12-23：Step 36 完成：实现联系人页（好友列表+在线状态+单聊入口）、添加好友页（防抖搜索+验证语弹窗+发送申请）、好友申请页（同意/拒绝/外发列表）、群列表页（群名+成员数）与建群页（群名+勾选好友）；路由接入 `/contacts/add`、`/contacts/requests`、`/groups/create`；调整主题 FilledButton 最小尺寸避免 ListTile trailing 溢出；新增 5 项好友/群聊 widget 测试，`flutter test` 42 项全过，`flutter analyze` 0 error（15 条既有 info/warning）。
- 2026-12-23：Step 37 完成：新增 `core/ws/{ws_frame,ws_socket,ws_client}.dart` 实现协议帧解析/编码、`web_socket_channel` 适配、`auth`/`auth.ok` 握手、20s 心跳、断线 1/2/4/8s 指数退避重连、`AUTH_INVALID`/`AUTH_REPLACED`（err 或 4001/4002）不重连；`providers.dart` 注入 `wsClientProvider`/`wsConnectionProvider`，`AuthController` 登录/自动登录连 WS、退出/Token 失效断开；HomeShell 顶栏显示实时连接状态；新增 10 项 WS 单测（帧解析 4 + 客户端 6），全量 `flutter test` 52 项通过，`flutter analyze` 0 error。
- 2026-12-23：Step 38 完成：新增 `WsChatTransport`（`msg.send`→`msg.ack` 等待、`msg.new`→`IncomingMessage`、重复 ACK 事件、`err.refId` 失败、断线失败待确认消息与重连事件）、`ChatHistorySync`（`afterSeq` 分页补拉）与 `ChatRoutePage`；`ChatMessage.fromProtocol` 转换协议消息；`ChatPage` 支持历史消息/控制器回调/WS 连接异常横幅；`/chat/:convId` 替换为真实聊天页；新增 5 项传输/补拉单测，全量 `flutter test` 57 项通过，`flutter analyze` 0 error。
- 2026-12-23：Step 39 完成：新增 `WsInboxBridge` 将全局 `msg.new`/`conversation.new` 解析为收件箱通知（群名/发送者解析、自己的消息忽略）；`ApiGroupRepository` 用 REST 接群详情的好友列表/邀请/退群；`ChatRoutePage` 加载会话元数据，群聊传入真实群成员与 `GroupRepository`，历史与实时消息带发送者昵称/头像，进入会话清零未读并上报已读；`App` 挂载 `InboxBannerHost` 实现非当前会话横幅跳转；`HomeShell` 消息 Tab 与 `ConversationListPage` 接入统一未读角标并清零；本地通知接 `AndroidNotificationBackend`，权限不可用时降级为角标；新增 4 项单测，全量 `flutter test` 61 项通过，`flutter analyze` 0 error（23 条 info）。
- 2026-12-23：Step 40 完成：`LocalMessageRepository` 接入 `ChatController` 发送/ACK/失败/重试/接收钩子与 `ChatRoutePage`（乐观落库、ACK 更新 seq/状态、失败标记、接收/补拉幂等写入、会话预览与未读更新、断网优先读本地历史）；`AppDatabase` 支持 `databasePath` 便于测试；`MessageDao.pageLocal` 已确认消息按 seq 升序、未确认消息排在末尾；新增本地仓储与控制器钩子单测 4 项；全量 `flutter test` 65 项通过，`flutter analyze` 0 error。
- 2026-12-23：Step 41 完成：`/search` 路由支持 `?q=&convId=`，聊天页工具栏新增会话内搜索入口、`/chat/:convId?msgId=` 高亮并滚动定位命中消息；搜索控制器内置 300ms 防抖、竞态丢弃与旧结果清空；搜索页修复清空按钮刷新、点击跳转保留返回栈并携带 `msgId`；新增 `sqflite_common_ffi` dev 依赖与搜索 DAO/控制器/页面 10 项单测；全量 `flutter test` 75 项通过，`flutter analyze` 0 error。
- 2026-12-23：Step 42 完成：`app` 全量 `flutter test` 75 项通过、`flutter analyze` 0 error（仅 info）；`server` `dart analyze` 0 issue、`dart test` 80 项通过；本地启动服务端并用临时脚本完成 E2E（demo1/2/3 WS `auth.ok`、单聊 ack/new、`clientMsgId` 幂等、群聊三方扇出、重登后 `afterSeq` 补拉、`msg.read` 广播、`beforeSeq` 分页，输出 `E2E OK`）；同步 `steps_core.md`/`steps_chat.md`/`steps_extras.md`/`agent-context.md`/`rive/README.md`/`local-search.md` 状态，追加 `memory/2026-12-23.md` 并同步 `memory/index.md`；未推送远端。
- 2026-12-23：D1~D3 范围补齐（Step 32~42）全部完成；D4~D7、B6/B7 完整打磨、C5 P2/C6/C7、A6/A7 留后续。
- 2026-12-23：文档导航优化（Step 43~46）完成：新增 `docs/index.md` 总目录（覆盖全部 21 篇 Markdown）；README/agent-context/steps/development 收敛到总目录并同步 README 现状；`timeline.md` 标注历史跳转页；相对链接校验 45 条 0 失效；追加记忆并同步 `memory/index.md`（未优化既有记忆）。
- 2026-12-24：Step 47 完成：清理本机 Pub Cache 中 193 个 0 文件残包目录并重新 `flutter pub get` / `dart pub get`；`app` `flutter analyze` 18 条 info（0 error/warning，退出码 1）、基线 `flutter test` 75 项通过；`server` `dart analyze` No issues；`pubspec.lock` 无变更。
- 2026-12-24：Step 48 完成：PR #4 导出临时副本验证，`flutter analyze` 18 条 info（0 error/warning）、`flutter test` 86 项通过（含 PR 新增 C 活动状态/历史分页/交互测试）。
- 2026-12-24：Step 49 完成：`git merge --no-ff refs/remotes/pr/4` 合并 PR #4 到本地 `main`（`3491142`），无冲突；合并后 `flutter test` 86 项通过、`flutter analyze` 18 条 info（0 error/warning）。
- 2026-12-24：Step 50 完成：同步 `docs/steps_chat.md` C5~C7 状态与边界、`docs/agent-context.md` 快照、`docs/steps.md` 总览与执行记录；追加 `memory/2026-12-24.md` 并同步 `memory/index.md`（未优化既有记忆）；推送 `origin/main`。
- 2026-12-24：Step 51 完成（A6）：新增 `server/lib/network_info.dart`（枚举非回环 IPv4 并格式化 health/WS 地址与防火墙提示）与 `server/test/network_info_test.dart`（5 项）；`bin/server.dart` 启动打印各网卡局域网地址；实测局域网 IP `http://10.190.35.92:8080/api/health` 返回 200；`dart analyze` 0 issue、单测 5 项通过。
- 2026-12-24：Step 52 完成（A6）：新增 `server/run.ps1`（UTF-8 BOM 兼容 Windows PowerShell 5.1；按需 `pub get`、支持 `-Seed`/`-NoPause`、出错暂停）；PowerShell 语法解析通过；实测脚本启动服务并打印局域网地址，health 返回 200。
- 2026-12-24：Step 53 完成（A6）：新增 `server/README.md`（启动、环境变量、防火墙命令、局域网/热点排查、seed、接口概览、错误码、日志/烟测、排障）；`docs/development.md` 链接服务端说明；`docs/steps_server.md` A6 标为完成（本机局域网 IP 验证通过，手机实测待真机联调）。
- 2026-12-24：Step 54 完成（A7）：新增 `server/lib/middleware/logging_middleware.dart` 并挂在全局最外层，记录时间/方法/路径/状态码/耗时（WS 升级记 101，异常记 500）；新增 3 项日志单测通过。
- 2026-12-24：Step 55 完成（A7）：`WsGateway` 对鉴权/帧处理/心跳收尾异常捕获并回 `err(INTERNAL)` 保持连接可用；`bin/server.dart` 增加 `runZonedGuarded` 进程级兜底与端口占用中文提示（实测退出码 1）；新增 `server/test/error_handling_test.dart` 3 项通过。
- 2026-12-24：Step 56 完成（A7）：新增 `server/tool/smoke.dart`（health、demo 登录、会话列表 seed 校验、双端 WS 鉴权、ping/pong、单聊 ack/new）；服务端运行中使用 `dart tool/smoke.dart`（避开 `dart run` 原生资产 `sqlite3.dll` 占用）实测 `SMOKE OK`、退出码 0，已写入 `server/README.md`。
- 2026-12-24：Step 57 完成（A7）：`dart format --set-exit-if-changed` 通过、`dart analyze` 0 issue、`dart test` 91 项通过；seed 复验两次（首次新增 50 条、二次新增 0 条，3 账号 + 1 群 + 50 条）；最终烟测 `SMOKE OK`；同步 `docs/steps_server.md` A7 与 `docs/agent-context.md`；追加 `memory/2026-12-24.md` 并同步 `memory/index.md`（未优化既有记忆）；未执行任何 adb 或防火墙命令。
- 2026-12-24：A 部分 A0~A7 + A3b 全部完成；可选 Step 58（`typing` 服务端支持）本次未做，留待后续确认。
