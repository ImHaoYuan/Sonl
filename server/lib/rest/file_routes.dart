import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../http/api_exception.dart';
import '../http/api_response.dart';
import '../http/multipart.dart';
import '../middleware/auth_middleware.dart';
import '../services/file_service.dart';

/// 文件上传与访问路由（docs/protocol.md §3.6）。
class FileRoutes {
  FileRoutes(this.fileService);

  final FileService fileService;

  /// `POST /api/files`：multipart/form-data 字段 `file`，返回文件元数据。
  Future<Response> upload(Request request) async {
    final userId = currentUserId(request);
    final part = await readMultipartFile(
      request,
      field: 'file',
      maxBodyBytes: FileService.maxUploadBytes + 64 * 1024,
    );
    final stored = fileService.upload(
      uploaderId: userId,
      filename: part.filename,
      bytes: part.bytes,
      contentType: part.contentType,
    );
    return jsonOk(stored.toJson());
  }

  /// `GET /api/files/<fileId>`：按 ID 返回已上传文件元数据（需登录）。
  Response metadata(Request request) {
    final fileId = request.params['fileId'] ?? '';
    final stored = fileService.findById(fileId);
    if (stored == null) {
      throw ApiException.notFound('文件不存在');
    }
    return jsonOk(stored.toJson());
  }

  /// `GET /files/<fileName>`：静态访问图片内容（无需登录，文件名不可枚举）。
  Response serveStatic(Request request) {
    final fileName = request.params['fileName'] ?? '';
    final resolved = fileService.resolveStatic(fileName);
    if (resolved == null) {
      throw ApiException.notFound('文件不存在');
    }
    final handle = resolved.handle;
    return Response.ok(
      handle.openRead(),
      headers: {
        'content-type': resolved.file.mime,
        'content-length': '${resolved.file.size}',
        'cache-control': 'public, max-age=86400',
      },
    );
  }
}
