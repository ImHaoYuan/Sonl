import 'package:flutter/material.dart';

/// 品牌色板：全项目唯一允许出现 `Color(0x...)` 的地方，
/// 页面与组件一律通过 `Theme.of(context)` / `context.tokens` 取色。
abstract final class AppColors {
  // 品牌色
  static const Color primary = Color(0xFFF06292);
  static const Color primarySoft = Color(0xFFFFD9E4);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color onPrimarySoft = Color(0xFF3E3037);

  // 浅色模式
  static const Color background = Color(0xFFFFF6F9);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceHigh = Color(0xFFFFF0F5);
  static const Color textPrimary = Color(0xFF3E3037);
  static const Color textSecondary = Color(0xFF7A6570);
  static const Color divider = Color(0xFFF3DFE7);
  static const Color cloud = Color(0xFFFFE4EE);
  static const Color shadow = Color(0x14F06292);
  static const Color primaryContainer = Color(0xFFFFD9E4);
  static const Color onPrimaryContainer = Color(0xFF3E3037);
  static const Color secondaryContainer = Color(0xFFFCE8F0);
  static const Color onSecondaryContainer = Color(0xFF3E3037);
  static const Color accent = Color(0xFFC2185B);
  static const Color error = Color(0xFFB3261E);
  static const Color onError = Color(0xFFFFFFFF);
  static const Color errorContainer = Color(0xFFFFE4E4);
  static const Color onErrorContainer = Color(0xFF6B1A1A);

  // 深色模式
  static const Color darkBackground = Color(0xFF1E1A1D);
  static const Color darkSurface = Color(0xFF2A2428);
  static const Color darkSurfaceHigh = Color(0xFF372F34);
  static const Color darkPrimarySoft = Color(0xFF4A2D39);
  static const Color darkOnPrimarySoft = Color(0xFFFFD9E4);
  static const Color darkPrimaryContainer = Color(0xFF4A2D39);
  static const Color darkOnPrimaryContainer = Color(0xFFFFD9E4);
  static const Color darkSecondaryContainer = Color(0xFF372F34);
  static const Color darkOnSecondaryContainer = Color(0xFFF6E9EF);
  static const Color darkAccent = Color(0xFFFFB1C8);
  static const Color darkTextPrimary = Color(0xFFF6E9EF);
  static const Color darkTextSecondary = Color(0xFFBBA6B0);
  static const Color darkDivider = Color(0xFF3A3136);
  static const Color darkCloud = Color(0xFF4A3A42);
  static const Color darkShadow = Color(0x33000000);
  static const Color darkError = Color(0xFFFFB4AB);
  static const Color darkOnError = Color(0xFF690005);
  static const Color darkErrorContainer = Color(0xFF5A2A2E);
  static const Color darkOnErrorContainer = Color(0xFFFFE4E4);

  // 语义色
  static const Color success = Color(0xFF66BB6A);
  static const Color warning = Color(0xFFFFB74D);
  static const Color danger = Color(0xFFE57373);

  // 内置头像（avatar_01 ~ avatar_06）底色
  static const List<Color> builtinAvatars = [
    Color(0xFFFFD6E0),
    Color(0xFFFFE7C2),
    Color(0xFFD9F2E6),
    Color(0xFFD6E6FF),
    Color(0xFFE8DBFF),
    Color(0xFFFFDCCB),
  ];
}
