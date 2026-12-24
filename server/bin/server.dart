import 'dart:async';
import 'dart:io';

import 'package:shelf/shelf_io.dart' as shelf_io;

import 'package:sonl_server/app.dart';
import 'package:sonl_server/config.dart';
import 'package:sonl_server/db/database.dart';
import 'package:sonl_server/network_info.dart';

Future<void> main() async {
  await runZonedGuarded<Future<void>>(
    () async {
      final config = ServerConfig.fromEnv();
      final db = openAppDatabase(config.dbPath);
      final app = SonlApp(config: config, db: db);

      final HttpServer server;
      try {
        server = await shelf_io.serve(app.handler, config.host, config.port);
      } on SocketException catch (error) {
        stderr.writeln(
          '[ERROR] 无法监听 http://${config.host}:${config.port}: '
          '${error.message}',
        );
        stderr.writeln(
          '请检查端口 ${config.port} 是否已被占用，'
          '或通过环境变量 SONL_PORT 指定其它端口。',
        );
        await app.dispose();
        db.close();
        exitCode = 1;
        return;
      } catch (error, stackTrace) {
        stderr.writeln('[ERROR] 服务端启动失败: $error\n$stackTrace');
        await app.dispose();
        db.close();
        exitCode = 1;
        return;
      }

      final lanEndpoints = await listLanEndpoints();
      print(
        formatStartupInfo(
          host: config.host,
          port: server.port,
          version: config.version,
          dbPath: config.dbPath,
          lanEndpoints: lanEndpoints,
        ),
      );

      Future<void> shutdown(ProcessSignal signal) async {
        print('Shutting down (${signal.toString()})...');
        await app.dispose();
        await server.close(force: true);
        db.close();
        exit(0);
      }

      ProcessSignal.sigint.watch().listen(shutdown);
      if (!Platform.isWindows) {
        ProcessSignal.sigterm.watch().listen(shutdown);
      }
    },
    (error, stackTrace) {
      // 进程级兜底：未捕获的异步异常只记录日志，不让演示进程直接退出。
      stderr.writeln('[ERROR] 未捕获异常: $error\n$stackTrace');
    },
  );
}
