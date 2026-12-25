# Sonl 安卓真机打包与部署（D5）

> 负责人：D  
> 状态（2026-12-25）：**release APK 已构建成功并重建**（70.59MB，本地新 keystore 签名，含原创应用图标与页面切换动效，产物在 `out/app-release.apk`，手动测试流程见 [`out/README.md`](../out/README.md)）；真机安装与主链路验证由用户手动执行。FTP 提交见 **Step 9（D7）**。

## 1. 环境（来自 `docs/development.md`）

| 工具 | 路径 / 版本 |
|---|---|
| Flutter | 3.47.2 stable（`D:\Flutter\bin\flutter.bat`） |
| JDK | jdk-26 |
| adb | `D:\AndroidStudio\SDK\platform-tools\adb.exe` |
| 服务端 | Dart shelf，`0.0.0.0:8080` |

真机要求：Android 8.0（API 26）及以上，手机与电脑同网段；校园网 AP 隔离时改用手机热点。

## 2. 服务端启动（A 负责代码，D 只验证连通）

```powershell
cd server
dart pub get
dart run bin/server.dart
# 若 A 提供 run.ps1，可 .\run.ps1
```

防火墙放行（管理员 PowerShell）：

```powershell
New-NetFirewallRule -DisplayName "Sonl 8080" -Direction Inbound -Protocol TCP -LocalPort 8080 -Action Allow
```

健康检查：

```powershell
curl.exe --noproxy "*" http://<电脑IP>:8080/api/health
```

## 3. 客户端打包（D 执行）

```powershell
cd app
$env:PUB_HOSTED_URL = 'https://pub.flutter-io.cn'
$env:FLUTTER_STORAGE_BASE_URL = 'https://storage.flutter-io.cn'
flutter pub get
flutter analyze
flutter build apk --release --dart-define=API_BASE=http://<电脑IP>:8080
```

产物：`app/build/app/outputs/flutter-apk/app-release.apk`（本次已复制到 `out/app-release.apk`）。

签名：使用本地 `app/android/key.properties` + `app/android/sonl-release.jks`（均不入库；别名 `sonl`，RSA 2048）；若签名缺失，`build.gradle.kts` 退回 debug 签名仅作本地兜底。  
包体目标 ≤80MB；本次 74,017,629 字节（70.59MB），无需 `--split-per-abi`。

**2026-12-25 实际配置与结果**：

- 主 Manifest 已补 `INTERNET`、`ACCESS_NETWORK_STATE`、`POST_NOTIFICATIONS`，并开启 `android:usesCleartextTraffic="true"`。
- `build.gradle.kts`：`compileSdk = 37`、`isCoreLibraryDesugaringEnabled = true` + `desugar_jdk_libs:2.1.4`（`flutter_local_notifications 23.2.0` 要求）、`ndkVersion = "30.0.16138531"`、release 读取 `key.properties` 签名。
- 构建环境踩坑与已落地修复：
  1. 清华 Dart 镜像路径带 `/dart-pub` 时，Pub 缓存目录含 `%47`，`rive_common` 的 CMake/ninja 构建失败；打包改用 `PUB_HOSTED_URL=https://pub.flutter-io.cn`（`app/pubspec.lock` 已同步为该源）。
  2. 清华 Flutter 存储镜像缺少当前引擎制品（`io.flutter:*:1.0.0-a804b2...` 404），改用 `FLUTTER_STORAGE_BASE_URL=https://storage.flutter-io.cn`。
  3. Pub 缓存位于 C: 盘、工程位于 D: 盘，Kotlin 增量缓存跨盘报错；已在 `app/android/gradle.properties` 写入 `kotlin.incremental=false`。
  4. Gradle 自动补装了 `ndk;28.2.13676358` 与 `ndk;25.1.8937393`（`rive_common` 等插件需要）。
- 签名校验：`apksigner verify` 通过（APK Signature Scheme v2，1 个签名者，`CN=Sonl, OU=SW1005, O=Sonl`）。
- 安装包 SHA-256：`1ABE88087A8B01E456097ECFCC8451FBAC7387988BAFC44B8434C1F84C9F9F35`。
- `--dart-define=API_BASE` 已写入 AOT 产物（`libapp.so` 中可检出 `http://10.190.35.92:8080`）。

**2026-12-25 Step 13 重建（应用图标与页面切换动效）**：

- 首次重建时 `app/pubspec.lock` 与包配置指向清华镜像 `%47` 缓存目录，`rive_common` 的 CMake/ninja 再次失败；以 `PUB_HOSTED_URL=https://pub.flutter-io.cn` 执行 `flutter pub get` 恢复为 `pub.flutter-io.cn` 源后构建成功（`pubspec.lock` 与已提交版本一致）。
- 构建命令同上（`API_BASE=http://10.190.35.92:8080`），产物 `out/app-release.apk` 74,017,629 字节（70.59MB），`apksigner` V2 校验通过，SHA-256 `1ABE88087A8B01E456097ECFCC8451FBAC7387988BAFC44B8434C1F84C9F9F35`。
- APK 内含新图标资源：5 套密度 `ic_launcher` / `ic_launcher_round` / `ic_launcher_background` / `ic_launcher_foreground` / `ic_launcher_monochrome` 及 `anydpi-v26`、`anydpi-v33`（含 `<monochrome>`）自适应 XML；Manifest 已写入 `android:icon` 与 `android:roundIcon`；`lib/arm64-v8a/libapp.so` 等 3 个 ABI 均检出 `SonlPageTransitionsBuilder`、`AnimatedIndexedStack` 与 `API_BASE` 字面量。未执行 adb。

## 4. 真机安装与验证

```powershell
D:\AndroidStudio\SDK\platform-tools\adb.exe devices
D:\AndroidStudio\SDK\platform-tools\adb.exe install -r app\build\app\outputs\flutter-apk\app-release.apk
```

> 执行 adb 前须经用户确认；2026-12-25 已按用户要求把真机测试改为用户手动执行，不再由 Agent 执行 adb。手动测试流程（含安装、预检、测试账号、逐项验收与排障）见 [`out/README.md`](../out/README.md)。

验证顺序：

1. 登录 demo1 / demo2（口令 `123456`）；
2. 单聊互发，确认 ack 与实时到达；
3. 群聊三端广播与未读角标；
4. 断网重开历史仍在；
5. 搜索关键字并点击定位；
6. 4 处 Rive 动画逐一点验；
7. 杀进程重开仍保持登录态。

## 5. 演示网络方案（首选手机热点）

1. 手机开热点；
2. 电脑连接该热点；
3. 电脑执行 `ipconfig` 记录热点网段 IP；
4. 用该 IP 重新打包 APK（或 B 提供服务器设置页覆盖地址）；
5. 手机浏览器打开 `http://<电脑IP>:8080/api/health` 确认返回 200；
6. 演示前群里发一条消息确认三端互通。

兜底：提前录 3 分钟完整链路视频，放桌面同一文件夹。

## 6. 换 IP 重打

API 地址由 `--dart-define=API_BASE=...` 注入，WS 地址自动派生。更换网络后必须重新执行第 3 步打包，不要改代码里的常量。

## 7. 提交包（D7）

```powershell
# 仓库根目录
powershell -ExecutionPolicy Bypass -File tool\package.ps1
```

脚本会先 `flutter clean`，再压缩 `app/`、`server/`、`docs/`、`README.md`、`LICENSE`、`.gitignore`，并排除 `memory/`、`.git/`、`build/`、`.dart_tool/`、`.gradle/`、`.kotlin/`、`local.properties`、`key.properties`、`*.jks`、`*.keystore`、`*.db*`、`uploads/`、日志与上传目录等；压缩后用 ZipFile 自检条目，发现禁用文件直接失败。`out/` 不进入源码包。

**2026-12-25 实际打包与解压复验**：

- `Sonl_src.zip`：Step 13 文档更新后重新打包（文件数、字节数与 SHA-256 见 `out/README.md` §8；包内不写入自身哈希以避免自引用），内含原创图标资源、全局转场与底部 Tab 动效代码及新增测试。
- 解压到临时目录后顶层仅 `app/`、`docs/`、`server/`、`README.md`、`LICENSE`、`.gitignore`；扫描无 `memory/`、`build/`、`.dart_tool/`、`key.properties`、`*.jks`、`*.db`、`uploads/`。
- 服务端：`dart pub get --offline` 通过，`dart analyze` 0 issue；`dart run tool/seed.dart` 成功，启动 `dart run bin/server.dart` 健康检查 200，`dart tool/smoke.dart` 输出 `SMOKE OK`。
- 客户端：`flutter pub get --offline` 通过，`flutter analyze --no-fatal-infos --no-pub` 退出码 0（0 error/warning，16 条既有 info）；包内 `app/lib/core/router/sonl_page_transitions.dart`、`app/lib/core/widgets/animated_indexed_stack.dart`、新增测试与图标资源均在（图标生成脚本 `tool/generate_icon.py` 与 `tool/package.ps1` 同处仓库 `tool/`，按既有打包范围不进入源码包）。
- FTP 上传与回读核对尚未执行，待用户确认后操作。

FTP 上传信息（来自考查方案）：

- 主机：`172.16.3.242`
- 账号/目录：`upload_2907 / upload_2907`
- 路径：`SW1005/教学班/`
- 内容：源码压缩包 + 报告电子版（Word/PDF）

> 上传前需用户确认；上传后回读文件列表并截图留档。

## 8. 排障

| 现象 | 处理 |
|---|---|
| 手机连不上电脑 | 同网段 → health 检查 → 防火墙 → 手机热点 |
| 模拟器连不上 localhost | 用 `http://10.0.2.2:8080` |
| Rive 不播放/黑块 | 检查 `pubspec.yaml` 的 `assets/rive/`、状态机名、输入名 |
| `flutter build apk` 失败 | `flutter doctor --android-licenses`，按报错补 SDK/NDK |
| 后台收不到通知 | Android 13+ 通知权限；演示用应用内横幅保底 |
