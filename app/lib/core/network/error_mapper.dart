import 'package:dio/dio.dart';

/// 统一错误码：与服务端 `docs/protocol.md` §1.4 对齐，另加客户端网络异常。
abstract final class AppErrorCode {
  static const String authInvalid = 'AUTH_INVALID';
  static const String authBadCredential = 'AUTH_BAD_CREDENTIAL';
  static const String userExists = 'USER_EXISTS';
  static const String forbidden = 'FORBIDDEN';
  static const String notFound = 'NOT_FOUND';
  static const String validationError = 'VALIDATION_ERROR';
  static const String internal = 'INTERNAL';
  static const String network = 'NETWORK_ERROR';
  static const String timeout = 'TIMEOUT';
}

/// 面向 UI 的统一异常：`code` 供逻辑判断，`message` 可直接展示。
class AppException implements Exception {
  const AppException({
    required this.code,
    required this.message,
    this.statusCode,
  });

  final String code;
  final String message;
  final int? statusCode;

  @override
  String toString() => 'AppException($code, statusCode: $statusCode): $message';
}

/// 把 dio 异常转换为统一异常；服务端信封里的中文提示优先保留。
AppException mapDioException(DioException error) {
  switch (error.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
    case DioExceptionType.transformTimeout:
      return const AppException(
        code: AppErrorCode.timeout,
        message: '请求超时，请检查网络后重试',
      );
    case DioExceptionType.connectionError:
      return const AppException(
        code: AppErrorCode.network,
        message: '网络连接失败，请检查网络或服务器地址',
      );
    case DioExceptionType.badCertificate:
      return const AppException(
        code: AppErrorCode.network,
        message: '安全连接失败，请稍后重试',
      );
    case DioExceptionType.cancel:
      return const AppException(code: AppErrorCode.network, message: '请求已取消');
    case DioExceptionType.badResponse:
      return _mapBadResponse(error);
    case DioExceptionType.unknown:
      return const AppException(
        code: AppErrorCode.network,
        message: '网络异常，请稍后重试',
      );
  }
}

AppException _mapBadResponse(DioException error) {
  final int? statusCode = error.response?.statusCode;
  final dynamic body = error.response?.data;

  if (body is Map<String, dynamic>) {
    final String? code = body['code'] as String?;
    final String? message = body['message'] as String?;
    if (code != null) {
      return AppException(
        code: code,
        message: message ?? _fallbackMessage(code),
        statusCode: statusCode,
      );
    }
  }

  if (statusCode == 401) {
    return AppException(
      code: AppErrorCode.authInvalid,
      message: '登录已过期，请重新登录',
      statusCode: statusCode,
    );
  }
  if (statusCode == 403) {
    return AppException(
      code: AppErrorCode.forbidden,
      message: '没有权限执行该操作',
      statusCode: statusCode,
    );
  }
  if (statusCode == 404) {
    return AppException(
      code: AppErrorCode.notFound,
      message: '请求的资源不存在',
      statusCode: statusCode,
    );
  }
  return AppException(
    code: AppErrorCode.internal,
    message: '服务异常，请稍后重试',
    statusCode: statusCode,
  );
}

String _fallbackMessage(String code) {
  switch (code) {
    case AppErrorCode.authBadCredential:
      return '账号或口令错误';
    case AppErrorCode.userExists:
      return '用户名已被占用';
    case AppErrorCode.forbidden:
      return '没有权限执行该操作';
    case AppErrorCode.notFound:
      return '请求的资源不存在';
    case AppErrorCode.validationError:
      return '参数不合法，请检查后重试';
    case AppErrorCode.authInvalid:
      return '登录已过期，请重新登录';
    default:
      return '操作失败，请稍后重试';
  }
}
