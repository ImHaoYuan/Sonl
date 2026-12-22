import 'package:flutter/material.dart';

import '../theme/decorations.dart';

/// 未读角标：数字模式（超过 [maxCount] 显示 `99+`）或小红点模式。
class UnreadBadge extends StatelessWidget {
  const UnreadBadge({
    required this.count,
    super.key,
    this.maxCount = 99,
    this.showDot = false,
  });

  final int count;
  final int maxCount;
  final bool showDot;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Color color = theme.colorScheme.error;

    if (count <= 0) {
      return const SizedBox.shrink();
    }

    if (showDot) {
      return Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      );
    }

    final String text = count > maxCount ? '$maxCount+' : '$count';
    return Semantics(
      label: '未读 $count 条',
      child: Container(
        constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(AppRadii.pill),
        ),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: theme.colorScheme.onError,
            fontSize: 11,
            fontWeight: FontWeight.w600,
            height: 1.2,
          ),
        ),
      ),
    );
  }
}
