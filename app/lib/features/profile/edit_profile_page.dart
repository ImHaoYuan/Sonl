import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/network/error_mapper.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/decorations.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/cloud_header.dart';
import '../../core/widgets/primary_button.dart';
import '../../data/models/user.dart';
import '../auth/auth_controller.dart';
import '../auth/auth_validators.dart';
import '../contacts/contact_providers.dart';
import '../home/conversation_providers.dart';

/// 编辑资料：昵称与个性签名（头像编辑为 P1，暂不开放）。
class EditProfilePage extends ConsumerStatefulWidget {
  const EditProfilePage({super.key});

  @override
  ConsumerState<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends ConsumerState<EditProfilePage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nicknameController;
  late final TextEditingController _bioController;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final User? user = ref.read(authControllerProvider).value?.user;
    _nicknameController = TextEditingController(text: user?.nickname ?? '');
    _bioController = TextEditingController(text: user?.bio ?? '');
  }

  @override
  void dispose() {
    _nicknameController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    final String bio = _bioController.text.trim();
    if (bio.length > 100) {
      setState(() => _error = '个性签名最多 100 个字符');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref
          .read(authControllerProvider.notifier)
          .updateProfile(nickname: _nicknameController.text.trim(), bio: bio);
      ref.invalidate(conversationsProvider);
      ref.invalidate(friendsProvider);
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('资料已更新')));
      context.pop();
    } on AppException catch (error) {
      if (!mounted) {
        return;
      }
      setState(() => _error = error.message);
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AppTokens tokens = context.tokens;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.zero,
          children: <Widget>[
            const CloudHeader(
              title: '编辑资料',
              subtitle: '让好友更容易认出你',
              showBackButton: true,
            ),
            Padding(
              padding: tokens.pagePadding.copyWith(top: AppSpacing.xl),
              child: Form(
                key: _formKey,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    AppTextField(
                      controller: _nicknameController,
                      label: '昵称',
                      hintText: '展示给好友的名字',
                      prefixIcon: Icons.badge_outlined,
                      maxLength: 20,
                      textInputAction: TextInputAction.next,
                      validator: AuthValidators.nickname,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppTextField(
                      controller: _bioController,
                      label: '个性签名',
                      hintText: '一句话介绍自己（可选）',
                      prefixIcon: Icons.notes_outlined,
                      maxLength: 100,
                      maxLines: 3,
                      textInputAction: TextInputAction.done,
                    ),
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
                    PrimaryButton(
                      label: '保存',
                      isLoading: _saving,
                      onPressed: _submit,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
