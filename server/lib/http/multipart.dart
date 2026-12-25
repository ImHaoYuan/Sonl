import 'dart:convert';
import 'dart:typed_data';

import 'package:shelf/shelf.dart';

import 'api_exception.dart';

/// multipart/form-data 中的单个文件字段。
class MultipartFilePart {
  const MultipartFilePart({
    required this.field,
    required this.filename,
    required this.contentType,
    required this.bytes,
  });

  final String field;
  final String filename;
  final String? contentType;
  final Uint8List bytes;
}

const List<int> _crlf = [13, 10];
const List<int> _headerSeparator = [13, 10, 13, 10];

/// 读取 multipart/form-data 请求体中的 [field] 文件字段（仅支持单文件字段）。
Future<MultipartFilePart> readMultipartFile(
  Request request, {
  String field = 'file',
  int maxBodyBytes = 6 * 1024 * 1024,
}) async {
  final boundary = _parseBoundary(request.headers['content-type'] ?? '');
  if (boundary == null || boundary.isEmpty) {
    throw ApiException.validation('请求需为 multipart/form-data');
  }

  final builder = BytesBuilder(copy: false);
  await for (final chunk in request.read()) {
    builder.add(chunk);
    if (builder.length > maxBodyBytes) {
      throw ApiException.validation('图片大小不能超过 5MB');
    }
  }
  final body = builder.takeBytes();
  if (body.isEmpty) {
    throw ApiException.validation('请求体不能为空');
  }

  final delimiter = utf8.encode('--$boundary');
  var index = _indexOf(body, delimiter, 0);
  if (index < 0) {
    throw ApiException.validation('multipart 请求体格式错误');
  }

  while (index >= 0) {
    var start = index + delimiter.length;
    if (start + 1 < body.length &&
        body[start] == 45 &&
        body[start + 1] == 45) {
      break; // 结束标记 --boundary--
    }
    if (_startsWith(body, start, _crlf)) {
      start += 2;
    } else if (start < body.length && body[start] == 10) {
      start += 1;
    } else {
      throw ApiException.validation('multipart 请求体格式错误');
    }

    final next = _indexOf(body, delimiter, start);
    if (next < 0) {
      throw ApiException.validation('multipart 请求体格式错误');
    }
    var end = next;
    if (end - 2 >= start &&
        body[end - 2] == 13 &&
        body[end - 1] == 10) {
      end -= 2;
    } else if (end - 1 >= start && body[end - 1] == 10) {
      end -= 1;
    }

    final headerEnd = _indexOf(body, _headerSeparator, start);
    if (headerEnd < 0 || headerEnd > end) {
      throw ApiException.validation('multipart 请求体格式错误');
    }
    final headers = _parseHeaders(
      latin1.decode(body.sublist(start, headerEnd)),
    );
    final disposition = headers['content-disposition'] ?? '';
    final name = _dispositionParam(disposition, 'name');
    final filename = _dispositionParam(disposition, 'filename');
    final partBytes = Uint8List.sublistView(
      body,
      headerEnd + _headerSeparator.length,
      end,
    );
    if (name == field) {
      if (filename == null || filename.isEmpty) {
        throw ApiException.validation('缺少上传文件名');
      }
      return MultipartFilePart(
        field: name!,
        filename: filename,
        contentType: headers['content-type'],
        bytes: partBytes,
      );
    }
    index = next;
  }
  throw ApiException.validation('缺少上传文件字段 $field');
}

String? _parseBoundary(String contentType) {
  final match = RegExp(
    r'boundary\s*=\s*("?)([^";]+)\1',
    caseSensitive: false,
  ).firstMatch(contentType);
  if (match == null) return null;
  return match.group(2)?.trim();
}

Map<String, String> _parseHeaders(String raw) {
  final result = <String, String>{};
  for (final line in raw.split(RegExp(r'\r?\n'))) {
    final colon = line.indexOf(':');
    if (colon <= 0) continue;
    final key = line.substring(0, colon).trim().toLowerCase();
    final value = line.substring(colon + 1).trim();
    result[key] = value;
  }
  return result;
}

String? _dispositionParam(String header, String name) {
  final match = RegExp(
    '$name\\s*=\\s*("([^"]*)"|([^;]+))',
    caseSensitive: false,
  ).firstMatch(header);
  if (match == null) return null;
  final quoted = match.group(2);
  if (quoted != null) return quoted;
  return match.group(3)?.trim();
}

bool _startsWith(Uint8List source, int offset, List<int> pattern) {
  if (offset + pattern.length > source.length) return false;
  for (var i = 0; i < pattern.length; i++) {
    if (source[offset + i] != pattern[i]) return false;
  }
  return true;
}

int _indexOf(Uint8List source, List<int> pattern, int from) {
  if (pattern.isEmpty) return from;
  final last = source.length - pattern.length;
  for (var i = from < 0 ? 0 : from; i <= last; i++) {
    var matched = true;
    for (var j = 0; j < pattern.length; j++) {
      if (source[i + j] != pattern[j]) {
        matched = false;
        break;
      }
    }
    if (matched) return i;
  }
  return -1;
}
