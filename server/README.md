# Sonl 服务端（server/）

Sonl 即时通信服务端：Dart + `shelf` / `shelf_router` / `shelf_web_socket` / `sqlite3` / `dart_jsonwebtoken`。
提供账号鉴权、好友关系、单聊/群聊、消息分页与补拉、已读回执、WebSocket 实时推送，默认监听 `0.0.0.0:8080`，供局域网内 Flutter 客户端访问。

> 接口字段、WS 帧格式与错误码以 [`docs/protocol.md`](../docs/protocol.md)（v1.0 冻结）为唯一真相源；本文只说明启动、部署、日志与排障。
> 负责人：A（服务端与通信）。服务端代码位于 `server/`，A 独占。

## 1. 快速开始

环境要求：Dart SDK（`server/pubspec.yaml` 要求 `sdk: ^3.5.0`），Windows PowerShell 5.1 或 PowerShell 7。

```powershell
cd server
.\run.ps1                 # 一键启动：按需 pub get + 启动服务端 + 打印局域网地址
.\run.ps1 -Seed           # 先幂等写入演示数据，再启动
.\run.ps1 -NoPause        # 出错时不等待回车（自动化/后台调用）
```

也可以直接用 Dart 命令启动：

```powershell
cd server
dart pub get
dart run bin/server.dart  # 默认 0.0.0.0:8080，数据库 data/sonl.db
dart run tool/seed.dart   # 幂等 seed：demo1/demo2/demo3，口令 123456
```

> `run.ps1` 以 UTF-8 BOM 保存，Windows PowerShell 5.1 可直接解析中文提示；若在受限环境被执行策略拦截，可改用 `powershell -ExecutionPolicy Bypass -File .\run.ps1`。

### 启动输出示例

```text
Sonl server v1.0.0 listening on http://0.0.0.0:8080
Database: data/sonl.db
Local health check: http://127.0.0.1:8080/api/health
LAN access:
  WLAN: http://192.168.1.23:8080/api/health
    WS: ws://192.168.1.23:8080/ws
  ...
Firewall (admin PowerShell): New-NetFirewallRule -DisplayName "Sonl 8080" -Direction Inbound -Protocol TCP -LocalPort 8080 -Action Allow
```

启动时会枚举本机非回环、非链路本地的 IPv4 地址，打印每个网卡的 health 检查地址与 WS 地址；若未检测到局域网地址会给出提示（仅本机可访问）。

## 2. 环境变量

| 变量 | 默认值 | 说明 |
|---|---|---|
| `SONL_HOST` | `0.0.0.0` | 监听地址；`0.0.0.0` 表示所有网卡（局域网可访问） |
| `SONL_PORT` | `8080` | 监听端口（1–65535） |
| `SONL_DB_PATH` | `data/sonl.db` | SQLite 文件路径；测试可用 `:memory:` |
| `SONL_JWT_SECRET` | 开发默认值 | JWT HS256 密钥；生产/演示建议覆盖为自定义值 |
| `SONL_SEED_MESSAGE_COUNT` | `50` | 仅 `tool/seed.dart` 使用：目标历史消息总数，可调大扩容 |

PowerShell 临时覆盖示例：

```powershell
$env:SONL_PORT = '8081'
$env:SONL_DB_PATH = 'data/demo.db'
.\run.ps1
```

## 3. 局域网访问与防火墙

1. 电脑与手机连接同一 Wi-Fi（或电脑连接手机热点，见第 8 节）。
2. 启动服务端，记下启动日志中 `LAN access` 下对应网卡的 `http://<电脑IP>:8080/api/health`。
3. 放行 Windows 防火墙入站 8080（**管理员 PowerShell**）：

```powershell
New-NetFirewallRule -DisplayName "Sonl 8080" -Direction Inbound -Protocol TCP -LocalPort 8080 -Action Allow
```

4. 本机验证（绕过代理）：

```powershell
curl.exe --noproxy "*" http://127.0.0.1:8080/api/health
curl.exe --noproxy "*" http://<电脑局域网IP>:8080/api/health
```

5. 手机浏览器打开 `http://<电脑局域网IP>:8080/api/health`，返回 `{"data":{"status":"ok",...}}` 即连通（HTTP 200）。

> 防火墙放行命令需要管理员权限；若当前没有管理员权限或未放行，本机回环/局域网 IP 访问仍可用于本机验证，手机访问会失败。
> 排障顺序：同一 Wi-Fi → 手机浏览器访问 `/api/health` → 检查防火墙/端口占用 → 校园网 AP 隔离时改用手机热点（电脑连热点后重新看启动日志打印的局域网 IP）。

客户端 `API_BASE` 配置：

| 运行端 | API_BASE | WS_BASE（自动派生） |
|---|---|---|
| 桌面 / 本机 | `http://127.0.0.1:8080` | `ws://127.0.0.1:8080/ws` |
| Android 模拟器 | `http://10.0.2.2:8080` | `ws://10.0.2.2:8080/ws` |
| 安卓真机 | `http://<电脑局域网IP>:8080` | `ws://<电脑局域网IP>:8080/ws` |

## 4. 演示账号与 seed

`dart run tool/seed.dart` 幂等写入演示数据（重复执行不会重复创建）：

- 账号：`demo1`（云朵一号）、`demo2`（云朵二号）、`demo3`（云朵三号），口令均为 `123456`；
- 三人互为好友，3 个单聊会话 + 1 个三人群「云朵小分队」；
- 历史消息总计 50 条（群 20 条 + 3 个单聊各 10 条），可通过 `SONL_SEED_MESSAGE_COUNT` 扩容；
- 如 `SONL_DB_PATH` 指向其它库，seed 会写入同一路径。

## 5. 接口与 WS 概览

详细字段、校验规则、错误信封与关闭码见 [`docs/protocol.md`](../docs/protocol.md)。

REST（前缀 `/api`）：

- 公共：`GET /api/health`、`POST /api/auth/register`、`POST /api/auth/login`
- 需要 `Authorization: Bearer <token>`：
  - `GET /api/me`、`PATCH /api/me`
  - 好友：`GET /api/users/search`、`POST/GET /api/friends/requests`、`POST /api/friends/requests/:id/accept|reject`、`GET /api/friends`、`DELETE /api/friends/:userId`
  - 会话/群：`GET/POST /api/conversations`、`GET /api/groups`、`POST/DELETE /api/conversations/:id/members`、`POST /api/conversations/:id/read`
  - 消息：`GET /api/conversations/:id/messages?beforeSeq=&afterSeq=&limit=`

WebSocket（`/ws`）：首帧 `auth` → `auth.ok`；心跳 `ping`/`pong`；消息 `msg.send` → `msg.ack`/`msg.new`；已读 `msg.read`；好友申请 `friend.request`；新会话 `conversation.new`；在线状态 `presence`；错误 `err`。

## 6. 统一错误码与错误兜底

REST 成功信封 `{ "data": ... }`，失败信封 `{ "code": "ERROR_CODE", "message": "中文提示" }`：

| HTTP | code | 含义 |
|---|---|---|
| 400 | `VALIDATION_ERROR` | 参数不合法/请求体非 JSON |
| 401 | `AUTH_INVALID` | Token 缺失/失效/过期 |
| 401 | `AUTH_BAD_CREDENTIAL` | 账号或口令错误 |
| 403 | `FORBIDDEN` | 非成员/非好友/无权限 |
| 404 | `NOT_FOUND` | 资源或接口不存在 |
| 409 | `USER_EXISTS` | 用户名已被占用 |
| 500 | `INTERNAL` | 服务端内部异常（详情写 stderr 日志，响应只给通用提示） |

WS 帧错误通过 `err` 帧下发（带 `refId` 时对应请求帧 `id`）；关闭码：`4001` 认证失败/超时、`4002` 被新登录替换、`4003` 心跳超时、`1000` 正常关闭。

异常兜底：REST 未预期异常由全局中间件捕获并返回统一 500 信封，不影响进程继续服务；WS 单帧处理异常回 `err(INTERNAL)` 不影响连接与其它客户端；`bin/server.dart` 另有进程级异常兜底日志，并在端口被占用时给出中文提示与非 0 退出码。

## 7. 日志与烟测

- 请求日志：每个 HTTP 请求输出一行，包含时间、方法、路径、状态码与耗时（毫秒），例如：
  `[2026-12-24T10:00:00.000] GET /api/health 200 2ms`
- 错误日志输出到 stderr，带 `[ERROR]` 前缀、请求/帧信息与堆栈；日志可直接用于演示排障（连接、401/403、消息投递、耗时）。
- 烟测脚本（服务端已启动且 seed 后可执行）：

```powershell
cd server
dart tool/smoke.dart
# 需要指向其它地址时：
$env:SONL_SMOKE_BASE = 'http://127.0.0.1:8080'; dart tool/smoke.dart
```

> 注意：服务端运行期间，同目录再执行 `dart run ...` 可能因 `.dart_tool/lib/sqlite3.dll` 被占用而报 `PathAccessException`（Dart 原生资产重建）；因此烟测使用 `dart tool/smoke.dart`，`dart run tool/seed.dart` 请在服务端停止后执行，或改用 `.\run.ps1 -Seed`。

脚本依次检查健康检查、demo 账号登录、会话列表、WS `auth`/`ping`、单聊发送 `msg.ack`/`msg.new` 等最小链路，通过时输出 `SMOKE OK` 并返回退出码 0；失败时返回非 0 并打印原因。

## 8. 常见问题

| 现象 | 处理 |
|---|---|
| 端口被占用/启动失败 | 设置 `$env:SONL_PORT='8081'` 后重启；或关闭占用 8080 的旧进程 |
| `sqlite3.dll` 被占用/无法删除 | 旧服务端进程仍在运行，先结束旧进程再启动 |
| 手机打不开 `/api/health` | 同网段 → 防火墙放行 8080 → 关闭代理/切换热点（电脑连手机热点） |
| `run.ps1` 被执行策略拦截 | `powershell -ExecutionPolicy Bypass -File .\run.ps1` |
| seed 重复执行 | 幂等，不会重复创建账号/会话/消息；扩容改 `SONL_SEED_MESSAGE_COUNT` |
| 旧演示库想重置 | 停止服务端后删除 `server/data/sonl.db*`，再执行 `dart run tool/seed.dart` |

## 9. 目录速查

```text
server/
├─ bin/server.dart         # 入口：监听、启动横幅、优雅退出
├─ run.ps1                 # 一键启动脚本
├─ lib/
│  ├─ app.dart             # 装配根：中间件 + REST/WS 路由
│  ├─ config.dart          # 环境变量配置
│  ├─ network_info.dart    # 局域网地址枚举与启动信息格式化
│  ├─ rest/                # REST 路由
│  ├─ ws/                  # WS 网关、连接注册表、帧与处理器
│  ├─ services/            # 业务服务（鉴权/好友/群/会话/消息）
│  ├─ middleware/          # 鉴权、错误兜底、请求日志
│  ├─ http/                # 统一响应/异常/请求解析
│  ├─ models/              # 数据模型
│  ├─ db/                  # SQLite 打开、建表、seed
│  └─ utils/               # ID 生成
├─ tool/                   # seed.dart、smoke.dart
├─ test/                   # 单元/集成测试
└─ data/                   # 运行期数据库（不入库）
```
