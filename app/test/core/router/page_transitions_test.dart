import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sonl/core/router/sonl_page_transitions.dart';
import 'package:sonl/core/theme/app_theme.dart';

class _PushHomePage extends StatelessWidget {
  const _PushHomePage();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: const ValueKey('home-page'),
      body: Center(
        child: ElevatedButton(
          key: const ValueKey('open-detail'),
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const _DetailPage()),
            );
          },
          child: const Text('打开详情'),
        ),
      ),
    );
  }
}

class _DetailPage extends StatelessWidget {
  const _DetailPage();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: const ValueKey('detail-page'),
      body: Center(
        child: ElevatedButton(
          key: const ValueKey('close-detail'),
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('返回'),
        ),
      ),
    );
  }
}

List<double> _ancestorOpacityValues(WidgetTester tester, Key key) {
  final fades = tester.widgetList<FadeTransition>(
    find.ancestor(of: find.byKey(key), matching: find.byType(FadeTransition)),
  );
  return fades.map((fade) => fade.opacity.value).toList(growable: false);
}

List<double> _ancestorSlideDy(WidgetTester tester, Key key) {
  final slides = tester.widgetList<SlideTransition>(
    find.ancestor(of: find.byKey(key), matching: find.byType(SlideTransition)),
  );
  return slides.map((slide) => slide.position.value.dy).toList(growable: false);
}

void main() {
  test('浅色与深色主题全平台挂载 Sonl 转场且时长符合预期', () {
    for (final theme in [AppTheme.light(), AppTheme.dark()]) {
      final builders = theme.pageTransitionsTheme.builders;
      for (final platform in TargetPlatform.values) {
        expect(
          builders[platform],
          isA<SonlPageTransitionsBuilder>(),
          reason: '$platform 未挂载 Sonl 转场',
        );
      }
    }
    const builder = SonlPageTransitionsBuilder();
    expect(builder.transitionDuration, const Duration(milliseconds: 260));
    expect(
      builder.reverseTransitionDuration,
      const Duration(milliseconds: 220),
    );
  });

  testWidgets('路由 push/pop 有淡入与上移中间帧，结束后状态正确', (tester) async {
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light(), home: const _PushHomePage()),
    );
    expect(find.byKey(const ValueKey('home-page')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('open-detail')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 130));

    expect(find.byKey(const ValueKey('detail-page')), findsOneWidget);
    final detailFadeIn = _ancestorOpacityValues(
      tester,
      const ValueKey('detail-page'),
    );
    expect(
      detailFadeIn.any((value) => value > 0 && value < 1),
      isTrue,
      reason: '新页在过渡中应为半透明：$detailFadeIn',
    );
    final detailSlide = _ancestorSlideDy(tester, const ValueKey('detail-page'));
    expect(
      detailSlide.any((dy) => dy > 0 && dy <= 0.04),
      isTrue,
      reason: '新页在过渡中应有上移位移：$detailSlide',
    );
    final homeCovered = _ancestorOpacityValues(
      tester,
      const ValueKey('home-page'),
    );
    expect(
      homeCovered.any((value) => value > 0.86 && value < 1),
      isTrue,
      reason: '旧页被覆盖时应轻微淡出：$homeCovered',
    );

    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('detail-page')), findsOneWidget);
    expect(
      _ancestorOpacityValues(tester, const ValueKey('detail-page')),
      everyElement(1.0),
    );

    await tester.tap(find.byKey(const ValueKey('close-detail')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 110));
    final detailExit = _ancestorOpacityValues(
      tester,
      const ValueKey('detail-page'),
    );
    expect(
      detailExit.any((value) => value > 0 && value < 1),
      isTrue,
      reason: '返回时旧页应处于淡出中间帧：$detailExit',
    );
    final homeRestoring = _ancestorOpacityValues(
      tester,
      const ValueKey('home-page'),
    );
    expect(
      homeRestoring.any((value) => value > 0.86 && value < 1),
      isTrue,
      reason: '返回时底页应从覆盖态恢复：$homeRestoring',
    );

    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('detail-page')), findsNothing);
    expect(find.byKey(const ValueKey('home-page')), findsOneWidget);
    expect(
      _ancestorOpacityValues(tester, const ValueKey('home-page')),
      everyElement(1.0),
    );
  });

  testWidgets('系统关闭动画时转场直接呈现', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: child!,
        ),
        home: const _PushHomePage(),
      ),
    );

    await tester.tap(find.byKey(const ValueKey('open-detail')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1));

    expect(find.byKey(const ValueKey('detail-page')), findsOneWidget);
    expect(
      find.ancestor(
        of: find.byKey(const ValueKey('detail-page')),
        matching: find.byType(FadeTransition),
      ),
      findsNothing,
    );
    expect(
      find.ancestor(
        of: find.byKey(const ValueKey('detail-page')),
        matching: find.byType(SlideTransition),
      ),
      findsNothing,
    );
    await tester.pumpAndSettle();
  });
}
