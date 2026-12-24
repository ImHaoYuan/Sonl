import 'package:test/test.dart';

import 'package:sonl_server/network_info.dart';

void main() {
  group('A6 局域网地址格式化', () {
    test('formatHealthUrl / formatWsUrl 使用指定端口', () {
      expect(
        formatHealthUrl('192.168.1.23', 8080),
        'http://192.168.1.23:8080/api/health',
      );
      expect(formatWsUrl('192.168.1.23', 8080), 'ws://192.168.1.23:8080/ws');
      expect(
        formatHealthUrl('10.0.0.2', 9090),
        'http://10.0.0.2:9090/api/health',
      );
    });

    test('0.0.0.0 绑定输出全部局域网地址、WS 地址与防火墙提示', () {
      const endpoints = [
        LanEndpoint(interfaceName: '以太网', address: '192.168.1.23'),
        LanEndpoint(interfaceName: 'WLAN', address: '10.0.0.8'),
      ];
      final info = formatStartupInfo(
        host: '0.0.0.0',
        port: 8080,
        version: '1.0.0',
        dbPath: 'data/sonl.db',
        lanEndpoints: endpoints,
      );

      expect(
        info,
        contains('Sonl server v1.0.0 listening on http://0.0.0.0:8080'),
      );
      expect(info, contains('Database: data/sonl.db'));
      expect(info,
          contains('Local health check: http://127.0.0.1:8080/api/health'));
      expect(info, contains('以太网: http://192.168.1.23:8080/api/health'));
      expect(info, contains('WS: ws://192.168.1.23:8080/ws'));
      expect(info, contains('WLAN: http://10.0.0.8:8080/api/health'));
      expect(info, contains('WS: ws://10.0.0.8:8080/ws'));
      expect(info, contains('New-NetFirewallRule -DisplayName "Sonl 8080"'));
    });

    test('无局域网地址时给出明确提示', () {
      final info = formatStartupInfo(
        host: '0.0.0.0',
        port: 8081,
        version: '1.0.0',
        dbPath: ':memory:',
        lanEndpoints: const [],
      );

      expect(info, contains('未检测到局域网 IPv4 地址'));
      expect(info,
          contains('Local health check: http://127.0.0.1:8081/api/health'));
      expect(info, contains('-LocalPort 8081'));
    });

    test('绑定具体地址时只输出该地址', () {
      final info = formatStartupInfo(
        host: '127.0.0.1',
        port: 8080,
        version: '1.0.0',
        dbPath: 'data/sonl.db',
        lanEndpoints: const [
          LanEndpoint(interfaceName: 'WLAN', address: '10.0.0.8'),
        ],
      );

      expect(
        info,
        contains('Bound host health check: http://127.0.0.1:8080/api/health'),
      );
      expect(info, contains('Bound host WS: ws://127.0.0.1:8080/ws'));
      expect(info, isNot(contains('10.0.0.8')));
    });

    test('listLanEndpoints 返回非回环 IPv4 且结果可重复', () async {
      final first = await listLanEndpoints();
      final second = await listLanEndpoints();

      expect(first.map((e) => e.address).toList(),
          second.map((e) => e.address).toList());
      for (final endpoint in first) {
        expect(endpoint.address, isNot('127.0.0.1'));
        expect(endpoint.address, contains('.'));
        expect(endpoint.interfaceName, isNotEmpty);
      }
    });
  });
}
