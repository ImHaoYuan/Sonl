import 'package:flutter/material.dart';

import '../router/sonl_page_transitions.dart';
import 'colors.dart';
import 'decorations.dart';
import 'typography.dart';

/// 项目级设计令牌：`ThemeData` 之外的自定义语义（云朵色、卡片圆角、阴影等），
/// 页面通过 `context.tokens` 取用，便于后续扩展与深色模式切换。
@immutable
class AppTokens extends ThemeExtension<AppTokens> {
  const AppTokens({
    required this.background,
    required this.card,
    required this.textPrimary,
    required this.textSecondary,
    required this.divider,
    required this.cloud,
    required this.accent,
    required this.cardRadius,
    required this.buttonRadius,
    required this.pagePadding,
    required this.cardShadow,
  });

  final Color background;
  final Color card;
  final Color textPrimary;
  final Color textSecondary;
  final Color divider;
  final Color cloud;
  final Color accent;
  final double cardRadius;
  final double buttonRadius;
  final EdgeInsets pagePadding;
  final List<BoxShadow> cardShadow;

  @override
  AppTokens copyWith({
    Color? background,
    Color? card,
    Color? textPrimary,
    Color? textSecondary,
    Color? divider,
    Color? cloud,
    Color? accent,
    double? cardRadius,
    double? buttonRadius,
    EdgeInsets? pagePadding,
    List<BoxShadow>? cardShadow,
  }) {
    return AppTokens(
      background: background ?? this.background,
      card: card ?? this.card,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      divider: divider ?? this.divider,
      cloud: cloud ?? this.cloud,
      accent: accent ?? this.accent,
      cardRadius: cardRadius ?? this.cardRadius,
      buttonRadius: buttonRadius ?? this.buttonRadius,
      pagePadding: pagePadding ?? this.pagePadding,
      cardShadow: cardShadow ?? this.cardShadow,
    );
  }

  @override
  AppTokens lerp(AppTokens? other, double t) {
    if (other is! AppTokens) {
      return this;
    }
    return AppTokens(
      background: Color.lerp(background, other.background, t)!,
      card: Color.lerp(card, other.card, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
      cloud: Color.lerp(cloud, other.cloud, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      cardRadius: cardRadius + (other.cardRadius - cardRadius) * t,
      buttonRadius: buttonRadius + (other.buttonRadius - buttonRadius) * t,
      pagePadding: EdgeInsets.lerp(pagePadding, other.pagePadding, t)!,
      cardShadow: BoxShadow.lerpList(cardShadow, other.cardShadow, t)!,
    );
  }
}

/// 便捷读取设计令牌。
extension AppTokensX on BuildContext {
  AppTokens get tokens => Theme.of(this).extension<AppTokens>()!;
}

/// 主题装配：浅色/深色共用同一套令牌与组件主题，页面不写死样式。
abstract final class AppTheme {
  static ThemeData light() => _build(
    brightness: Brightness.light,
    background: AppColors.background,
    surface: AppColors.surface,
    textPrimary: AppColors.textPrimary,
    textSecondary: AppColors.textSecondary,
    divider: AppColors.divider,
    cloud: AppColors.cloud,
    cardShadow: AppShadows.card,
  );

  static ThemeData dark() => _build(
    brightness: Brightness.dark,
    background: AppColors.darkBackground,
    surface: AppColors.darkSurface,
    textPrimary: AppColors.darkTextPrimary,
    textSecondary: AppColors.darkTextSecondary,
    divider: AppColors.darkDivider,
    cloud: AppColors.darkCloud,
    cardShadow: AppShadows.darkCard,
  );

  static ThemeData _build({
    required Brightness brightness,
    required Color background,
    required Color surface,
    required Color textPrimary,
    required Color textSecondary,
    required Color divider,
    required Color cloud,
    required List<BoxShadow> cardShadow,
  }) {
    final textTheme = AppTypography.textTheme(
      primary: textPrimary,
      secondary: textSecondary,
    );
    final isDark = brightness == Brightness.dark;
    final scheme =
        ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          brightness: brightness,
        ).copyWith(
          primary: AppColors.primary,
          onPrimary: AppColors.onPrimary,
          primaryContainer: isDark
              ? AppColors.darkPrimaryContainer
              : AppColors.primaryContainer,
          onPrimaryContainer: isDark
              ? AppColors.darkOnPrimaryContainer
              : AppColors.onPrimaryContainer,
          secondaryContainer: isDark
              ? AppColors.darkSecondaryContainer
              : AppColors.secondaryContainer,
          onSecondaryContainer: isDark
              ? AppColors.darkOnSecondaryContainer
              : AppColors.onSecondaryContainer,
          surface: surface,
          onSurface: textPrimary,
          onSurfaceVariant: textSecondary,
          surfaceContainerHighest: isDark
              ? AppColors.darkSurfaceHigh
              : AppColors.surfaceHigh,
          outline: textSecondary,
          error: isDark ? AppColors.darkError : AppColors.error,
          onError: isDark ? AppColors.darkOnError : AppColors.onError,
          errorContainer: isDark
              ? AppColors.darkErrorContainer
              : AppColors.errorContainer,
          onErrorContainer: isDark
              ? AppColors.darkOnErrorContainer
              : AppColors.onErrorContainer,
        );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      textTheme: textTheme,
      // 全平台统一使用 Sonl 页面转场（淡入 + 轻微上移/缩放，返回反向淡出）。
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: <TargetPlatform, PageTransitionsBuilder>{
          TargetPlatform.android: SonlPageTransitionsBuilder(),
          TargetPlatform.fuchsia: SonlPageTransitionsBuilder(),
          TargetPlatform.iOS: SonlPageTransitionsBuilder(),
          TargetPlatform.macOS: SonlPageTransitionsBuilder(),
          TargetPlatform.windows: SonlPageTransitionsBuilder(),
          TargetPlatform.linux: SonlPageTransitionsBuilder(),
        },
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: textPrimary,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: textTheme.titleLarge,
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.lg),
        ),
      ),
      dividerTheme: DividerThemeData(color: divider, thickness: 1, space: 1),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        hintStyle: TextStyle(color: textSecondary),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
          borderSide: BorderSide(color: scheme.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
          borderSide: BorderSide(color: scheme.error, width: 1.5),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 48),
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          textStyle: textTheme.labelLarge,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.lg),
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surface,
        indicatorColor: scheme.primaryContainer,
        elevation: 0,
        height: 64,
        labelTextStyle: WidgetStateProperty.resolveWith<TextStyle>((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
            color: selected ? scheme.onSurface : scheme.onSurfaceVariant,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith<IconThemeData>((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected
                ? scheme.onPrimaryContainer
                : scheme.onSurfaceVariant,
          );
        }),
      ),
      extensions: <ThemeExtension<dynamic>>[
        AppTokens(
          background: background,
          card: surface,
          textPrimary: textPrimary,
          textSecondary: textSecondary,
          divider: divider,
          cloud: cloud,
          accent: isDark ? AppColors.darkAccent : AppColors.accent,
          cardRadius: AppRadii.lg,
          buttonRadius: AppRadii.lg,
          pagePadding: AppSpacing.page,
          cardShadow: cardShadow,
        ),
      ],
    );
  }
}
