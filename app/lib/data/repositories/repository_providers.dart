import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/api_client.dart';
import '../../core/network/session_events.dart';
import '../../core/storage/token_store.dart';
import 'auth_repository.dart';
import 'conversation_repository.dart';
import 'friend_repository.dart';
import 'rest/rest_auth_repository.dart';
import 'rest/rest_conversation_repository.dart';
import 'rest/rest_friend_repository.dart';
import 'rest/rest_user_repository.dart';
import 'user_repository.dart';

/// Token 持久化。
final Provider<TokenStore> tokenStoreProvider = Provider<TokenStore>(
  (Ref ref) => TokenStore(),
);

/// 401 失效事件广播，B4 登录态与 B5 路由守卫监听。
final Provider<SessionEvents> sessionEventsProvider = Provider<SessionEvents>((
  Ref ref,
) {
  final SessionEvents events = SessionEvents();
  ref.onDispose(events.dispose);
  return events;
});

/// 统一 REST 客户端（自动注入 Token、解包信封、401 清 Token）。
final Provider<ApiClient> apiClientProvider = Provider<ApiClient>((Ref ref) {
  return ApiClient(
    tokenStore: ref.watch(tokenStoreProvider),
    onUnauthorized: ref.watch(sessionEventsProvider).notifyUnauthorized,
  );
});

final Provider<AuthRepository> authRepositoryProvider =
    Provider<AuthRepository>(
      (Ref ref) => RestAuthRepository(ref.watch(apiClientProvider)),
    );

final Provider<UserRepository> userRepositoryProvider =
    Provider<UserRepository>(
      (Ref ref) => RestUserRepository(ref.watch(apiClientProvider)),
    );

final Provider<FriendRepository> friendRepositoryProvider =
    Provider<FriendRepository>(
      (Ref ref) => RestFriendRepository(ref.watch(apiClientProvider)),
    );

final Provider<ConversationRepository> conversationRepositoryProvider =
    Provider<ConversationRepository>(
      (Ref ref) => RestConversationRepository(ref.watch(apiClientProvider)),
    );
