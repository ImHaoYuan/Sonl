import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../theme/colors.dart';

/// 用户头像：支持网络图片与昵称首字兜底，可叠加在线状态点。
class UserAvatar extends StatelessWidget {
  const UserAvatar({
    required this.name,
    super.key,
    this.avatar,
    this.size = 48,
    this.showOnlineDot = false,
    this.isOnline = false,
  });

  final String name;

  /// 头像标识或 URL；为空时使用昵称首字兜底。
  final String? avatar;
  final double size;
  final bool showOnlineDot;
  final bool isOnline;

  bool get _isRemoteAvatar =>
      avatar != null &&
      (avatar!.startsWith('http://') || avatar!.startsWith('https://'));

  String get _initial {
    final String trimmed = name.trim();
    return trimmed.isEmpty ? '?' : trimmed.substring(0, 1);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AppTokens tokens = context.tokens;

    final Widget fallback = ColoredBox(
      color: theme.colorScheme.primaryContainer,
      child: Center(
        child: Text(
          _initial,
          style: TextStyle(
            fontSize: size * 0.4,
            fontWeight: FontWeight.w600,
            color: theme.colorScheme.onPrimaryContainer,
          ),
        ),
      ),
    );

    final Widget avatarWidget = ClipOval(
      child: SizedBox(
        width: size,
        height: size,
        child: _isRemoteAvatar
            ? Image.network(
                avatar!,
                fit: BoxFit.cover,
                errorBuilder: (
                  BuildContext context,
                  Object error,
                  StackTrace? stack,
                ) => fallback,
              )
            : fallback,
      ),
    );

    if (!showOnlineDot) {
      return avatarWidget;
    }

    final double dotSize = size * 0.3;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          avatarWidget,
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              width: dotSize,
              height: dotSize,
              decoration: BoxDecoration(
                color: isOnline ? AppColors.success : tokens.textSecondary,
                shape: BoxShape.circle,
                border: Border.all(color: tokens.card, width: 2),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
