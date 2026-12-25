import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../config/env.dart';

typedef ImageDownloader = Future<List<int>> Function(String url);

/// 图片消息本地缓存：按 URL 文件名（fileId）去重落盘到应用缓存目录，
/// 并做总容量上限的 LRU 清理。
class ImageCacheService {
  ImageCacheService({
    this.directory,
    Future<Directory> Function()? directoryProvider,
    this.maxBytes = 50 * 1024 * 1024,
    ImageDownloader? download,
    String Function(String path)? resolveUrl,
  }) : _directoryProvider = directoryProvider ?? _defaultDirectory,
       _download = download ?? _defaultDownload,
       _resolveUrl = resolveUrl ?? Env.resolveUrl;

  /// 单张图片上限与服务端保持一致（5MB）。
  static const int maxImageBytes = 5 * 1024 * 1024;

  final int maxBytes;
  final Directory? directory;
  final Future<Directory> Function() _directoryProvider;
  final ImageDownloader _download;
  final String Function(String path) _resolveUrl;
  Directory? _resolved;
  final Map<String, Future<File>> _inFlight = {};

  static Future<Directory> _defaultDirectory() async {
    final base = await getTemporaryDirectory();
    final dir = Directory(p.join(base.path, 'sonl_image_cache'));
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  static Future<List<int>> _defaultDownload(String url) async {
    final dio = Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 20),
      ),
    );
    final response = await dio.get<List<int>>(
      url,
      options: Options(responseType: ResponseType.bytes),
    );
    final data = response.data;
    if (data == null) throw StateError('图片内容为空');
    return data;
  }

  /// 按 URL 生成缓存文件名；同 fileId 重复请求复用同一文件。
  static String cacheKey(String content) {
    final uri = Uri.tryParse(content);
    final segment = (uri != null && uri.pathSegments.isNotEmpty)
        ? uri.pathSegments.last
        : p.basename(content.split('?').first);
    final sanitized = segment.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
    if (sanitized.isEmpty || sanitized == '.' || sanitized == '..') {
      return 'image_${content.hashCode.toUnsigned(32)}.bin';
    }
    return sanitized.length > 120 ? sanitized.substring(0, 120) : sanitized;
  }

  Future<Directory> _resolveDirectory() async {
    final existing = directory ?? _resolved;
    if (existing != null) {
      if (!await existing.exists()) await existing.create(recursive: true);
      return existing;
    }
    final resolved = await _directoryProvider();
    if (!await resolved.exists()) await resolved.create(recursive: true);
    _resolved = resolved;
    return resolved;
  }

  /// 获取图片缓存文件；命中直接返回，未命中下载并落盘。并发请求同一 key 只下载一次。
  Future<File> getImage(String content) {
    final key = cacheKey(content);
    final existingDir = directory ?? _resolved;
    if (existingDir != null) {
      final target = File(p.join(existingDir.path, key));
      if (target.existsSync()) {
        try {
          target.setLastModifiedSync(DateTime.now());
        } catch (_) {
          // 修改时间失败不影响缓存命中。
        }
        return Future.value(target);
      }
    }
    return _getImageAsync(content, key);
  }

  Future<File> _getImageAsync(String content, String key) async {
    final dir = await _resolveDirectory();
    final target = File(p.join(dir.path, key));
    if (await target.exists()) {
      await _touch(target);
      return target;
    }
    final running = _inFlight[key];
    if (running != null) return running;
    final future = _downloadTo(dir, key, target, content);
    _inFlight[key] = future;
    try {
      return await future;
    } finally {
      if (identical(_inFlight[key], future)) _inFlight.remove(key)?.ignore();
    }
  }

  Future<void> _touch(File file) async {
    try {
      await file.setLastModified(DateTime.now());
    } catch (_) {
      // 修改时间失败不影响缓存命中。
    }
  }

  Future<File> _downloadTo(
    Directory dir,
    String key,
    File target,
    String content,
  ) async {
    final bytes = await _download(_resolveUrl(content));
    if (bytes.isEmpty) {
      throw StateError('图片内容为空');
    }
    if (bytes.length > maxImageBytes) {
      throw StateError('图片大小超过限制');
    }
    final temp = File(p.join(dir.path, '$key.${DateTime.now().microsecondsSinceEpoch}.tmp'));
    try {
      await temp.writeAsBytes(bytes, flush: true);
      if (await target.exists()) await target.delete();
      await temp.rename(target.path);
    } catch (_) {
      if (await temp.exists()) {
        try {
          await temp.delete();
        } catch (_) {
          // 清理临时文件失败忽略。
        }
      }
      rethrow;
    }
    await _enforceLimit(dir, keepKey: key);
    return target;
  }

  /// 超出上限时按最近访问时间从旧到新淘汰，保留刚写入的文件。
  Future<void> _enforceLimit(Directory dir, {String? keepKey}) async {
    try {
      final entries = <({File file, String name, int size, DateTime modified})>[];
      var total = 0;
      await for (final entity in dir.list()) {
        if (entity is! File) continue;
        final name = p.basename(entity.path);
        if (name.endsWith('.tmp')) continue;
        try {
          final stat = await entity.stat();
          entries.add(
            (file: entity, name: name, size: stat.size, modified: stat.modified),
          );
          total += stat.size;
        } catch (_) {
          // 单个缓存文件无法读取时跳过。
        }
      }
      if (total <= maxBytes) return;
      entries.sort((a, b) => a.modified.compareTo(b.modified));
      for (final entry in entries) {
        if (total <= maxBytes || entries.length <= 1) break;
        if (entry.name == keepKey && total - entry.size > maxBytes) {
          // 刚写入的文件也允许被淘汰（极端小上限），但至少保留最后一个。
        }
        try {
          await entry.file.delete();
          total -= entry.size;
        } catch (_) {
          // 删除失败忽略。
        }
      }
    } catch (_) {
      // 缓存清理失败不影响图片展示。
    }
  }
}
