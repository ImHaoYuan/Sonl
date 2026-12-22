import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/decorations.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/cloud_header.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/loading_view.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/section_title.dart';
import '../../core/widgets/unread_badge.dart';
import '../../core/widgets/user_avatar.dart';

/// 组件库示例页：B2 验收用，集中展示 8 个通用组件的默认形态与交互。
class WidgetGalleryPage extends StatelessWidget {
  const WidgetGalleryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final AppTokens tokens = context.tokens;

    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: <Widget>[
          const CloudHeader(
            title: '通用组件库',
            subtitle: 'B2 · 粉色主题 · 云朵装饰',
            showBackButton: true,
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const SectionTitle(title: '按钮', subtitle: '主按钮与加载态'),
                const SizedBox(height: AppSpacing.md),
                PrimaryButton(label: '主按钮', onPressed: () {}),
                const SizedBox(height: AppSpacing.md),
                const PrimaryButton(label: '加载中', isLoading: true),
                const SizedBox(height: AppSpacing.xl),
                const SectionTitle(title: '输入框', subtitle: '标签与图标'),
                const SizedBox(height: AppSpacing.md),
                const AppTextField(
                  label: '昵称',
                  hintText: '请输入昵称',
                  prefixIcon: Icons.person_outline,
                ),
                const SizedBox(height: AppSpacing.xl),
                const SectionTitle(title: '头像与角标', subtitle: '在线状态与未读数'),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: const <Widget>[
                    UserAvatar(
                      name: '云朵一号',
                      showOnlineDot: true,
                      isOnline: true,
                    ),
                    SizedBox(width: AppSpacing.md),
                    UserAvatar(name: '云朵二号', size: 56),
                    SizedBox(width: AppSpacing.md),
                    UnreadBadge(count: 3),
                    SizedBox(width: AppSpacing.sm),
                    UnreadBadge(count: 120),
                    SizedBox(width: AppSpacing.sm),
                    UnreadBadge(count: 1, showDot: true),
                  ],
                ),
                const SizedBox(height: AppSpacing.xl),
                const SectionTitle(title: '空状态', subtitle: '图标、文案与操作'),
                const SizedBox(height: AppSpacing.md),
                Container(
                  height: 240,
                  decoration: BoxDecoration(
                    color: tokens.card,
                    borderRadius: BorderRadius.circular(tokens.cardRadius),
                  ),
                  child: EmptyState(
                    title: '暂无会话',
                    description: '去找好友聊聊吧',
                    actionLabel: '添加好友',
                    onAction: () {},
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                const SectionTitle(title: '加载态', subtitle: '统一转圈与文案'),
                const SizedBox(height: AppSpacing.md),
                const SizedBox(height: 120, child: LoadingView()),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
