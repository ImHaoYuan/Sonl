# C 部分：聊天核心交互 — 基线摘要与交接

> 负责人：C（原分工）；2026-12-25 起由单人收尾并完成收尾工作。
> 原清单与历史明细：`docs/archive/steps-2026-12-24.md`（默认不读）；验收说明见 [`app/test/features/chat/ACCEPTANCE.md`](../app/test/features/chat/ACCEPTANCE.md)。
> 当前状态与执行记录见 [`docs/steps.md`](steps.md)；真机手动测试见 [`out/README.md`](../out/README.md)。

## 已完成基线（2026-12-25）

| Step | 内容 | 状态 |
|---|---|---|
| C0 | WebSocket 客户端封装（`core/ws`：auth/20s 心跳/1·2·4·8s 退避重连/状态流） | ✅ 2026-12-23 |
| C1 | 聊天页骨架与消息气泡（历史消息 + 连接横幅 + 输入栏） | ✅ 2026-12-23 |
| C2 | 单聊收发与乐观更新（`WsChatTransport`、失败重试、`afterSeq` 补拉） | ✅ 2026-12-23 |
| C3 | 群聊与群详情（发送者昵称/头像、群成员/邀请/退群 REST） | ✅ 2026-12-23 |
| C4 | 未读角标与应用内提示（全局收件箱、横幅跳转、本地通知初版） | ✅ 2026-12-23（真机通知待用户手测） |
| C5 | 输入中、在线状态、已读；联系人实时在线接入；`typing` 客户端默认启用 | ✅ 2026-12-25（Step 2 / Step 6） |
| C6 | 长列表分页与千条消息组件级验证；图片消息/缓存/失败重试；断网离线提示、`queued` 排队发送与恢复补发 | ✅ 2026-12-25（Step 5） |
| C7 | 发送反馈、`send_delight.riv` 触发、交互测试与聊天验收说明更新 | ✅ 2026-12-25（Step 3 / Step 8） |

当前验证基线：`flutter test` **118 项通过**（33 个测试文件）、`flutter analyze` 0 error/warning（16 条既有 info）；聊天相关 `ACCEPTANCE.md` 已同步图片/离线排队/typing 状态。

## 收尾交接结论

| 项 | 状态 | 说明 |
|---|---|---|
| `typing` 服务端支持与客户端启用 | ✅ 2026-12-25（Step 6） | 移除 `SONL_TYPING_SUPPORTED` 开关，默认发送 `typing`；服务端 3 秒自动补 `false`、断线/替换清理 |
| 图片消息/缓存、离线排队发送 | ✅ 2026-12-25（Step 5） | 服务端 v1.1 文件接口 + 客户端 `ImageCacheService` + `queued` 状态与按序补发；测试覆盖 |
| 真机帧率、键盘遮挡、通知权限/后台展示、断网 30s 复测 | ⏳ 待用户手动验证 | 按 [`out/README.md`](../out/README.md) 测试；自动化与组件测试已通过 |

## 对接说明

- 服务端 `msg.read`、`presence` 与 `typing` 均已上线（`docs/protocol.md` §4.1）；客户端 `chatActivityProvider` 默认发送 `typing` 帧并监听广播，最后一次 `typing=true` 后服务端 3 秒自动补发 `false`。
- 联系人页监听 `chatActivityProvider` 的 `presence`，WS 断开回退 REST 在线快照。
- `LocalMessageRepository.pageLocal` 提供本地历史分页；图片缓存与离线排队已接入 `ChatController` 与本地库 `queued` 状态。
- 应用被系统终止后的消息投递依赖后续推送服务，当前本地通知无法保证收到消息。
