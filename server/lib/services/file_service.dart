import 'dart:io';

import 'package:sqlite3/sqlite3.dart';

import '../http/api_exception.dart';
import '../utils/ids.dart';

/// 已保存的上传文件元数据（docs/protocol.md §2.6）。
class StoredFile {
  const StoredFile({
    required this.id,
    required this.name,
    required this.ext,
    required this.mime,
    required this.size,
    required this.uploaderId,
    required this.createdAt,
  });

  final String id;
  final String name;
  final String ext;
  final String mime;
  final int size;
  final String uploaderId;
  final int createdAt;

  String get storedName => '$id.$ext';

  /// 协议中的访问路径（客户端以 REST 基址 origin 拼接）。
  String get url => '/files/$storedName';

  Map<String, dynamic> toJson() => {
    'fileId': id,
    'url': url,
    'name': name,
    'size': size,
    'mime': mime,
    'createdAt': createdAt,
  };
}

/// 图片上传与静态访问服务：类型/大小校验、落盘到 `data/uploads/`。
class FileService {
  FileService({required this.db, required this.uploadsDir});

  final Database db;
  final String uploadsDir;

  /// 单文件上限 5MB。
  static const int maxUploadBytes = 5 * 1024 * 1024;

  /// 扩展名 → 规范化扩展名与 MIME。
  static const Map<String, (String, String)> allowedTypes = {
    'jpg': ('jpg', 'image/jpeg'),
    'jpeg': ('jpg', 'image/jpeg'),
    'png': ('png', 'image/png'),
    'webp': ('webp', 'image/webp'),
    'gif': ('gif', 'image/gif'),
  };

  static const Map<String, String> _mimeByExt = {
    'jpg': 'image/jpeg',
    'png': 'image/png',
    'webp': 'image/webp',
    'gif': 'image/gif',
  };

  static const String _fileNamePattern =
      r'^file_[a-f0-9]{16}\.(jpg|png|webp|gif)$';

  static const String _columns =
      'id, name, ext, mime, size, uploader_id, created_at';

  /// 校验并保存上传文件，写入 `files` 表后返回元数据。
  StoredFile upload({
    required String uploaderId,
    required String filename,
    required List<int> bytes,
    String? contentType,
  }) {
    final baseName = filename.split(RegExp(r'[/\\]')).last.trim();
    if (baseName.isEmpty) {
      throw ApiException.validation('缺少上传文件名');
    }
    final dot = baseName.lastIndexOf('.');
    final rawExt = dot < 0 ? '' : baseName.substring(dot + 1).toLowerCase();
    final type = allowedTypes[rawExt];
    if (type == null) {
      throw ApiException.validation('仅支持 jpg、png、webp、gif 图片');
    }
    if (contentType != null && contentType.trim().isNotEmpty) {
      final normalized = contentType.split(';').first.trim().toLowerCase();
      if (normalized != 'image/jpeg' &&
          normalized != 'image/jpg' &&
          normalized != 'image/png' &&
          normalized != 'image/webp' &&
          normalized != 'image/gif') {
        throw ApiException.validation('仅支持 jpg、png、webp、gif 图片');
      }
    }
    if (bytes.isEmpty) {
      throw ApiException.validation('文件内容不能为空');
    }
    if (bytes.length > maxUploadBytes) {
      throw ApiException.validation('图片大小不能超过 5MB');
    }
    if (!_matchesMagic(bytes, type.$1)) {
      throw ApiException.validation('文件内容与图片格式不匹配');
    }

    final now = DateTime.now().millisecondsSinceEpoch;
    final fileId = generateId('file_');
    final stored = StoredFile(
      id: fileId,
      name: baseName.length > 120 ? baseName.substring(0, 120) : baseName,
      ext: type.$1,
      mime: type.$2,
      size: bytes.length,
      uploaderId: uploaderId,
      createdAt: now,
    );

    final dir = Directory(uploadsDir);
    if (!dir.existsSync()) dir.createSync(recursive: true);
    final target = File('${dir.path}${Platform.pathSeparator}${stored.storedName}');
    final temp = File('${target.path}.tmp');
    temp.writeAsBytesSync(bytes, flush: true);
    temp.renameSync(target.path);

    db.execute(
      'INSERT INTO files (id, name, ext, mime, size, uploader_id, created_at) '
      'VALUES (?, ?, ?, ?, ?, ?, ?)',
      [
        stored.id,
        stored.name,
        stored.ext,
        stored.mime,
        stored.size,
        stored.uploaderId,
        stored.createdAt,
      ],
    );
    return stored;
  }

  StoredFile? findById(String fileId) {
    if (fileId.isEmpty) return null;
    final rows = db.select(
      'SELECT $_columns FROM files WHERE id = ? LIMIT 1',
      [fileId],
    );
    if (rows.isEmpty) return null;
    return _fromRow(rows.first);
  }

  /// 解析静态访问文件名；非法文件名或数据库无记录时返回 null。
  ({StoredFile file, File handle})? resolveStatic(String storedName) {
    if (!RegExp(_fileNamePattern).hasMatch(storedName)) return null;
    final dot = storedName.lastIndexOf('.');
    final fileId = storedName.substring(0, dot);
    final stored = findById(fileId);
    if (stored == null || stored.storedName != storedName) return null;
    final handle = File('$uploadsDir${Platform.pathSeparator}$storedName');
    if (!handle.existsSync()) return null;
    return (file: stored, handle: handle);
  }

  static String mimeForName(String storedName) {
    final dot = storedName.lastIndexOf('.');
    final ext = dot < 0 ? '' : storedName.substring(dot + 1).toLowerCase();
    return _mimeByExt[ext] ?? 'application/octet-stream';
  }

  StoredFile _fromRow(Row row) => StoredFile(
    id: row['id'] as String,
    name: row['name'] as String,
    ext: row['ext'] as String,
    mime: row['mime'] as String,
    size: row['size'] as int,
    uploaderId: row['uploader_id'] as String,
    createdAt: row['created_at'] as int,
  );

  static bool _matchesMagic(List<int> bytes, String ext) {
    switch (ext) {
      case 'jpg':
        return bytes.length >= 3 &&
            bytes[0] == 0xFF &&
            bytes[1] == 0xD8 &&
            bytes[2] == 0xFF;
      case 'png':
        return bytes.length >= 8 &&
            bytes[0] == 0x89 &&
            bytes[1] == 0x50 &&
            bytes[2] == 0x4E &&
            bytes[3] == 0x47 &&
            bytes[4] == 0x0D &&
            bytes[5] == 0x0A &&
            bytes[6] == 0x1A &&
            bytes[7] == 0x0A;
      case 'gif':
        return bytes.length >= 6 &&
            bytes[0] == 0x47 &&
            bytes[1] == 0x49 &&
            bytes[2] == 0x46 &&
            bytes[3] == 0x38 &&
            (bytes[4] == 0x37 || bytes[4] == 0x39) &&
            bytes[5] == 0x61;
      case 'webp':
        return bytes.length >= 12 &&
            bytes[0] == 0x52 &&
            bytes[1] == 0x49 &&
            bytes[2] == 0x46 &&
            bytes[3] == 0x46 &&
            bytes[8] == 0x57 &&
            bytes[9] == 0x45 &&
            bytes[10] == 0x42 &&
            bytes[11] == 0x50;
      default:
        return false;
    }
  }
}

