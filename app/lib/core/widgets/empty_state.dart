import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../theme/decorations.dart';
import 'primary_button.dart';

/// 空状态：图标/插画 + 标题 + 说明 + 可选操作。
/// [illustration] 预留给 Rive 空态动画，加载失败时仍可用图标兜底。
class EmptyState extends StatelessWidget {
  const EmptyState({
    required this.title,
    super.key,
    this.description,
    this.icon = Icons.cloud_outlined,
    this.illustration,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? description;
  final IconData icon;
  final Widget? illustration;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AppTokens tokens = context.tokens;

    return Center(
      child: Padding(
        padding: tokens.pagePadding,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            illustration ??
                Container(
                  width: 88,
                  height: 88,
                  decoration: BoxDecoration(
                    color: tokens.cloud,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: 40, color: theme.colorScheme.primary),
                ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              title,
              style: theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            if (description != null) ...<Widget>[
              const SizedBox(height: AppSpacing.sm),
              Text(
                description!,
                style: theme.textTheme.bodySmall,
                textAlign: TextAlign.center,
              ),
            ],
            if (actionLabel != null && onAction != null) ...<Widget>[
              const SizedBox(height: AppSpacing.xl),
              PrimaryButton(
                label: actionLabel!,
                onPressed: onAction,
                expanded: false,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
