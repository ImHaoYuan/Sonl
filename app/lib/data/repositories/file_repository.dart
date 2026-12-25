import 'dart:io';

import 'package:dio/dio.dart';
import 'package:path/path.dart' as p;

import '../../core/network/api_client.dart';
import '../models/uploaded_file.dart';

/// 文件上传仓储（图片消息）。
abstract interface class FileRepository {
  /// 上传本地图片，返回服务端文件元数据；类型/大小不合法时抛出可读异常。
  Future<UploadedFile> uploadImage(File file, {String? filename});
}

class ApiFileRepository implements FileRepository {
  ApiFileRepository(this._client);

  final ApiClient _client;

  @override
  Future<UploadedFile> uploadImage(File file, {String? filename}) async {
    final name = filename ?? p.basename(file.path);
    final form = FormData.fromMap({
      'file': await MultipartFile.fromFile(file.path, filename: name),
    });
    final data = await _client.upload('/files', form);
    if (data is! Map) {
      throw StateError('文件上传响应格式错误');
    }
    return UploadedFile.fromJson(Map<String, dynamic>.from(data));
  }
}
