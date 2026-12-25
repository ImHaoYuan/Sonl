import 'package:flutter/material.dart';

import '../../rive/sonl_rive_view.dart';
import '../theme/decorations.dart';

/// 空态：Rive 空态动画（可点击 poke）+ 标题 + 说明 + 可选操作按钮。
/// 资源缺失时降级为原圆形图标占位。
class EmptyState extends StatefulWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.description,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String? description;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  State<EmptyState> createState() => _EmptyStateState();
}

class _EmptyStateState extends State<EmptyState> {
  int _poke = 0;

  Widget _fallbackIcon(ThemeData theme) {
    final colors = theme.colorScheme;
    return Container(
      width: 72,
      height: 72,
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        shape: BoxShape.circle,
      ),
      child: Icon(
        widget.icon,
        size: 36,
        color: colors.onPrimaryContainer,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            GestureDetector(
              key: const ValueKey('empty-state-rive'),
              behavior: HitTestBehavior.opaque,
              onTap: () => setState(() => _poke++),
              child: SonlRiveView(
                asset: 'assets/rive/empty_state.riv',
                stateMachine: 'EmptySM',
                inputName: 'poke',
                trigger: _poke,
                width: 96,
                height: 88,
                semanticLabel: '空状态动画',
                fallback: _fallbackIcon(theme),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              widget.title,
              style: theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            if (widget.description != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                widget.description!,
                style: theme.textTheme.bodySmall,
                textAlign: TextAlign.center,
              ),
            ],
            if (widget.actionLabel != null && widget.onAction != null) ...[
              const SizedBox(height: AppSpacing.lg),
              OutlinedButton(
                onPressed: widget.onAction,
                child: Text(widget.actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
