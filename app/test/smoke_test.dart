import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sonl/app.dart';

void main() {
  testWidgets('启动页渲染 Sonl 并在无登录态时进入登录页', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});

    await tester.pumpWidget(const ProviderScope(child: SonlApp()));

    expect(find.text('Sonl'), findsWidgets);
    await tester.pumpAndSettle();
    expect(find.text('还没有账号？去注册'), findsOneWidget);
  });
}
