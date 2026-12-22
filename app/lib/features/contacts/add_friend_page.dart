import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/error_mapper.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/decorations.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/user_avatar.dart';
import '../../data/models/user_search_item.dart';
import '../../data/repositories/repository_providers.dart';

/// 添加好友页：按用户名/昵称搜索并发起申请。
class AddFriendPage extends ConsumerStatefulWidget {
  const AddFriendPage({super.key});

  @override
  ConsumerState<AddFriendPage> createState() => _AddFriendPageState();
}

class _AddFriendPageState extends ConsumerState<AddFriendPage> {
  final TextEditingController _controller = TextEditingController();
  List<UserSearchItem> _results = const <UserSearchItem>[];
  bool _searching = false;
  bool _searched = false;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    final String keyword = _controller.text.trim();
    if (keyword.isEmpty) {
      setState(() => _error = '请输入用户名或昵称');
      return;
    }
    setState(() {
      _searching = true;
      _error = null;
    });
    try {
      final List<UserSearchItem> results = await ref
          .read(userRepositoryProvider)
          .searchUsers(keyword);
      if (!mounted) {
        return;
      }
      setState(() {
        _results = results;
        _searched = true;
      });
    } on AppException catch (error) {
      if (!mounted) {
        return;
      }
      setState(() => _error = error.message);
    } finally {
      if (mounted) {
        setState(() => _searching = false);
      }
    }
  }

  Future<void> _send(UserSearchItem item) async {
    try {
      await ref
          .read(friendRepositoryProvider)
          .sendRequest(toUserId: item.user.id);
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('好友申请已发送')));
    } on AppException catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AppTokens tokens = context.tokens;

    return Scaffold(
      appBar: AppBar(title: const Text('添加好友')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: <Widget>[
          AppTextField(
            controller: _controller,
            label: '搜索用户',
            hintText: '输入用户名或昵称',
            prefixIcon: Icons.search,
            textInputAction: TextInputAction.search,
            onFieldSubmitted: (_) => _search(),
          ),
          const SizedBox(height: AppSpacing.md),
          PrimaryButton(label: '搜索', isLoading: _searching, onPressed: _search),
          if (_error != null) ...<Widget>[
            const SizedBox(height: AppSpacing.md),
            Text(
              _error!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.xl),
          if (!_searched)
            const EmptyState(
              icon: Icons.person_search,
              title: '搜个好友吧',
              description: '按用户名或昵称搜索，找到后可直接申请',
            )
          else if (_results.isEmpty)
            const EmptyState(
              icon: Icons.person_off_outlined,
              title: '没有找到用户',
              description: '换个关键词再试试',
            )
          else
            ..._results.map(
              (UserSearchItem item) => Container(
                margin: const EdgeInsets.only(bottom: AppSpacing.md),
                child: Material(
                  color: tokens.card,
                  borderRadius: BorderRadius.circular(tokens.cardRadius),
                  clipBehavior: Clip.antiAlias,
                  child: ListTile(
                    leading: UserAvatar(
                      name: item.user.nickname,
                      avatar: item.user.avatar,
                    ),
                    title: Text(
                      item.user.nickname,
                      style: theme.textTheme.titleMedium,
                    ),
                    subtitle: Text(
                      '@${item.user.username}',
                      style: theme.textTheme.bodySmall,
                    ),
                    trailing: item.isFriend
                        ? const Text('已是好友')
                        : TextButton(
                            onPressed: () => _send(item),
                            child: const Text('申请'),
                          ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
