param(
  [switch]$Seed,
  [switch]$NoPause
)

# Sonl 服务端一键启动脚本（A6）
# 用法：.\run.ps1            启动服务端（自动打印本机局域网地址）
#       .\run.ps1 -Seed     先幂等写入演示数据再启动
#       .\run.ps1 -NoPause  出错时不等待回车（供自动化调用）

$ErrorActionPreference = 'Stop'
Set-Location -LiteralPath $PSScriptRoot

# 统一输出编码，避免中文在控制台/重定向日志中乱码。
try {
  [Console]::OutputEncoding = [System.Text.Encoding]::UTF8
  $OutputEncoding = [System.Text.Encoding]::UTF8
} catch {
  # 忽略编码设置失败。
}

function Pause-IfNeeded {
  if ($NoPause) { return }
  try {
    if ($Host.Name -eq 'ConsoleHost') {
      Read-Host '按回车键退出' | Out-Null
    }
  } catch {
    # 非交互环境无法暂停，忽略。
  }
}

try {
  $dart = Get-Command dart -ErrorAction SilentlyContinue
  if (-not $dart) {
    throw '未找到 dart 命令，请先安装 Dart SDK 并加入 PATH。'
  }

  $packageConfig = Join-Path $PSScriptRoot '.dart_tool\package_config.json'
  $pubspec = Join-Path $PSScriptRoot 'pubspec.yaml'
  $needPubGet = -not (Test-Path -LiteralPath $packageConfig)
  if (-not $needPubGet -and (Test-Path -LiteralPath $pubspec)) {
    $needPubGet = (Get-Item -LiteralPath $pubspec).LastWriteTimeUtc -gt `
      (Get-Item -LiteralPath $packageConfig).LastWriteTimeUtc
  }
  if ($needPubGet) {
    Write-Host '[Sonl] 解析依赖：dart pub get' -ForegroundColor Cyan
    & dart pub get
    if ($LASTEXITCODE -ne 0) {
      throw "dart pub get 失败（退出码 $LASTEXITCODE）"
    }
  } else {
    Write-Host '[Sonl] 依赖已解析，跳过 dart pub get' -ForegroundColor DarkGray
  }

  if ($Seed) {
    Write-Host '[Sonl] 写入演示数据：dart run tool/seed.dart' -ForegroundColor Cyan
    & dart run tool/seed.dart
    if ($LASTEXITCODE -ne 0) {
      throw "seed 执行失败（退出码 $LASTEXITCODE）"
    }
  }

  Write-Host '[Sonl] 启动服务端（Ctrl+C 停止）...' -ForegroundColor Cyan
  & dart run bin/server.dart
  $exitCode = $LASTEXITCODE
  if ($exitCode -ne 0 -and $exitCode -ne 130 -and $exitCode -ne -1073741510) {
    throw "服务端异常退出（退出码 $exitCode）"
  }
} catch {
  Write-Host "[Sonl] 启动失败：$($_.Exception.Message)" -ForegroundColor Red
  Pause-IfNeeded
  exit 1
}
