import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../theme/decorations.dart';

/// 云朵装饰头图：登录页、列表页、个人页共用，配色全部取自主题令牌。
class CloudHeader extends StatelessWidget {
  const CloudHeader({
    required this.title,
    super.key,
    this.subtitle,
    this.height = 168,
    this.showBackButton = false,
    this.trailing,
    this.child,
  });

  final String title;
  final String? subtitle;
  final double height;
  final bool showBackButton;
  final Widget? trailing;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AppTokens tokens = context.tokens;

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(
        bottom: Radius.circular(AppRadii.xl),
      ),
      child: Container(
        width: double.infinity,
        height: height,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[theme.colorScheme.primaryContainer, tokens.cloud],
          ),
        ),
        child: Stack(
          children: <Widget>[
            Positioned(
              right: -28,
              top: -36,
              child: _CloudCircle(size: 128, color: tokens.card),
            ),
            Positioned(
              right: 64,
              bottom: -46,
              child: _CloudCircle(
                size: 96,
                color: theme.colorScheme.primaryContainer,
              ),
            ),
            Positioned(
              left: -24,
              bottom: -30,
              child: _CloudCircle(size: 84, color: tokens.card),
            ),
            SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.sm,
                  AppSpacing.lg,
                  AppSpacing.lg,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        if (showBackButton)
                          IconButton(
                            onPressed: () => Navigator.of(context).maybePop(),
                            icon: const Icon(
                              Icons.arrow_back_ios_new,
                              size: 20,
                            ),
                            color: tokens.textPrimary,
                          ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                title,
                                style: theme.textTheme.headlineMedium,
                              ),
                              if (subtitle != null) ...<Widget>[
                                const SizedBox(height: AppSpacing.xs),
                                Text(
                                  subtitle!,
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ],
                          ),
                        ),
                        ?trailing,
                      ],
                    ),
                    if (child != null) Expanded(child: child!),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CloudCircle extends StatelessWidget {
  const _CloudCircle({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}
