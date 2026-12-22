import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/network/error_mapper.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/decorations.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/loading_view.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/section_title.dart';
import '../../core/widgets/user_avatar.dart';
import '../../data/models/conversation.dart';
import '../../data/models/user.dart';
import '../../data/repositories/repository_providers.dart';
import '../contacts/contact_providers.dart';
import 'group_providers.dart';

/// 创建群聊：填写群名并勾选好友。
class CreateGroupPage extends ConsumerStatefulWidget {
  const CreateGroupPage({super.key});

  @override
  ConsumerState<CreateGroupPage> createState() => _CreateGroupPageState();
}

class _CreateGroupPageState extends ConsumerState<CreateGroupPage> {
  final TextEditingController _nameController = TextEditingController();
  final Set<String> _selected = <String>{};
  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final String name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _error = '请输入群名称');
      return;
    }
    if (name.length > 30) {
      setState(() => _error = '群名称最多 30 个字符');
      return;
    }
    if (_selected.isEmpty) {
      setState(() => _error = '至少选择 1 位好友');
      return;
    }
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      final Conversation conversation = await ref
          .read(conversationRepositoryProvider)
          .create(
            type: ConversationType.group,
            memberIds: _selected.toList(growable: false),
            name: name,
          );
      ref.invalidate(groupsProvider);
      if (!mounted) {
        return;
      }
      context.pushReplacement('/chat/${conversation.id}');
    } on AppException catch (error) {
      if (!mounted) {
        return;
      }
      setState(() => _error = error.message);
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AppTokens tokens = context.tokens;
    final AsyncValue<List<User>> async = ref.watch(friendsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('创建群聊')),
      body: async.when(
        loading: () => const LoadingView(),
        error: (Object error, StackTrace stackTrace) => EmptyState(
          icon: Icons.cloud_off,
          title: '好友加载失败',
          description: error is AppException ? error.message : '请稍后重试',
          actionLabel: '重试',
          onAction: () => ref.invalidate(friendsProvider),
        ),
        data: (List<User> friends) {
          if (friends.isEmpty) {
            return const EmptyState(
              icon: Icons.people_outline,
              title: '还没有好友',
              description: '先添加好友，再一起建群',
            );
          }
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: <Widget>[
              AppTextField(
                controller: _nameController,
                label: '群名称',
                hintText: '例如：周末小分队',
                maxLength: 30,
                textInputAction: TextInputAction.done,
              ),
              const SizedBox(height: AppSpacing.lg),
              SectionTitle(title: '选择好友', subtitle: '已选 ${_selected.length} 人'),
              ...friends.map((User friend) {
                return Container(
                  margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: Material(
                    color: tokens.card,
                    borderRadius: BorderRadius.circular(tokens.cardRadius),
                    clipBehavior: Clip.antiAlias,
                    child: CheckboxListTile(
                      value: _selected.contains(friend.id),
                      onChanged: (bool? selected) {
                        setState(() {
                          if (selected ?? false) {
                            _selected.add(friend.id);
                          } else {
                            _selected.remove(friend.id);
                          }
                        });
                      },
                      secondary: UserAvatar(
                        name: friend.nickname,
                        avatar: friend.avatar,
                        size: 40,
                      ),
                      title: Text(
                        friend.nickname,
                        style: theme.textTheme.titleMedium,
                      ),
                      subtitle: Text(
                        friend.online ? '在线' : '离线',
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                  ),
                );
              }),
              if (_error != null) ...<Widget>[
                const SizedBox(height: AppSpacing.md),
                Text(
                  _error!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.lg),
              PrimaryButton(
                label: '创建群聊',
                isLoading: _submitting,
                onPressed: _submit,
              ),
            ],
          );
        },
      ),
    );
  }
}
