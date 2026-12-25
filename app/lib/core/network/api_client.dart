import 'package:dio/dio.dart';

import '../storage/token_store.dart';
import 'error_mapper.dart';

/// 统一的 REST 客户端：注入 Bearer Token、解包 `{data: ...}` 信封、
/// 把 Dio 异常映射为可读的 [ApiException]，并在 AUTH_INVALID 时清理登录态。
class ApiClient {
  ApiClient({
    required TokenStore tokenStore,
    String baseUrl = '',
    Dio? dio,
    this.onAuthInvalid,
  }) : _tokenStore = tokenStore {
    final client = dio ?? Dio();
    if (baseUrl.isNotEmpty) {
      client.options.baseUrl = _normalizeBase(baseUrl);
    }
    client.options
      ..connectTimeout = const Duration(seconds: 10)
      ..sendTimeout = const Duration(seconds: 10)
      ..receiveTimeout = const Duration(seconds: 15)
      ..headers['Accept'] = 'application/json'
      ..headers['Content-Type'] = 'application/json; charset=utf-8';
    client.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final token = _tokenStore.token;
          if (token != null &&
              token.isNotEmpty &&
              !options.headers.containsKey('Authorization')) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
      ),
    );
    _dio = client;
  }

  final TokenStore _tokenStore;
  late final Dio _dio;

  /// 收到 401 AUTH_INVALID 时回调（通常用于清除登录态并跳转登录页）。
  Future<void> Function()? onAuthInvalid;

  String _normalizeBase(String url) {
    var base = url.trim();
    if (base.endsWith('/')) {
      base = base.substring(0, base.length - 1);
    }
    return base.endsWith('/api') ? base : '$base/api';
  }

  Future<dynamic> get(String path, {Map<String, dynamic>? query}) =>
      _send('GET', path, query: query);

  Future<dynamic> post(String path, {Object? data, Map<String, dynamic>? query}) =>
      _send('POST', path, data: data, query: query);

  Future<dynamic> patch(String path, {Object? data}) =>
      _send('PATCH', path, data: data);

  Future<dynamic> delete(String path, {Object? data}) =>
      _send('DELETE', path, data: data);

  /// 上传 multipart/form-data（用于 `POST /api/files`）。
  Future<dynamic> upload(String path, FormData formData) async {
    try {
      final response = await _dio.post<dynamic>(
        path,
        data: formData,
        options: Options(contentType: 'multipart/form-data'),
      );
      return _unwrap(response.data);
    } on DioException catch (error) {
      await _handleDioError(error);
      rethrow;
    }
  }

  Future<dynamic> _send(
    String method,
    String path, {
    Object? data,
    Map<String, dynamic>? query,
  }) async {
    try {
      final response = await _dio.request<dynamic>(
        path,
        data: data,
        queryParameters: query,
        options: Options(method: method),
      );
      return _unwrap(response.data);
    } on DioException catch (error) {
      await _handleDioError(error);
      rethrow;
    }
  }

  dynamic _unwrap(dynamic body) {
    if (body is Map && body.containsKey('data')) {
      return body['data'];
    }
    return body;
  }

  Future<void> _handleDioError(DioException error) async {
    final mapped = mapDioException(error);
    if (mapped.isAuthInvalid) {
      await _tokenStore.clear();
      final handler = onAuthInvalid;
      if (handler != null) {
        await handler();
      }
    }
    throw mapped;
  }
}
