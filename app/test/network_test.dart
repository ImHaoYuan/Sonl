import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sonl/core/network/api_client.dart';
import 'package:sonl/core/network/error_mapper.dart';
import 'package:sonl/core/storage/token_store.dart';
import 'package:sonl/data/models/auth_session.dart';
import 'package:sonl/data/repositories/rest/rest_auth_repository.dart';
import 'package:sonl/data/repositories/rest/rest_conversation_repository.dart';

class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.handler);

  final Future<ResponseBody> Function(RequestOptions options) handler;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _jsonBody(Object body, int statusCode) {
  return ResponseBody.fromString(
    jsonEncode(body),
    statusCode,
    headers: <String, List<String>>{
      Headers.contentTypeHeader: <String>[Headers.jsonContentType],
    },
  );
}

Dio _dioWith(_FakeAdapter adapter) {
  return Dio()..httpClientAdapter = adapter;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('ApiClient 注入 Token 并解包 data 信封', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'sonl.token': 't-1',
    });
    String? authorization;

    final Dio dio = _dioWith(
      _FakeAdapter((RequestOptions options) async {
        authorization = options.headers['Authorization'] as String?;
        return _jsonBody(<String, Object>{
          'data': <String, Object>{'ok': true},
        }, 200);
      }),
    );

    final ApiClient client = ApiClient(tokenStore: TokenStore(), dio: dio);
    final dynamic data = await client.get('/api/health');

    expect(authorization, 'Bearer t-1');
    expect(data, <String, Object>{'ok': true});
  });

  test('401 AUTH_INVALID 清除 Token 并触发未授权回调', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'sonl.token': 't-1',
    });
    int unauthorized = 0;

    final Dio dio = _dioWith(
      _FakeAdapter((RequestOptions options) async {
        return _jsonBody(<String, Object>{
          'code': 'AUTH_INVALID',
          'message': '登录已过期',
        }, 401);
      }),
    );

    final TokenStore store = TokenStore();
    final ApiClient client = ApiClient(
      tokenStore: store,
      onUnauthorized: () => unauthorized++,
      dio: dio,
    );

    await expectLater(
      client.get('/api/me'),
      throwsA(
        isA<AppException>().having(
          (AppException e) => e.code,
          'code',
          AppErrorCode.authInvalid,
        ),
      ),
    );
    expect(await store.readToken(), isNull);
    expect(unauthorized, 1);
  });

  test('登录错误口令不清除 Token、不触发跳转', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'sonl.token': 't-1',
    });
    int unauthorized = 0;
    String? authorization;

    final Dio dio = _dioWith(
      _FakeAdapter((RequestOptions options) async {
        authorization = options.headers['Authorization'] as String?;
        return _jsonBody(<String, Object>{
          'code': 'AUTH_BAD_CREDENTIAL',
          'message': '账号或口令错误',
        }, 401);
      }),
    );

    final TokenStore store = TokenStore();
    final ApiClient client = ApiClient(
      tokenStore: store,
      onUnauthorized: () => unauthorized++,
      dio: dio,
    );
    final RestAuthRepository repository = RestAuthRepository(client);

    await expectLater(
      repository.login(username: 'demo1', password: 'bad'),
      throwsA(
        isA<AppException>().having(
          (AppException e) => e.code,
          'code',
          AppErrorCode.authBadCredential,
        ),
      ),
    );
    expect(authorization, isNull);
    expect(await store.readToken(), 't-1');
    expect(unauthorized, 0);
  });

  test('RestAuthRepository 登录成功解析 AuthSession', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});

    final Dio dio = _dioWith(
      _FakeAdapter((RequestOptions options) async {
        return _jsonBody(<String, Object>{
          'data': <String, Object>{
            'token': 'jwt',
            'user': <String, Object>{
              'id': 'usr_1',
              'username': 'demo1',
              'nickname': '云朵一号',
              'createdAt': 1,
            },
          },
        }, 200);
      }),
    );

    final ApiClient client = ApiClient(tokenStore: TokenStore(), dio: dio);
    final AuthSession session = await RestAuthRepository(client)
        .login(username: 'demo1', password: '123456');

    expect(session.token, 'jwt');
    expect(session.user.nickname, '云朵一号');
  });

  test('RestConversationRepository 分页参数与路径正确', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    String? path;
    Map<String, dynamic>? query;

    final Dio dio = _dioWith(
      _FakeAdapter((RequestOptions options) async {
        path = options.path;
        query = options.queryParameters;
        return _jsonBody(<String, Object>{'data': <Object>[]}, 200);
      }),
    );

    final ApiClient client = ApiClient(tokenStore: TokenStore(), dio: dio);
    final RestConversationRepository repository = RestConversationRepository(
      client,
    );
    await repository.getMessages('conv_1', afterSeq: 5, limit: 10);

    expect(path, '/api/conversations/conv_1/messages');
    expect(query, containsPair('afterSeq', 5));
    expect(query, containsPair('limit', 10));
    expect(query!.containsKey('beforeSeq'), isFalse);
  });

  test('网络异常与超时映射为可读错误', () {
    final AppException network = mapDioException(
      DioException(
        requestOptions: RequestOptions(path: '/x'),
        type: DioExceptionType.connectionError,
      ),
    );
    expect(network.code, AppErrorCode.network);
    expect(network.message, contains('网络'));

    final AppException timeout = mapDioException(
      DioException(
        requestOptions: RequestOptions(path: '/x'),
        type: DioExceptionType.connectionTimeout,
      ),
    );
    expect(timeout.code, AppErrorCode.timeout);
    expect(timeout.message, contains('超时'));
  });
}
