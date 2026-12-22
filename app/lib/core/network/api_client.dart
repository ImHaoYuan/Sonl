import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show VoidCallback;

import '../config/env.dart';
import '../storage/token_store.dart';
import 'error_mapper.dart';

/// 统一 REST 客户端：BaseUrl、Token 注入、信封解包与错误映射。
///
/// 服务端成功信封为 `{ "data": ... }`，此处直接返回 `data`；
/// 失败统一抛出 [AppException]；401 `AUTH_INVALID` 会清除本地 Token 并通知外部。
class ApiClient {
  ApiClient({
    required this.tokenStore,
    this.onUnauthorized,
    String? baseUrl,
    Dio? dio,
  }) : _dio = dio ?? Dio() {
    _dio.options = _dio.options.copyWith(
      baseUrl: baseUrl ?? Env.apiBase,
      connectTimeout: Env.connectTimeout,
      sendTimeout: Env.sendTimeout,
      receiveTimeout: Env.receiveTimeout,
      contentType: Headers.jsonContentType,
      responseType: ResponseType.json,
    );

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest:
            (RequestOptions options, RequestInterceptorHandler handler) async {
              if (options.extra['skipAuth'] != true) {
                final String? token = await tokenStore.readToken();
                if (token != null && token.isNotEmpty) {
                  options.headers['Authorization'] = 'Bearer $token';
                }
              }
              handler.next(options);
            },
        onError: (DioException error, ErrorInterceptorHandler handler) async {
          final AppException mapped = mapDioException(error);
          if (mapped.code == AppErrorCode.authInvalid) {
            await tokenStore.clearToken();
            onUnauthorized?.call();
          }
          handler.next(error.copyWith(error: mapped));
        },
      ),
    );
  }

  final Dio _dio;
  final TokenStore tokenStore;
  final VoidCallback? onUnauthorized;

  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? query,
    bool auth = true,
  }) {
    return _run(
      () => _dio.get<dynamic>(
        path,
        queryParameters: query,
        options: _options(auth),
      ),
    );
  }

  Future<dynamic> post(String path, {Object? data, bool auth = true}) {
    return _run(
      () => _dio.post<dynamic>(path, data: data, options: _options(auth)),
    );
  }

  Future<dynamic> patch(String path, {Object? data, bool auth = true}) {
    return _run(
      () => _dio.patch<dynamic>(path, data: data, options: _options(auth)),
    );
  }

  Future<dynamic> delete(String path, {bool auth = true}) {
    return _run(() => _dio.delete<dynamic>(path, options: _options(auth)));
  }

  Options _options(bool auth) {
    return Options(extra: <String, dynamic>{'skipAuth': !auth});
  }

  Future<dynamic> _run(Future<Response<dynamic>> Function() request) async {
    try {
      return _unwrap(await request());
    } on DioException catch (error) {
      final Object? cause = error.error;
      if (cause is AppException) {
        throw cause;
      }
      throw mapDioException(error);
    }
  }

  dynamic _unwrap(Response<dynamic> response) {
    final dynamic body = response.data;
    if (body is Map<String, dynamic> && body.containsKey('data')) {
      return body['data'];
    }
    return body;
  }
}
