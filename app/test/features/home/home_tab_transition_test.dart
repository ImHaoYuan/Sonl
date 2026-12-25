import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sonl/core/providers.dart';
import 'package:sonl/core/theme/app_theme.dart';
import 'package:sonl/core/widgets/animated_indexed_stack.dart';
import 'package:sonl/core/ws/ws_client.dart';
import 'package:sonl/features/home/home_shell.dart';

import '../../support/fakes.dart';

class _NoopWsClient extends WsClient {
  _NoopWsClient()
    : super(wsUrl: 'ws://localhost/ws', tokenProvider: () async => null);

  @override
  Future<void> connect() async {}

  @override
  void disconnect() {}
}

class _CounterPage extends StatefulWidget {
  const _CounterPage(this.id);

  final String id;

  @override
  State<_CounterPage> createState() => _CounterPageState();
}

class _CounterPageState extends State<_CounterPage> {
  int _count = 0;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text('${widget.id} count=$_count'),
        TextButton(
          key: ValueKey('add-${widget.id}'),
          onPressed: () => setState(() => _count++),
          child: const Text('加一'),
        ),
      ],
    );
  }
}

double _itemOpacity(WidgetTester tester, int index) {
  final item = find.byKey(ValueKey('animated-indexed-stack-item-$index'));
  final fade = find
      .descendant(of: item, matching: find.byType(FadeTransition))
      .first;
  return tester.widget<FadeTransition>(fade).opacity.value;
}

double _itemSlideDy(WidgetTester tester, int index) {
  final item = find.byKey(ValueKey('animated-indexed-stack-item-$index'));
  final slide = find
      .descendant(of: item, matching: find.byType(SlideTransition))
      .first;
  return tester.widget<SlideTransition>(slide).position.value.dy;
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('AnimatedIndexedStack 切换交叉淡入淡出、保留状态并禁用隐藏页交互', (tester) async {
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light(), home: const _AnimatedStackDemo()),
    );
    await tester.pumpAndSettle();

    expect(_itemOpacity(tester, 0), 1.0);
    expect(_itemOpacity(tester, 1), 0.0);
    expect(_itemSlideDy(tester, 0), 0.0);
    expect(_itemSlideDy(tester, 1), greaterThan(0.0));

    // 隐藏页禁用指针、语义与 Ticker。
    bool hasAncestor<T extends Widget>(Finder of, bool Function(T) test) {
      return tester
          .widgetList<T>(find.ancestor(of: of, matching: find.byType(T)))
          .any(test);
    }

    final addTab1 = find.byKey(const ValueKey('add-tab-1'));
    expect(
      hasAncestor<IgnorePointer>(addTab1, (widget) => widget.ignoring),
      isTrue,
    );
    expect(
      hasAncestor<ExcludeSemantics>(addTab1, (widget) => widget.excluding),
      isTrue,
    );
    expect(
      hasAncestor<TickerMode>(addTab1, (widget) => !widget.enabled),
      isTrue,
    );

    // 在第一个 Tab 累加计数后切换再切回，状态应保留。
    await tester.tap(find.byKey(const ValueKey('add-tab-0')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('add-tab-0')));
    await tester.pump();
    expect(find.text('tab-0 count=2'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('go-tab-1')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));
    await tester.pump(const Duration(milliseconds: 100));
    final midOld = _itemOpacity(tester, 0);
    final midNew = _itemOpacity(tester, 1);
    expect(midOld, inExclusiveRange(0.0, 1.0));
    expect(midNew, inExclusiveRange(0.0, 1.0));

    await tester.pumpAndSettle();
    expect(_itemOpacity(tester, 0), 0.0);
    expect(_itemOpacity(tester, 1), 1.0);
    expect(_itemSlideDy(tester, 1), 0.0);

    await tester.tap(find.byKey(const ValueKey('go-tab-0')));
    await tester.pumpAndSettle();
    expect(_itemOpacity(tester, 0), 1.0);
    expect(find.text('tab-0 count=2'), findsOneWidget);
  });

  testWidgets('HomeShell 底部 Tab 切换使用 AnimatedIndexedStack 并带动画帧', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          conversationRepositoryProvider.overrideWithValue(
            FakeConversationRepository(),
          ),
          friendRepositoryProvider.overrideWithValue(FakeFriendRepository()),
          userRepositoryProvider.overrideWithValue(FakeUserRepository()),
          wsClientProvider.overrideWithValue(_NoopWsClient()),
        ],
        child: MaterialApp(theme: AppTheme.light(), home: const HomeShell()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(AnimatedIndexedStack), findsOneWidget);
    expect(_itemOpacity(tester, 0), 1.0);
    expect(_itemOpacity(tester, 1), 0.0);
    expect(
      find.descendant(of: find.byType(AppBar), matching: find.text('消息')),
      findsOneWidget,
    );

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.byIcon(Icons.people_alt_outlined),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));
    await tester.pump(const Duration(milliseconds: 100));
    expect(_itemOpacity(tester, 0), inExclusiveRange(0.0, 1.0));
    expect(_itemOpacity(tester, 1), inExclusiveRange(0.0, 1.0));

    await tester.pumpAndSettle();
    expect(_itemOpacity(tester, 0), 0.0);
    expect(_itemOpacity(tester, 1), 1.0);
    expect(
      find.descendant(of: find.byType(AppBar), matching: find.text('联系人')),
      findsOneWidget,
    );

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.byIcon(Icons.person_outline_rounded),
      ),
    );
    await tester.pumpAndSettle();
    expect(_itemOpacity(tester, 2), 1.0);
    expect(
      find.descendant(of: find.byType(AppBar), matching: find.text('我的')),
      findsOneWidget,
    );
  });
}

class _AnimatedStackDemo extends StatefulWidget {
  const _AnimatedStackDemo();

  @override
  State<_AnimatedStackDemo> createState() => _AnimatedStackDemoState();
}

class _AnimatedStackDemoState extends State<_AnimatedStackDemo> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: AnimatedIndexedStack(
              index: _index,
              children: const [_CounterPage('tab-0'), _CounterPage('tab-1')],
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextButton(
                key: const ValueKey('go-tab-0'),
                onPressed: () => setState(() => _index = 0),
                child: const Text('Tab 0'),
              ),
              TextButton(
                key: const ValueKey('go-tab-1'),
                onPressed: () => setState(() => _index = 1),
                child: const Text('Tab 1'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
