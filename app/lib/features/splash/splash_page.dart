import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/loading_view.dart';

/// 启动页：仅负责品牌展示，登录分流由 go_router 守卫完成。
class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AppTokens tokens = context.tokens;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[
              theme.colorScheme.primaryContainer,
              tokens.background,
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(
                  Icons.cloud_rounded,
                  size: 96,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(height: 16),
                Text('Sonl', style: theme.textTheme.headlineLarge),
                const SizedBox(height: 8),
                Text('刷一下云朵，马上开始', style: theme.textTheme.bodySmall),
                const SizedBox(height: 32),
                const LoadingView(message: '正在恢复登录状态…'),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
