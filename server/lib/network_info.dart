import 'dart:io';

/// 一个可供局域网设备访问的地址条目。
class LanEndpoint {
  const LanEndpoint({
    required this.interfaceName,
    required this.address,
  });

  final String interfaceName;
  final String address;
}

/// 枚举本机非回环、非链路本地的 IPv4 地址，按接口名与地址排序，保证输出稳定。
Future<List<LanEndpoint>> listLanEndpoints() async {
  try {
    final interfaces = await NetworkInterface.list(
      type: InternetAddressType.IPv4,
      includeLoopback: false,
      includeLinkLocal: false,
    );
    final endpoints = <LanEndpoint>[];
    final seen = <String>{};
    for (final interface in interfaces) {
      for (final address in interface.addresses) {
        if (address.isLoopback || address.isLinkLocal) continue;
        if (!seen.add(address.address)) continue;
        endpoints.add(
          LanEndpoint(interfaceName: interface.name, address: address.address),
        );
      }
    }
    endpoints.sort((a, b) {
      final byName = a.interfaceName.compareTo(b.interfaceName);
      return byName != 0 ? byName : a.address.compareTo(b.address);
    });
    return endpoints;
  } on SocketException {
    return const [];
  } on OSError {
    return const [];
  }
}

/// 根据端口把地址格式化为 health 检查地址。
String formatHealthUrl(String address, int port) =>
    'http://$address:$port/api/health';

/// 根据端口把地址格式化为 WebSocket 地址。
String formatWsUrl(String address, int port) => 'ws://$address:$port/ws';

/// 启动横幅需要展示的全部信息。
String formatStartupInfo({
  required String host,
  required int port,
  required String version,
  required String dbPath,
  required List<LanEndpoint> lanEndpoints,
}) {
  final buffer = StringBuffer()
    ..writeln('Sonl server v$version listening on http://$host:$port')
    ..writeln('Database: $dbPath')
    ..writeln('Local health check: ${formatHealthUrl('127.0.0.1', port)}');
  if (host == '0.0.0.0' || host == '::') {
    if (lanEndpoints.isEmpty) {
      buffer.writeln('LAN: 未检测到局域网 IPv4 地址（仅本机可访问）');
    } else {
      buffer.writeln('LAN access:');
      for (final endpoint in lanEndpoints) {
        buffer
          ..writeln(
            '  ${endpoint.interfaceName}: ${formatHealthUrl(endpoint.address, port)}',
          )
          ..writeln(
            '    WS: ${formatWsUrl(endpoint.address, port)}',
          );
      }
    }
  } else {
    buffer
      ..writeln('Bound host health check: ${formatHealthUrl(host, port)}')
      ..writeln('Bound host WS: ${formatWsUrl(host, port)}');
  }
  buffer.writeln(
    'Firewall (admin PowerShell): New-NetFirewallRule -DisplayName "Sonl $port" '
    '-Direction Inbound -Protocol TCP -LocalPort $port -Action Allow',
  );
  return buffer.toString().trimRight();
}
