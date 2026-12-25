import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:rive/rive.dart';

/// Sonl 原创 Rive 动画的通用包装。
///
/// 由 D 部分独占维护，不依赖 B 的 core/widgets，也不修改 C 的聊天页。
/// 业务侧通过 [trigger] 计数变化触发状态机中的 trigger 输入；
/// 资产缺失时降级为静态占位，不阻塞页面。
class SonlRiveView extends StatefulWidget {
  const SonlRiveView({
    super.key,
    required this.asset,
    required this.stateMachine,
    required this.inputName,
    this.trigger = 0,
    this.width = 160,
    this.height = 90,
    this.fit = BoxFit.contain,
    this.semanticLabel,
    this.fallback,
  });

  final String asset;
  final String stateMachine;
  final String inputName;

  /// 每次自增表示触发一次动画；0 表示只播放待机态。
  final int trigger;

  final double width;
  final double height;
  final BoxFit fit;
  final String? semanticLabel;

  /// 资产缺失/状态机异常时的降级组件；不传时显示内置粉色占位图标。
  final Widget? fallback;

  @override
  State<SonlRiveView> createState() => _SonlRiveViewState();
}

class _SonlRiveViewState extends State<SonlRiveView> {
  StateMachineController? _controller;
  SMITrigger? _input;
  RiveFile? _riveFile;
  int? _lastTrigger;
  bool _assetReady = false;
  bool _assetFailed = false;

  @override
  void initState() {
    super.initState();
    _lastTrigger = widget.trigger;
    _preloadAsset();
  }

  @override
  void didUpdateWidget(covariant SonlRiveView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.asset != oldWidget.asset) {
      _controller = null;
      _input = null;
      _riveFile = null;
      _assetReady = false;
      _assetFailed = false;
      _preloadAsset();
    }
    if (widget.trigger != _lastTrigger) {
      _lastTrigger = widget.trigger;
      _fire();
    }
  }

  Future<void> _preloadAsset() async {
    // Widget 测试进程没有 rive_common 原生库，rive 0.13 的内部字体初始化会把
    // 缺失动态库错误抛到根 Zone 导致测试失败；测试环境直接走降级占位。
    if (!kIsWeb && Platform.environment.containsKey('FLUTTER_TEST')) {
      if (mounted) setState(() => _assetFailed = true);
      return;
    }
    try {
      // 同时完成 Rive 解码；原生库缺失或文件损坏时直接降级，不抛出未捕获异常。
      final file = await RiveFile.asset(widget.asset);
      if (mounted) {
        setState(() {
          _riveFile = file;
          _assetReady = true;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _assetFailed = true);
    }
  }

  void _onInit(Artboard artboard) {
    final controller = StateMachineController.fromArtboard(
      artboard,
      widget.stateMachine,
    );
    if (controller == null) {
      // 状态机名不匹配时仍显示静态画面，不让页面崩溃。
      if (mounted) setState(() => _assetFailed = true);
      return;
    }
    artboard.addController(controller);
    final input = controller.findInput<bool>(widget.inputName);
    if (!mounted) return;
    setState(() {
      _controller = controller;
      _input = input is SMITrigger ? input : null;
    });
    if ((_lastTrigger ?? 0) > 0) _fire();
  }

  void _fire() {
    _input?.fire();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  Widget _fallback() {
    final custom = widget.fallback;
    if (custom != null) return custom;
    final theme = Theme.of(context);
    return Container(
      width: widget.width,
      height: widget.height,
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Icon(
        Icons.auto_awesome_rounded,
        color: theme.colorScheme.primary,
        size: widget.height * 0.42,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final file = _riveFile;
    if (_assetFailed) return _fallback();
    if (!_assetReady || file == null) {
      return SizedBox(width: widget.width, height: widget.height);
    }

    return Semantics(
      label: widget.semanticLabel ?? '动画',
      child: SizedBox(
        width: widget.width,
        height: widget.height,
        child: RiveAnimation.direct(
          file,
          stateMachines: [widget.stateMachine],
          onInit: _onInit,
          fit: widget.fit,
        ),
      ),
    );
  }
}
