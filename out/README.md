# Sonl 真机手动测试包

本目录是供手动真机测试使用的打包产物：

| 文件 | 说明 |
|---|---|
| `app-release.apk` | Android release APK（已用本地新 keystore 签名，`API_BASE=http://10.190.35.92:8080`；含原创应用图标与页面切换动效）；大小 74,017,629 字节（70.59MB，≤80MB） |
| `icon_preview.png` | 图标预览拼版（旧版圆角方形 / 圆形自适应 / 深色主题单色与 48~144px 可读性） |
| `README.md` | 本测试流程说明 |

> 本 APK 内写入的服务端地址为当前电脑局域网 IP **`10.190.35.92:8080`**。如果测试时电脑 IP 变了（例如改用手机热点），请按第 6 节命令用新 IP 重新打包。
>
> APK SHA-256：`1ABE88087A8B01E456097ECFCC8451FBAC7387988BAFC44B8434C1F84C9F9F35`

---

## 1. 启动服务端（电脑执行）

环境：Windows + Dart SDK，项目根目录 `D:\VibeCoding\Sonl`。

```powershell
cd D:\VibeCoding\Sonl\server
dart pub get

# 初始化演示数据（幂等，可重复执行）：demo1 / demo2 / demo3，口令均为 123456
dart run tool/seed.dart

# 启动服务端（监听 0.0.0.0:8080，保持此窗口不要关闭）
dart run bin/server.dart
```

启动日志会打印本机局域网访问地址。另开一个 PowerShell 验证：

```powershell
curl.exe --noproxy "*" http://10.190.35.92:8080/api/health
```

应返回类似 `{"data":{"status":"ok","time":...,"version":"1.0.0"}}`。

**放行防火墙**（首次启动若手机访问不了，用管理员 PowerShell 执行一次）：

```powershell
New-NetFirewallRule -DisplayName "Sonl 8080" -Direction Inbound -Protocol TCP -LocalPort 8080 -Action Allow
```

**手机与电脑网络要求**：两者在同一局域网（同一 Wi-Fi）或电脑连接手机热点。校园网可能开启 AP 隔离，此时优先用手机热点（见第 6 节换 IP 重打）。

## 2. 安装 APK（手机）

任选一种方式：

- **方式 A（推荐，手动拷贝）**：把 `out\app-release.apk` 通过 USB、聊天工具或网盘传到手机，点击安装；Android 提示“未知来源应用”时允许当前文件管理器安装。
- **方式 B（ADB，自行执行）**：

  ```powershell
  D:\AndroidStudio\SDK\platform-tools\adb.exe devices
  D:\AndroidStudio\SDK\platform-tools\adb.exe install -r D:\VibeCoding\Sonl\out\app-release.apk
  ```

  APK 使用新生成的本地 keystore 签名；若手机已装过旧签名版本，先卸载旧版（或在系统设置中卸载 `Sonl`）再安装。

**连通性预检**：安装前先用手机浏览器打开 `http://10.190.35.92:8080/api/health`，能看到 `status: ok` 再继续；打不开先排查防火墙与同网段。

## 3. 测试账号与演示数据

| 账号 | 口令 | 备注 |
|---|---|---|
| `demo1` | `123456` | 演示主账号 |
| `demo2` | `123456` | 好友 / 单聊 / 群聊成员 |
| `demo3` | `123456` | 好友 / 群聊成员 |

Seed 后：三人互为好友；1 个三人群聊 + 3 个单聊；历史消息共 50 条。

## 4. 手动测试流程（建议按顺序打勾）

### 4.1 账号与页面

1. 冷启动：未登录自动进入登录页；用旧 Token 再次打开 App 应自动登录进入首页。
2. 注册新账号（如 `test01` / `123456` / 昵称）→ 进入首页；退出登录 → 回到登录页且不能回退进首页。
3. 用 `demo1` / `123456` 登录，观察登录成功 Rive 动画播放一次。
4. 底部导航切到“我的”：查看头像、昵称、用户名、个性签名；进入编辑资料修改昵称/签名/内置头像，保存后返回会话列表、联系人、聊天页确认显示已同步。
5. 设置页：切换深色模式（跟随系统/浅色/深色）并重启 App 确认持久化；开关提示音；退出登录。
6. 打开“消息”页顶栏的群聊入口与搜索入口，确认均可返回。
7. 桌面/应用列表图标：应为粉渐变底 + 白色云朵聊天气泡 + 三枚粉色圆点；Android 8+ 上观察圆形/自适应图标无裁切；Android 13+ 开启“主题图标”后确认单色云朵生效（预览见 `out/icon_preview.png`）。
8. 页面切换动效：进入聊天/搜索/群聊/编辑资料/设置时新页淡入并轻微上移，返回时快速淡出且回到原页面；底部“消息 / 联系人 / 我的”切换时交叉淡入淡出、原 Tab 列表位置与状态保留；系统开启“移除动画/减弱动态效果”时直接呈现不卡顿。

### 4.2 好友、会话与搜索

1. 联系人页下拉刷新，确认在线状态实时变化；搜索 `demo2` 发送好友申请。
2. 用另一台设备/模拟器登录 `demo2`，同意申请；确认双方好友列表与会话列表更新。
3. 观察会话列表：新消息会话置顶、未读数角标正确；进入会话后角标清零。
4. 全局搜索关键词（消息 / 联系人 / 群聊分组展示）→ 点击消息结果跳到对应会话并高亮定位。
5. 进入会话后用会话内搜索定位消息。

### 4.3 单聊、图片消息与离线排队

1. `demo1` 与 `demo2` 互发文本：气泡先显示“发送中…”，收到确认后显示“已发送/已读”；另一台设备应实时到达。
2. 在输入框打字，另一台设备顶部应显示“对方 正在输入…”，停止输入约 3 秒后消失。
3. 点输入栏左侧图片按钮，从相册选一张图片（jpg/png/webp/gif，≤5MB）发送：先提示上传中，成功后以图片气泡展示；点击图片可放大预览。
4. 收到图片消息：确认图片可显示；弱网/断网时显示加载失败占位，恢复后可点击重试加载。
5. 手机开启飞行模式（或断开电脑服务端）：
   - 聊天页输入栏上方出现离线提示；
   - 发送文本后气泡显示“排队中…”并计入排队数量；
   - 恢复网络/服务端后，排队消息按原顺序自动发送，状态变为已发送；
   - 若发送失败，气泡出现“发送失败 · 重试”，点击可重发且消息 ID 不变。

### 4.4 群聊、未读与通知

1. 进入三人群聊（含 `demo1`/`demo2`/`demo3`），三个客户端同时发消息，确认三端都能收到并显示成员头像昵称。
2. 群列表（顶栏群聊入口）确认群名与成员数量正确；群内可查看成员。
3. 离开当前会话，让另一账号给当前账号发消息：应触发应用内横幅（带铃铛 Rive 动画），点击横幅进入对应会话。
4. 首次需要通知权限时允许通知；应用在后台时收到消息应弹出系统通知，点击通知打开对应会话。
5. 杀掉进程重新打开：历史消息、会话列表、未读数、登录态仍在；断网重开仍可查看历史并搜索。
6. 准备 1000 条消息（可在 `server/` 设置环境变量 `SONL_SEED_MESSAGE_COUNT=1000` 后重新 seed）滚动会话，观察是否流畅、无明显卡顿。

### 4.5 断网重连与 Rive 动画点位

1. 关闭电脑服务端/断开 Wi-Fi 10~30 秒后再恢复：客户端顶部连接状态应有提示，重连成功后消息补齐且不重复；离线 25 秒左右能识别掉线。
2. 4 处原创 Rive 动画：
   - 登录成功庆祝动画（登录后首页短暂播放）；
   - 空状态动画（清空/无会话或搜索无结果时显示，可点击触发）；
   - 发送惊喜动画（发送消息成功触发）；
   - 铃铛动画（收到新消息横幅时触发）。

## 5. 常见问题排查

| 现象 | 处理 |
|---|---|
| App 一直转圈/提示网络错误 | 手机浏览器访问 `http://10.190.35.92:8080/api/health`；确认手机与电脑同网段；放行 8080 防火墙；关闭 VPN/代理 |
| 登录报账号或口令错误 | 确认已执行 `dart run tool/seed.dart`；账号 `demo1` 口令 `123456` |
| 安装失败提示签名冲突 | 卸载手机上的旧版 Sonl 后重新安装 |
| 图片发送失败 | 确认图片为 jpg/png/webp/gif 且 ≤5MB；确认服务端已重启加载最新代码；确认手机能访问 `/files/...` |
| 通知不弹 | 系统设置中为 Sonl 开启通知权限；Android 13+ 需允许通知；部分厂商系统需允许后台运行 |
| 无法收到对方消息 | 两台设备需连接同一个服务端地址；检查服务端日志是否收到连接 |

## 6. 更换电脑 IP 重新打包

当电脑 IP 变化（如切到手机热点）或需要重新出包时，在项目根目录执行：

```powershell
cd D:\VibeCoding\Sonl\app
$env:PUB_HOSTED_URL = 'https://pub.flutter-io.cn'
$env:FLUTTER_STORAGE_BASE_URL = 'https://storage.flutter-io.cn'
flutter pub get
flutter build apk --release --dart-define=API_BASE=http://<电脑新IP>:8080
Copy-Item build\app\outputs\flutter-apk\app-release.apk D:\VibeCoding\Sonl\out\app-release.apk -Force
```

- `API_BASE` 只在打包时注入（`--dart-define`），不要改代码常量。
- 本地签名文件 `app/android/key.properties` 与 `app/android/sonl-release.jks` 仅保存在本机、不入库；缺失时构建脚本会退回 debug 签名（仅本地兜底）。
- 打包前可先执行 `flutter analyze` 和 `flutter test` 确认全通过。
- 本机环境注意（2026-12-25 实测）：
  - 全局 `PUB_HOSTED_URL` 指向清华镜像带 `/dart-pub` 路径时，Pub 缓存目录名含 `%47`，会导致 `rive_common` 的 Android CMake/ninja 构建失败；改用无路径镜像 `https://pub.flutter-io.cn`（或官方 `https://pub.dev`）即可。
  - 全局 `FLUTTER_STORAGE_BASE_URL` 指向清华镜像时缺少当前 Flutter 引擎制品（`io.flutter:*:1.0.0-a804b2...` 404），改用 `https://storage.flutter-io.cn`（或官方 `https://storage.googleapis.com`）。
  - 工程与 Pub 缓存分属 D:/C: 盘时 Kotlin 增量缓存跨盘报错，已在 `app/android/gradle.properties` 设置 `kotlin.incremental=false`。
  - 已配置 `compileSdk = 37` 与 core library desugaring（`flutter_local_notifications 23.x` 要求）；NDK 使用本机已安装版本（`app/build.gradle.kts` 显式指定）。
  - 若重新执行 `flutter pub get` 后要恢复统一镜像来源，请保持 `pubspec.lock` 与 `PUB_HOSTED_URL` 一致（当前 `app/pubspec.lock` 指向 `https://pub.flutter-io.cn`）。

## 7. 本次打包信息

- 构建命令：`flutter build apk --release --dart-define=API_BASE=http://10.190.35.92:8080`
- 构建结果：成功，`app-release.apk` 74,017,629 字节（70.59MB），已复制到 `out/app-release.apk`
- SHA-256：`1ABE88087A8B01E456097ECFCC8451FBAC7387988BAFC44B8434C1F84C9F9F35`
- 签名：本地 keystore（`app/android/sonl-release.jks`，别名 `sonl`，RSA 2048，V2 签名验证通过，证书 `CN=Sonl, OU=SW1005, O=Sonl`）
- Manifest：已补齐 `INTERNET`、`ACCESS_NETWORK_STATE`、`POST_NOTIFICATIONS`，并允许明文 HTTP（`usesCleartextTraffic=true`，用于局域网 `http://<IP>:8080`）；`android:icon="@mipmap/ic_launcher"`、`android:roundIcon="@mipmap/ic_launcher_round"`
- 构建配置：`compileSdk = 37`、`isCoreLibraryDesugaringEnabled = true`、`ndkVersion = "30.0.16138531"`、`kotlin.incremental = false`、release 使用 `key.properties` 签名
- 图标与动效（2026-12-25 Step 11~13 重建）：原创图标由 `tool/generate_icon.py` 生成，含 5 套密度 `ic_launcher`（旧版圆角）/`ic_launcher_round`/`ic_launcher_background`/`ic_launcher_foreground`/`ic_launcher_monochrome` 及 `mipmap-anydpi-v26`、`mipmap-anydpi-v33`（含 `<monochrome>`）自适应 XML；`aapt2` 确认 APK 内 5 个 mipmap 条目与 26/33 自适应配置，13 个 PNG 与生成文件字节一致；`libapp.so` 3 个 ABI 均检出 `SonlPageTransitionsBuilder`、`AnimatedIndexedStack`、`animated-indexed-stack-item` 与 `API_BASE` 字面量；图标资源编译与打包均通过。
- 测试基线：客户端 `flutter test` 118 项通过（33 个测试文件，含新增转场/Tab 切换 5 项）、`flutter analyze` 0 error/warning（16 条既有 info）
- 环境备注：重建首次因 `pubspec.lock`/包配置回退清华镜像 `%47` 缓存目录致 `rive_common` CMake 失败，执行 `PUB_HOSTED_URL=https://pub.flutter-io.cn flutter pub get` 后恢复（`pubspec.lock` 与已提交版本一致），再以 `FLUTTER_STORAGE_BASE_URL=https://storage.flutter-io.cn` 构建成功。
- 真机安装与完整链路验证由你手动完成（本文件第 1~5 节）；若发现问题可把现象/日志发回继续修复。

## 8. 源码提交包信息

- 产物：项目根目录 `Sonl_src.zip`（不在 `out/` 内，也不进入源码包自身；已排除 `memory/`、`.git/`、`build/`、`.dart_tool/`、签名、数据库、上传目录、`out/` 等）。
- 打包命令（项目根目录）：`powershell -ExecutionPolicy Bypass -File tool\package.ps1`（先 `flutter clean`，压缩后自动校验压缩包条目）。
- 文件数：**305**（打包脚本统计的非空条目；解压共 319 个文件含空 `.gitkeep` 等）
- 大小：**1,255,325 字节**
- SHA-256：`92D01D16CD3594FDBDEE86BF7F8E2A8F63953D8A66AA8018C77016D9C2022729`
- 解压复验（2026-12-25 Step 13）：顶层仅 `app/`、`server/`、`docs/`、`README.md`、`LICENSE`、`.gitignore`；禁用项扫描 NONE；包内为 Step 13 校准后的最终文档，并含 `app/lib/core/router/sonl_page_transitions.dart`、`app/lib/core/widgets/animated_indexed_stack.dart`、新增转场/Tab 测试（共 33 个测试文件）及 25 个图标 PNG + 4 个 `mipmap-anydpi-v26|v33` XML（`tool/generate_icon.py` 按既有打包范围不入包）。解压后服务端 `dart pub get --offline`、`dart analyze` 0 issue、`dart run tool/seed.dart`、临时库启动 `/api/health` 200、`dart tool/smoke.dart` 输出 `SMOKE OK`；客户端 `flutter pub get --offline` 通过、`flutter analyze --no-fatal-infos --no-pub` 退出码 0（0 error/warning，16 条既有 info）、`flutter test --no-pub` 118 项全部通过。
- 待办：FTP 上传（`172.16.3.242 / upload_2907 / SW1005/教学班/`）与回读核对待用户单独确认；课堂演示前若重新打包，请以上述命令输出的新文件数/大小/哈希为准并同步本文件。
