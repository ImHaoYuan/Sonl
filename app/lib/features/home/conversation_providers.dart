import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/conversation.dart';
import '../../data/repositories/repository_providers.dart';

/// 当前用户的全部会话，按最后消息时间展示排序（页面内再兜底排序）。
final FutureProvider<List<Conversation>> conversationsProvider =
    FutureProvider<List<Conversation>>(
      (Ref ref) => ref.watch(conversationRepositoryProvider).getConversations(),
    );
