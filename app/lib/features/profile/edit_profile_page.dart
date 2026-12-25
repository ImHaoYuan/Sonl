import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/network/error_mapper.dart';
import '../../core/providers.dart';
import '../../core/theme/decorations.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/section_title.dart';
import '../../core/widgets/user_avatar.dart';
import '../auth/auth_controller.dart';

const List<String> builtinAvatars = [
  'avatar_01',
  'avatar_02',
  'avatar_03',
  'avatar_04',
  'avatar_05',
  'avatar_06',
];

/// 编辑资料页：昵称（1–20 字符）、个性签名（≤100 字符）与内置头像。
class EditProfilePage extends ConsumerStatefulWidget {
  const EditProfilePage({super.key});

  @override
  ConsumerState<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends ConsumerState<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();
  final _nickname = TextEditingController();
  final _bio = TextEditingController();
  String? _avatar;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final user = ref.read(authControllerProvider).user;
    _nickname.text = user?.nickname ?? '';
    _bio.text = user?.bio ?? '';
    _avatar = user?.avatar;
  }

  @override
  void dispose() {
    _nickname.dispose();
    _bio.dispose();
    super.dispose();
  }

  String? _validateNickname(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return '请输入昵称';
    if (text.runes.length > 20) return '昵称最多 20 个字符';
    return null;
  }

  String? _validateBio(String? value) {
    final text = value?.trim() ?? '';
    if (text.runes.length > 100) return '个性签名最多 100 个字符';
    return null;
  }

  Future<void> _save() async {
    if (_saving) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final bio = _bio.text.trim();
      final updated = await ref.read(userRepositoryProvider).updateMe(
        nickname: _nickname.text.trim(),
        avatar: _avatar,
        bio: bio.isEmpty ? null : bio,
      );
      ref.read(authControllerProvider.notifier).updateCurrentUser(updated);
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('资料已更新')));
      context.pop();
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } catch (_) {
      if (mounted) setState(() => _error = '保存失败，请稍后重试');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final previewName = _nickname.text.trim().isEmpty
        ? '我'
        : _nickname.text.trim();
    return Scaffold(
      appBar: AppBar(title: const Text('编辑资料')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SectionTitle(title: '头像'),
                      Center(
                        child: UserAvatar(
                          name: previewName,
                          avatar: _avatar,
                          radius: 36,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.sm,
                        alignment: WrapAlignment.center,
                        children: [
                          for (final avatar in builtinAvatars)
                            _AvatarChoice(
                              key: ValueKey('edit-avatar-$avatar'),
                              name: previewName,
                              avatar: avatar,
                              selected: _avatar == avatar,
                              onTap: () => setState(() => _avatar = avatar),
                            ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Center(
                        child: TextButton.icon(
                          key: const ValueKey('edit-avatar-clear'),
                          onPressed: _avatar == null
                              ? null
                              : () => setState(() => _avatar = null),
                          icon: const Icon(Icons.person_outline_rounded),
                          label: const Text('使用首字头像'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppTextField(
                        fieldKey: const ValueKey('edit-nickname'),
                        controller: _nickname,
                        label: '昵称',
                        hint: '1–20 个字符',
                        prefixIcon: Icons.badge_outlined,
                        validator: _validateNickname,
                        onChanged: (_) => setState(() {}),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      AppTextField(
                        fieldKey: const ValueKey('edit-bio'),
                        controller: _bio,
                        label: '个性签名',
                        hint: '最多 100 个字符',
                        prefixIcon: Icons.edit_note_rounded,
                        maxLines: 3,
                        validator: _validateBio,
                      ),
                    ],
                  ),
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: AppSpacing.md),
                Text(
                  _error!,
                  key: const ValueKey('edit-error'),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.xl),
              PrimaryButton(
                key: const ValueKey('edit-save'),
                label: '保存',
                icon: Icons.check_rounded,
                loading: _saving,
                onPressed: _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AvatarChoice extends StatelessWidget {
  const _AvatarChoice({
    super.key,
    required this.name,
    required this.avatar,
    required this.selected,
    required this.onTap,
  });

  final String name;
  final String avatar;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Container(
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: selected ? colors.primary : colors.surface,
            width: 2,
          ),
        ),
        child: UserAvatar(name: name, avatar: avatar, radius: 22),
      ),
    );
  }
}
