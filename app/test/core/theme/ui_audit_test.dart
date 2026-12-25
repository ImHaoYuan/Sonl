import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sonl/core/providers.dart';
import 'package:sonl/core/theme/app_theme.dart';
import 'package:sonl/core/ws/ws_client.dart';
import 'package:sonl/data/local/dao/search_dao.dart';
import 'package:sonl/data/local/models/local_models.dart';
import 'package:sonl/data/models/user.dart';
import 'package:sonl/features/auth/login_page.dart';
import 'package:sonl/features/auth/register_page.dart';
import 'package:sonl/features/chat/chat_message.dart';
import 'package:sonl/features/chat/chat_page.dart';
import 'package:sonl/features/contacts/add_friend_page.dart';
import 'package:sonl/features/contacts/contacts_page.dart';
import 'package:sonl/features/contacts/friend_requests_page.dart';
import 'package:sonl/features/groups/create_group_page.dart';
import 'package:sonl/features/groups/groups_page.dart';
import 'package:sonl/features/home/conversation_list_page.dart';
import 'package:sonl/features/profile/profile_page.dart';
import 'package:sonl/features/search/search_controller.dart';
import 'package:sonl/features/search/search_page.dart';
import 'package:sonl/features/settings/settings_page.dart';

import '../../support/fakes.dart';

class _FakeSearchDao implements SearchDao {
  @override
  Future<List<SearchHit>> search(String keyword, {int limitPerGroup = 50}) async {
    return const [];
  }

  @override
  Future<List<SearchHit>> searchMessages(
    String keyword, {
    required String convId,
    int limit = 100,
  }) async {
    return const [];
  }

  @override
  Future<void> upsertContacts(List<LocalContact> contacts) async {}
}

class _NoopWsClient extends WsClient {
  _NoopWsClient()
    : super(wsUrl: 'ws://localhost/ws', tokenProvider: () async => null);

  @override
  Future<void> connect() async {}

  @override
  void disconnect() {}
}

double _contrast(Color foreground, Color background) {
  final a = foreground.computeLuminance();
  final b = background.computeLuminance();
  final lighter = a > b ? a : b;
  final darker = a > b ? b : a;
  return (lighter + 0.05) / (darker + 0.05);
}

void main() {
  test('浅色与深色主题关键语义色对比度均达到 4.5:1', () {
    for (final entry in <String, ThemeData>{
      '浅色': AppTheme.light(),
      '深色': AppTheme.dark(),
    }.entries) {
      final theme = entry.value;
      final scheme = theme.colorScheme;
      final tokens = theme.extension<AppTokens>()!;
      final pairs = <String, (Color, Color)>{
        'onSurface / surface': (scheme.onSurface, scheme.surface),
        'onSurfaceVariant / surface': (
          scheme.onSurfaceVariant,
          scheme.surface,
        ),
        'onPrimaryContainer / primaryContainer': (
          scheme.onPrimaryContainer,
          scheme.primaryContainer,
        ),
        'onSecondaryContainer / secondaryContainer': (
          scheme.onSecondaryContainer,
          scheme.secondaryContainer,
        ),
        'onErrorContainer / errorContainer': (
          scheme.onErrorContainer,
          scheme.errorContainer,
        ),
        'error / surface': (scheme.error, scheme.surface),
        'accent / card': (tokens.accent, tokens.card),
        'textPrimary / card': (tokens.textPrimary, tokens.card),
        'textSecondary / card': (tokens.textSecondary, tokens.card),
      };
      for (final pair in pairs.entries) {
        final ratio = _contrast(pair.value.$1, pair.value.$2);
        expect(
          ratio,
          greaterThanOrEqualTo(4.5),
          reason: '${entry.key}主题 ${pair.key} 对比度 ${ratio.toStringAsFixed(2)} 不足',
        );
      }
    }
  });

  test('深色模式容器与浅色区分，导航栏按选中状态解析颜色', () {
    final light = AppTheme.light();
    final dark = AppTheme.dark();
    expect(light.colorScheme.primaryContainer, isNot(dark.colorScheme.primaryContainer));
    expect(dark.colorScheme.primaryContainer.computeLuminance(), lessThan(0.2));
    expect(dark.colorScheme.secondaryContainer.computeLuminance(), lessThan(0.2));

    for (final theme in [light, dark]) {
      final nav = theme.navigationBarTheme;
      expect(nav.indicatorColor, theme.colorScheme.primaryContainer);
      final selectedLabel = nav.labelTextStyle!.resolve({WidgetState.selected})!;
      final idleLabel = nav.labelTextStyle!.resolve(<WidgetState>{})!;
      final selectedIcon = nav.iconTheme!.resolve({WidgetState.selected})!;
      final idleIcon = nav.iconTheme!.resolve(<WidgetState>{})!;
      expect(selectedLabel.color, theme.colorScheme.onSurface);
      expect(idleLabel.color, theme.colorScheme.onSurfaceVariant);
      expect(selectedIcon.color, theme.colorScheme.onPrimaryContainer);
      expect(idleIcon.color, theme.colorScheme.onSurfaceVariant);
    }
  });

  for (final entry in <String, ThemeData>{
    '浅色': AppTheme.light(),
    '深色': AppTheme.dark(),
  }.entries) {
    testWidgets('360dp ${entry.key}主题关键页面无布局溢出', (tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = const Size(360, 740);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      Future<void> pump(Widget home) async {
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpWidget(
          MaterialApp(theme: entry.value, home: home),
        );
        await tester.pumpAndSettle();
        expect(
          tester.takeException(),
          isNull,
          reason: '${entry.key}主题 $home 在 360dp 下出现异常',
        );
      }

      await pump(const LoginPage());
      expect(find.text('Sonl'), findsOneWidget);

      await pump(const RegisterPage());
      expect(find.text('创建你的 Sonl 账号'), findsOneWidget);

      await pump(
        ProviderScope(
          overrides: [searchDaoProvider.overrideWithValue(_FakeSearchDao())],
          child: const SearchPage(),
        ),
      );
      expect(find.text('输入关键字开始搜索'), findsOneWidget);

      await pump(
        const ChatPage(
          key: ValueKey('empty-chat'),
          convId: 'conv_1',
          initialMessages: [],
          enableSendAnimation: false,
        ),
      );
      expect(find.text('暂无消息，发一条试试吧'), findsOneWidget);

      const longMessage = '这是一条很长的消息，用来验证在 360dp 宽度下气泡能够正常换行而不溢出屏幕边界。';
      await pump(
        ChatPage(
          key: const ValueKey('messages-chat'),
          convId: 'conv_1',
          enableSendAnimation: false,
          initialMessages: [
            ChatMessage(
              id: 'm1',
              serverId: 'm1',
              clientMsgId: 'c1',
              content: longMessage * 2,
              isMine: true,
              createdAt: DateTime.fromMillisecondsSinceEpoch(1000),
            ),
            ChatMessage(
              id: 'm2',
              serverId: 'm2',
              clientMsgId: 'c2',
              content: longMessage,
              isMine: false,
              createdAt: DateTime.fromMillisecondsSinceEpoch(2000),
            ),
          ],
        ),
      );
      expect(find.textContaining('这是一条很长的消息'), findsWidgets);

      await pump(
        ProviderScope(
          overrides: [
            conversationRepositoryProvider.overrideWithValue(
              FakeConversationRepository(),
            ),
          ],
          child: const Scaffold(body: ConversationListPage()),
        ),
      );
      expect(find.text('还没有会话'), findsOneWidget);

      final friends = FakeFriendRepository()
        ..friends = const [
          User(
            id: 'usr_2',
            username: 'demo2',
            nickname: '云朵二号',
            createdAt: 1,
          ),
        ];
      await pump(
        ProviderScope(
          overrides: [
            friendRepositoryProvider.overrideWithValue(friends),
            wsClientProvider.overrideWithValue(_NoopWsClient()),
          ],
          child: const Scaffold(body: ContactsPage()),
        ),
      );
      expect(find.text('云朵二号'), findsOneWidget);

      await pump(
        ProviderScope(
          overrides: [
            userRepositoryProvider.overrideWithValue(FakeUserRepository()),
          ],
          child: const AddFriendPage(),
        ),
      );
      expect(find.text('搜索用户'), findsOneWidget);

      await pump(
        ProviderScope(
          overrides: [friendRepositoryProvider.overrideWithValue(friends)],
          child: const FriendRequestsPage(),
        ),
      );
      expect(find.text('暂无好友申请'), findsOneWidget);

      await pump(
        ProviderScope(
          overrides: [
            userRepositoryProvider.overrideWithValue(FakeUserRepository()),
          ],
          child: const Scaffold(body: ProfilePage()),
        ),
      );
      expect(find.text('@me'), findsOneWidget);

      await pump(const ProviderScope(child: SettingsPage()));
      expect(find.text('深色模式'), findsOneWidget);

      await pump(
        ProviderScope(
          overrides: [
            conversationRepositoryProvider.overrideWithValue(
              FakeConversationRepository(),
            ),
          ],
          child: const Scaffold(body: GroupsPage()),
        ),
      );
      expect(find.text('还没有群聊'), findsOneWidget);

      await pump(
        ProviderScope(
          overrides: [
            friendRepositoryProvider.overrideWithValue(friends),
            conversationRepositoryProvider.overrideWithValue(
              FakeConversationRepository(),
            ),
          ],
          child: const CreateGroupPage(),
        ),
      );
      expect(find.text('暂无可邀请的好友'), findsNothing);
      expect(find.text('创建群聊'), findsWidgets);
    });
  }
}
