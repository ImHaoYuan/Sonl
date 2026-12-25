import 'package:flutter/material.dart';

import '../theme/colors.dart';

/// 内置头像标识 `avatar_01` ~ `avatar_06` 对应 0~5 的下标；其他值返回 null。
int? builtinAvatarIndex(String? avatar) {
  final value = avatar?.trim() ?? '';
  if (!value.startsWith('avatar_')) return null;
  final index = int.tryParse(value.substring(7));
  if (index == null || index < 1 || index > AppColors.builtinAvatars.length) {
    return null;
  }
  return index - 1;
}

/// 通用头像：支持网络图片、内置头像标识与首字占位；可叠加在线状态点。
class UserAvatar extends StatelessWidget {
  const UserAvatar({
    super.key,
    required this.name,
    this.avatar,
    this.radius = 22,
    this.online,
  });

  final String name;
  final String? avatar;
  final double radius;
  final bool? online;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final textStyle = theme.textTheme.titleMedium;
    final trimmed = name.trim();
    final initial = trimmed.isEmpty ? '?' : trimmed.characters.first;
    final url = Uri.tryParse(avatar ?? '');
    final hasImage = url != null &&
        (url.scheme == 'http' || url.scheme == 'https') &&
        url.host.isNotEmpty;
    final builtinIndex = builtinAvatarIndex(avatar);
    final builtinColor = builtinIndex == null
        ? null
        : AppColors.builtinAvatars[builtinIndex];

    final avatarWidget = CircleAvatar(
      radius: radius,
      backgroundColor: builtinColor ?? colors.primaryContainer,
      foregroundColor: builtinIndex != null
          ? AppColors.textPrimary
          : colors.onPrimaryContainer,
      child: hasImage
          ? ClipOval(
              child: Image.network(
                avatar!,
                width: radius * 2,
                height: radius * 2,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Text(
                  initial,
                  style: textStyle?.copyWith(fontSize: radius * 0.8),
                ),
              ),
            )
          : Text(
              initial,
              style: textStyle?.copyWith(fontSize: radius * 0.8),
            ),
    );

    if (online == null) return avatarWidget;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        avatarWidget,
        Positioned(
          right: 0,
          bottom: 0,
          child: Container(
            width: radius * 0.55,
            height: radius * 0.55,
            decoration: BoxDecoration(
              color: online! ? AppColors.success : colors.outline,
              shape: BoxShape.circle,
              border: Border.all(color: colors.surface, width: 2),
            ),
          ),
        ),
      ],
    );
  }
}
