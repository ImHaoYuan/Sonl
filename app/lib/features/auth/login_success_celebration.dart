import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/decorations.dart';
import '../../rive/sonl_rive_view.dart';
import 'login_success_trigger.dart';

/// 首页上的登录成功 Rive 庆祝层：触发一次、短暂展示后自动消失。
class LoginSuccessCelebration extends ConsumerStatefulWidget {
  const LoginSuccessCelebration({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<LoginSuccessCelebration> createState() =>
      _LoginSuccessCelebrationState();
}

class _LoginSuccessCelebrationState
    extends ConsumerState<LoginSuccessCelebration> {
  int _trigger = 0;
  bool _visible = false;
  bool _checkedInitial = false;
  Timer? _timer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_checkedInitial) return;
    _checkedInitial = true;
    final trigger = ref.read(loginSuccessTriggerProvider);
    if (ref.read(loginSuccessTriggerProvider.notifier).consumePending()) {
      _play(trigger, initial: true);
    }
  }

  void _play(int trigger, {bool initial = false}) {
    if (MediaQuery.maybeOf(context)?.disableAnimations == true) return;
    _timer?.cancel();
    if (initial) {
      _trigger = trigger;
      _visible = true;
    } else {
      setState(() {
        _trigger = trigger;
        _visible = true;
      });
    }
    _timer = Timer(const Duration(milliseconds: 1800), () {
      if (mounted) setState(() => _visible = false);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<int>(loginSuccessTriggerProvider, (_, next) {
      final notifier = ref.read(loginSuccessTriggerProvider.notifier);
      if (notifier.consumePending()) _play(next);
    });
    final theme = Theme.of(context);
    return Stack(
      children: [
        widget.child,
        if (_visible)
          Positioned.fill(
            child: IgnorePointer(
              child: Center(
                child: Card(
                  key: const ValueKey('login-success-overlay'),
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SonlRiveView(
                          asset: 'assets/rive/login_success.riv',
                          stateMachine: 'LoginSM',
                          inputName: 'play',
                          trigger: _trigger,
                          width: 160,
                          height: 96,
                          semanticLabel: '登录成功动画',
                          fallback: Icon(
                            Icons.check_circle_rounded,
                            size: 56,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text('登录成功', style: theme.textTheme.titleMedium),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
