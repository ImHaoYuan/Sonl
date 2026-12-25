import 'package:flutter/material.dart';

/// 保活子页的平滑切换容器：替代 [IndexedStack]。
///
/// 所有子页始终保留在树中（状态不丢失）；切换时旧页淡出并轻微下移，
/// 新页淡入并轻微上移。隐藏页禁用交互、语义与 Ticker，避免误触和后台耗电。
class AnimatedIndexedStack extends StatelessWidget {
  const AnimatedIndexedStack({
    super.key,
    required this.index,
    required this.children,
    this.duration = const Duration(milliseconds: 220),
    this.curve = Curves.easeOutCubic,
    this.slideOffset = const Offset(0, 0.025),
  }) : assert(index >= 0 && index < children.length);

  /// 当前显示的子页下标。
  final int index;

  final List<Widget> children;
  final Duration duration;
  final Curve curve;

  /// 切换时的位移比例（默认轻微上移 2.5%）。
  final Offset slideOffset;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        for (var i = 0; i < children.length; i++)
          KeyedSubtree(
            key: ValueKey('animated-indexed-stack-item-$i'),
            child: _AnimatedIndexedStackChild(
              active: i == index,
              duration: duration,
              curve: curve,
              slideOffset: slideOffset,
              child: children[i],
            ),
          ),
      ],
    );
  }
}

class _AnimatedIndexedStackChild extends StatelessWidget {
  const _AnimatedIndexedStackChild({
    required this.active,
    required this.duration,
    required this.curve,
    required this.slideOffset,
    required this.child,
  });

  final bool active;
  final Duration duration;
  final Curve curve;
  final Offset slideOffset;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      ignoring: !active,
      child: ExcludeSemantics(
        excluding: !active,
        child: AnimatedSlide(
          offset: active ? Offset.zero : slideOffset,
          duration: duration,
          curve: curve,
          child: AnimatedOpacity(
            opacity: active ? 1 : 0,
            duration: duration,
            curve: curve,
            // TickerMode 仅包裹页面内容：隐藏页（或正在退场的页）内部动画停止，
            // 同时不影响外层淡出/位移动画正常走完。
            child: TickerMode(enabled: active, child: child),
          ),
        ),
      ),
    );
  }
}
