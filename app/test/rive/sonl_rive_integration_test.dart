import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sonl/core/notifications/in_app_banner.dart';
import 'package:sonl/core/theme/app_theme.dart';
import 'package:sonl/core/widgets/empty_state.dart';
import 'package:sonl/features/auth/login_success_celebration.dart';
import 'package:sonl/features/auth/login_success_trigger.dart';
import 'package:sonl/features/chat/chat_message.dart';
import 'package:sonl/features/chat/notifiers/message_notice.dart';
import 'package:sonl/rive/sonl_rive_view.dart';

MessageNotice _notice(String id, String text) {
  return MessageNotice(
    convId: 'conv_$id',
    conversationName: '会话$id',
    senderName: '好友$id',
    message: ChatMessage(
      id: id,
      content: text,
      createdAt: DateTime.fromMillisecondsSinceEpoch(1),
      isMine: false,
    ),
  );
}

Widget _wrap(Widget child) {
  return MaterialApp(
    theme: AppTheme.light(),
    home: Scaffold(body: Center(child: child)),
  );
}

void main() {
  testWidgets('SonlRiveView 资源缺失时显示自定义降级占位', (tester) async {
    await tester.pumpWidget(
      _wrap(
        const SonlRiveView(
          asset: 'assets/rive/not_exists.riv',
          stateMachine: 'MissingSM',
          inputName: 'play',
          width: 120,
          height: 60,
          fallback: Text('降级占位'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('降级占位'), findsOneWidget);
  });

  testWidgets('EmptyState 接入 empty_state.riv 并支持点击 poke', (tester) async {
    await tester.pumpWidget(
      _wrap(
        const EmptyState(
          icon: Icons.inbox_outlined,
          title: '暂无内容',
          description: '稍后再试',
        ),
      ),
    );
    await tester.pump();
    final rive = find.byType(SonlRiveView);
    expect(rive, findsOneWidget);
    expect(tester.widget<SonlRiveView>(rive).asset, 'assets/rive/empty_state.riv');
    expect(tester.widget<SonlRiveView>(rive).stateMachine, 'EmptySM');
    expect(tester.widget<SonlRiveView>(rive).inputName, 'poke');
    expect(tester.widget<SonlRiveView>(rive).trigger, 0);

    await tester.tap(find.byKey(const ValueKey('empty-state-rive')));
    await tester.pump();
    expect(tester.widget<SonlRiveView>(rive).trigger, 1);
  });

  testWidgets('InAppBanner 接入 bell.riv，换消息时重新触发 ring', (tester) async {
    final first = _notice('1', '第一条消息');
    await tester.pumpWidget(
      _wrap(InAppBanner(notice: first, onTap: () {})),
    );
    await tester.pump();
    final rive = find.byType(SonlRiveView);
    expect(tester.widget<SonlRiveView>(rive).asset, 'assets/rive/bell.riv');
    expect(tester.widget<SonlRiveView>(rive).stateMachine, 'BellSM');
    expect(tester.widget<SonlRiveView>(rive).inputName, 'ring');
    final initialTrigger = tester.widget<SonlRiveView>(rive).trigger;
    expect(initialTrigger, 1);

    await tester.pumpWidget(
      _wrap(InAppBanner(notice: _notice('2', '第二条消息'), onTap: () {})),
    );
    await tester.pump();
    expect(tester.widget<SonlRiveView>(rive).trigger, initialTrigger + 1);
  });

  testWidgets('登录成功庆祝层读取待播触发并自动消失', (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    container.read(loginSuccessTriggerProvider.notifier).fire();

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.light(),
          home: const Scaffold(
            body: LoginSuccessCelebration(child: Text('首页内容')),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('首页内容'), findsOneWidget);
    expect(find.text('登录成功'), findsOneWidget);
    final rive = find.byType(SonlRiveView);
    expect(rive, findsOneWidget);
    expect(
      tester.widget<SonlRiveView>(rive).asset,
      'assets/rive/login_success.riv',
    );
    expect(tester.widget<SonlRiveView>(rive).stateMachine, 'LoginSM');
    expect(tester.widget<SonlRiveView>(rive).inputName, 'play');
    expect(tester.widget<SonlRiveView>(rive).trigger, 1);

    await tester.pump(const Duration(milliseconds: 1900));
    expect(find.text('登录成功'), findsNothing);

    // 无待播标记时不会重播。
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.light(),
          home: const Scaffold(
            body: LoginSuccessCelebration(child: Text('首页内容')),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('登录成功'), findsNothing);
  });
}
