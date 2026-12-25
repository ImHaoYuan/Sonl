# D 部分：记录搜索 + Rive + 部署 + 报告 — 基线摘要与交接

> 负责人：D（原分工）；2026-12-25 单人收尾并完成收尾工作。
> 原清单与历史明细：`docs/archive/steps-2026-12-24.md`（默认不读）。
> 当前状态与执行记录见 [`docs/steps.md`](steps.md)；专项说明见 [`docs/local-search.md`](local-search.md)、[`docs/rive/README.md`](rive/README.md)、[`docs/deploy.md`](deploy.md)、[`docs/acceptance.md`](acceptance.md)、[`docs/report.md`](report.md)、[`docs/worklog_D.md`](worklog_D.md)；手动真机测试见 [`out/README.md`](../out/README.md)。

## 已完成基线（2026-12-25）

| Step | 内容 | 状态 |
|---|---|---|
| D0 | 本地库 schema 与 DAO（`app_database`、message/conversation/search DAO、迁移） | ✅ 2026-12-23 |
| D1 | 聊天记录持久化与同步（接入 C 发送/ACK/接收/补拉链路，幂等落库） | ✅ 2026-12-23 |
| D2 | 会话内搜索与全局搜索（`/search` 路由与入口、300ms 防抖、分组、高亮、`msgId` 定位） | ✅ 2026-12-23 |
| D3 | 原创 Rive 资产制作（4 个 `.riv` 导出并诊断通过，`rive ^0.13.0` 编译通过） | ✅ 2026-12-21 / 12-22 修订 |
| D4 | `SonlRiveView` + 4 处业务接入：登录成功 `LoginSM/play`、空态 `EmptySM/poke`、发送惊喜 `SendSM/burst`、通知铃铛 `BellSM/ring` | ✅ 2026-12-25（Step 3） |
| D5 | 安卓权限补齐、`compileSdk 37` + desugaring、本地 keystore 签名、release APK（70.38MB，V2 校验通过）；真机手动测试流程 `out/README.md` | ✅ 2026-12-25（Step 7；真机由用户手动） |
| D6 | 验收自测 AC-01~AC-30 校准与证据映射、遗留问题登记、服务端/客户端/烟测复跑 | ✅ 2026-12-25（Step 8；真机项待用户手测） |
| D7 | 报告定稿无占位、`worklog_D` 更新、`tool/package.ps1` 排除规则与自检、`Sonl_src.zip` 打包解压复验、演示/提交清单 | ✅ 2026-12-25（Step 9；FTP 上传与彩排待用户） |

## 收尾交接结论

| 项 | 状态 | 说明 |
|---|---|---|
| 4 处原创 Rive 业务集成 | ✅ 2026-12-25（Step 3） | 接入点与输入名见 `docs/rive/README.md`；测试见 `sonl_rive_integration_test.dart` |
| release APK 与签名 | ✅ 2026-12-25（Step 7） | 产物 `out/app-release.apk`；签名与构建排障见 `docs/deploy.md` §3 |
| 验收、报告、源码包 | ✅ 2026-12-25（Step 8/9） | `docs/acceptance.md`、`docs/report.md`、`Sonl_src.zip`（已解压复验） |
| 真机安装/主链路/通知/帧率/热点 | ⏳ 待用户手动验证 | 按 [`out/README.md`](../out/README.md) 执行 |
| FTP 上传（`172.16.3.242 / upload_2907 / SW1005/教学班/`）与回读 | ⏳ 待用户确认后执行 | 上传前需单独告知并取得同意 |
| 演示录屏与课堂彩排 | ⏳ 待用户执行 | 建议录 3 分钟完整链路；演示脚本与答辩要点见 `docs/handbook.md` §3 |
