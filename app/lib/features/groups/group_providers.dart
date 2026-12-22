import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/conversation.dart';
import '../../data/repositories/repository_providers.dart';

/// 我加入的群聊列表。
final FutureProvider<List<Conversation>> groupsProvider =
    FutureProvider<List<Conversation>>(
      (Ref ref) => ref.watch(conversationRepositoryProvider).getGroups(),
    );
