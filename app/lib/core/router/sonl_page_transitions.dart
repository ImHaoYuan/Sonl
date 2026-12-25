import 'package:flutter/material.dart';

/// Sonl 全局页面转场：新页淡入 + 轻微上移与缩放，返回时反向淡出；
/// 被覆盖的旧页轻微缩小并淡出，退出/返回后恢复。
class SonlPageTransitionsBuilder extends PageTransitionsBuilder {
  const SonlPageTransitionsBuilder();

  /// 进入新页时长。
  static const Duration forwardDuration = Duration(milliseconds: 260);

  /// 返回上一页时长（略快，减少等待感）。
  static const Duration reverseDuration = Duration(milliseconds: 220);

  static const Curve curve = Curves.easeOutCubic;

  static final Animatable<double> _fadeIn = Tween<double>(begin: 0.0, end: 1.0);

  static final Animatable<Offset> _slideUp = Tween<Offset>(
    begin: const Offset(0.0, 0.04),
    end: Offset.zero,
  );

  static final Animatable<double> _enterScale = Tween<double>(
    begin: 0.985,
    end: 1.0,
  );

  static final Animatable<double> _coveredFade = Tween<double>(
    begin: 1.0,
    end: 0.86,
  );

  static final Animatable<double> _coveredScale = Tween<double>(
    begin: 1.0,
    end: 0.97,
  );

  @override
  Duration get transitionDuration => forwardDuration;

  @override
  Duration get reverseTransitionDuration => reverseDuration;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    // 系统开启“移除动画/减弱动态效果”时直接呈现。
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      return child;
    }

    final curved = animation.drive(CurveTween(curve: curve));
    final secondaryCurved = secondaryAnimation.drive(CurveTween(curve: curve));

    return FadeTransition(
      opacity: curved.drive(_fadeIn),
      child: SlideTransition(
        position: curved.drive(_slideUp),
        child: ScaleTransition(
          scale: curved.drive(_enterScale),
          child: FadeTransition(
            opacity: secondaryCurved.drive(_coveredFade),
            child: ScaleTransition(
              scale: secondaryCurved.drive(_coveredScale),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}
