import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sonl/core/theme/app_theme.dart';
import 'package:sonl/core/widgets/app_text_field.dart';
import 'package:sonl/core/widgets/cloud_header.dart';
import 'package:sonl/core/widgets/empty_state.dart';
import 'package:sonl/core/widgets/loading_view.dart';
import 'package:sonl/core/widgets/primary_button.dart';
import 'package:sonl/core/widgets/section_title.dart';
import 'package:sonl/core/widgets/unread_badge.dart';
import 'package:sonl/core/widgets/user_avatar.dart';
import 'package:sonl/features/home/widget_gallery_page.dart';

Widget _wrap(Widget child) {
  return MaterialApp(
    theme: AppTheme.light(),
    home: Scaffold(body: Center(child: child)),
  );
}

void main() {
  testWidgets('PrimaryButton 可点击并支持加载态', (WidgetTester tester) async {
    int taps = 0;
    await tester.pumpWidget(
      _wrap(PrimaryButton(label: '登录', onPressed: () => taps++)),
    );
    await tester.tap(find.text('登录'));
    expect(taps, 1);

    await tester.pumpWidget(
      _wrap(const PrimaryButton(label: '登录', isLoading: true)),
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('AppTextField 可输入并显示标签', (WidgetTester tester) async {
    final TextEditingController controller = TextEditingController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      _wrap(AppTextField(controller: controller, label: '昵称')),
    );
    await tester.enterText(find.byType(TextFormField), '云朵');

    expect(controller.text, '云朵');
    expect(find.text('昵称'), findsOneWidget);
  });

  testWidgets('UserAvatar 显示昵称首字与在线点', (WidgetTester tester) async {
    await tester.pumpWidget(
      _wrap(
        const UserAvatar(name: '云朵一号', showOnlineDot: true, isOnline: true),
      ),
    );
    expect(find.text('云'), findsOneWidget);
  });

  testWidgets('UnreadBadge 支持 99+ 与隐藏', (WidgetTester tester) async {
    await tester.pumpWidget(_wrap(const UnreadBadge(count: 120)));
    expect(find.text('99+'), findsOneWidget);

    await tester.pumpWidget(_wrap(const UnreadBadge(count: 0)));
    expect(find.byType(Text), findsNothing);
  });

  testWidgets('EmptyState 显示文案并触发操作', (WidgetTester tester) async {
    int taps = 0;
    await tester.pumpWidget(
      _wrap(
        EmptyState(
          title: '暂无会话',
          description: '去找好友聊聊吧',
          actionLabel: '添加好友',
          onAction: () => taps++,
        ),
      ),
    );

    expect(find.text('暂无会话'), findsOneWidget);
    await tester.tap(find.text('添加好友'));
    expect(taps, 1);
  });

  testWidgets('CloudHeader 显示标题、副标题与返回按钮', (WidgetTester tester) async {
    await tester.pumpWidget(
      _wrap(
        const CloudHeader(title: 'Sonl', subtitle: '登录', showBackButton: true),
      ),
    );

    expect(find.text('Sonl'), findsOneWidget);
    expect(find.text('登录'), findsOneWidget);
    expect(find.byIcon(Icons.arrow_back_ios_new), findsOneWidget);
  });

  testWidgets('SectionTitle 右侧操作可点击', (WidgetTester tester) async {
    int taps = 0;
    await tester.pumpWidget(
      _wrap(
        SectionTitle(title: '会话', actionLabel: '更多', onAction: () => taps++),
      ),
    );

    await tester.tap(find.text('更多'));
    expect(taps, 1);
  });

  testWidgets('LoadingView 显示转圈与文案', (WidgetTester tester) async {
    await tester.pumpWidget(_wrap(const LoadingView()));

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('加载中…'), findsOneWidget);
  });

  testWidgets('组件示例页渲染全部组件', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1200, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light(), home: const WidgetGalleryPage()),
    );

    expect(find.text('通用组件库'), findsOneWidget);
    expect(find.byType(CloudHeader), findsOneWidget);
    expect(find.byType(SectionTitle), findsNWidgets(5));
    expect(find.byType(PrimaryButton), findsNWidgets(3));
    expect(find.byType(AppTextField), findsOneWidget);
    expect(find.byType(UserAvatar), findsNWidgets(2));
    expect(find.byType(UnreadBadge), findsNWidgets(3));
    expect(find.byType(EmptyState), findsOneWidget);
    expect(find.byType(LoadingView), findsOneWidget);
  });
}
