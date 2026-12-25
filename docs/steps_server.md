# A 部分：服务端与通信 — 基线摘要与交接

> 负责人：A（原分工）；2026-12-25 起由单人收尾并完成收尾工作。
> 原清单与历史明细：`docs/archive/steps-2026-12-24.md`、`docs/archive/steps-2026-12-22.md`（默认不读）。
> 当前状态与执行记录见 [`docs/steps.md`](steps.md)；接口字段以 [`docs/protocol.md`](protocol.md) v1.1 为准；真机手动测试见 [`out/README.md`](../out/README.md)。

## 已完成基线（2026-12-25）

| Step | 内容 | 状态 |
|---|---|---|
| A0 | 服务端骨架与健康检查 | ✅ 2026-12-21 |
| A1 | 账号体系与 Token 鉴权（JWT/PBKDF2） | ✅ 2026-12-21 |
| A2 | WebSocket 网关与心跳（5s 鉴权、4001/4002/4003、presence） | ✅ 2026-12-21 |
| A3 | 单聊消息路由与落库（`clientMsgId` 幂等、`afterSeq`） | ✅ 2026-12-21 |
| A3b | 好友关系 REST 与 `friend.request` 推送帧 | ✅ 2026-12-22 |
| A4 | 群聊与成员管理（建群/成员增删/群主转移/`conversation.new`） | ✅ 2026-12-22 |
| A5 | 离线补拉与已读回执（`msg.read` 广播、`afterSeq`） | ✅ 2026-12-22 |
| A6 | 局域网部署：启动打印局域网地址、`server/run.ps1`、`server/README.md` | ✅ 2026-12-24（手机实测待用户按 `out/README.md` 验证） |
| A7 | 加固、日志与演示保障：请求日志、REST/WS 异常兜底、进程级保护、`server/tool/smoke.dart` | ✅ 2026-12-24 |
| 收尾·Step 5 | 图片上传：`POST /api/files`、`GET /api/files/:fileId`、`GET /files/:fileName`、`files` 表、类型/Content-Type/魔数/≤5MB 校验、原子落盘 `data/uploads/`；协议升 v1.1 | ✅ 2026-12-25 |
| 收尾·Step 6 | `typing` 帧：`TypingHandler` 成员校验/广播/3 秒自动补 `false`/重复 `true` 重置/断线替换清理；接入 `WsGateway`，协议状态改“已上线” | ✅ 2026-12-25 |

当前验证基线：`dart analyze` 0 issue、`dart test` **101 项通过**（15 个测试文件）、临时库 seed + 启动 + `dart tool/smoke.dart` 输出 `SMOKE OK`；seed 为 3 账号 + 3 单聊 + 1 三人群 + 50 条历史（幂等）。

## 收尾交接结论

| 项 | 状态 | 说明 |
|---|---|---|
| `typing` 服务端支持（原可选 Step 58） | ✅ 2026-12-25（Step 6） | 协议 §4.1/§4.4 已更新为“已上线”，测试覆盖错误码/广播/自动补 false/断线清理 |
| 图片上传与静态访问（v1.1） | ✅ 2026-12-25（Step 5） | 路由、服务、表结构、测试与协议变更记录齐备 |
| 手机访问服务端 health / 真机网络联调 | ⏳ 待用户手动验证 | 启动信息与防火墙说明就绪；按 [`out/README.md`](../out/README.md) 操作，不需 Agent 执行 adb |
