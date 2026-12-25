import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../core/storage/app_settings.dart';
import '../../core/theme/decorations.dart';
import '../auth/auth_controller.dart';

/// 设置页：提示音开关、深色模式（系统/浅色/深色）、通知权限、关于与退出登录。
class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  Future<void> _requestNotifications(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final granted = await ref.read(localNotifierProvider).requestPermission();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          granted ? '通知权限已开启' : '未获得通知权限，仍会显示应用内提示',
        ),
      ),
    );
  }

  void _showAbout(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('关于 Sonl'),
        content: const Text(
          'Sonl 即时通信客户端\n版本 1.0.0\n\nSW1005 Flutter 移动应用开发课程项目\n在云端遇见你',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('知道了'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final settings = ref.watch(appSettingsProvider);
    final controller = ref.read(appSettingsProvider.notifier);
    return Scaffold(
      appBar: AppBar(title: const Text('设置')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            Card(
              child: SwitchListTile(
                key: const ValueKey('settings-sound'),
                secondary: const Icon(Icons.notifications_active_outlined),
                title: const Text('新消息提示音'),
                subtitle: const Text('收到新消息时播放提示音并震动'),
                value: settings.soundEnabled,
                onChanged: (value) => controller.setSoundEnabled(value),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('深色模式', style: theme.textTheme.titleMedium),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      '跟随系统、始终浅色或始终深色',
                      style: theme.textTheme.bodySmall,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    SizedBox(
                      width: double.infinity,
                      child: SegmentedButton<ThemeMode>(
                        key: const ValueKey('settings-theme'),
                        showSelectedIcon: false,
                        segments: const [
                          ButtonSegment(
                            value: ThemeMode.system,
                            label: Text('系统'),
                          ),
                          ButtonSegment(
                            value: ThemeMode.light,
                            label: Text('浅色'),
                          ),
                          ButtonSegment(
                            value: ThemeMode.dark,
                            label: Text('深色'),
                          ),
                        ],
                        selected: {settings.themeMode},
                        onSelectionChanged: (selection) =>
                            controller.setThemeMode(selection.first),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Card(
              child: Column(
                children: [
                  ListTile(
                    key: const ValueKey('settings-notifications'),
                    leading: const Icon(Icons.notifications_outlined),
                    title: const Text('通知权限'),
                    subtitle: const Text('允许后台消息系统通知'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => _requestNotifications(context, ref),
                  ),
                  const Divider(
                    indent: AppSpacing.lg,
                    endIndent: AppSpacing.lg,
                  ),
                  ListTile(
                    key: const ValueKey('settings-about'),
                    leading: const Icon(Icons.info_outline_rounded),
                    title: const Text('关于'),
                    subtitle: const Text('Sonl 1.0.0'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => _showAbout(context),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            OutlinedButton.icon(
              key: const ValueKey('settings-logout'),
              onPressed: () => ref.read(authControllerProvider.notifier).logout(),
              icon: const Icon(Icons.logout_rounded),
              label: const Text('退出登录'),
              style: OutlinedButton.styleFrom(
                foregroundColor: theme.colorScheme.error,
                minimumSize: const Size.fromHeight(48),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
