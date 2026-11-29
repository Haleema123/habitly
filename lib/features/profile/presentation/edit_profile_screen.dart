import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:habitly/core/constants/app_colors.dart';
import 'package:habitly/core/constants/fonts.dart';
import 'package:habitly/core/widgets/app_bar_widget.dart';
import 'package:habitly/core/widgets/app_snackbar_widget.dart';
import 'package:habitly/core/widgets/my_button_widget.dart';
import 'package:habitly/core/widgets/my_text_field_widget.dart';
import 'package:habitly/core/widgets/my_text_widget.dart';
import 'package:habitly/features/auth/data/auth_repository.dart';
import 'package:habitly/features/profile/delete_account_dialog.dart';
import 'package:material_ui/material_ui.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final AuthRepository _repo;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _repo = context.read<AuthRepository>();
    _nameController = TextEditingController(
      text: _repo.currentUser?.displayName ?? '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (_saving || !_formKey.currentState!.validate()) return;

    setState(() => _saving = true);
    try {
      await _repo.updateName(_nameController.text);
      if (!mounted) return;
      context.pop();
    } on AuthFailure catch (f) {
      if (!mounted) return;
      setState(() => _saving = false);
      AppSnackBar.show(context, f.message);
    }
  }

  Future<void> _changePassword() async {
    final email = _repo.currentUser?.email;
    if (email == null) return;
    try {
      await _repo.sendPasswordReset(email);
      if (!mounted) return;
      AppSnackBar.show(
        context,
        'We sent a password reset link to $email.',
        type: SnackType.success,
      );
    } on AuthFailure catch (f) {
      if (!mounted) return;
      AppSnackBar.show(context, f.message);
    }
  }
Future<void> _deleteAccount() async {
  final password = await showDialog<String>(
    context: context,
    builder: (_) => const DeleteAccountDialog(),
  );
  if (password == null || !mounted) return;

  setState(() => _saving = true);
  try {
    await _repo.deleteAccount(password);
    if (!mounted) return;
    AppSnackBar.show(
      context,
      'Your account has been deleted.',
      type: SnackType.success,
    );
    context.go('/login');
  } on AuthFailure catch (f) {
    if (!mounted) return;
    setState(() => _saving = false);
    AppSnackBar.show(context, f.message);
  }
}
  @override
  Widget build(BuildContext context) {
    final email = _repo.currentUser?.email ?? '';

    return Scaffold(
      appBar: const MyAppBar(),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        MyText(
                          text: 'Edit profile',
                          style: TextStyle(
                            fontSize: 32,
                            fontFamily: Appfonts.playFairFont,
                            color: AppColors.ivory,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 24),
                        MyTextField(
                          label: 'Full name',
                          hint: 'Your name',
                          isFloating: false,
                          controller: _nameController,
                          keyboardType: TextInputType.name,
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Enter your name'
                              : null,
                        ),
                        MyTextField(
                          label: 'Email',
                          hint: email,
                          isFloating: false,
                          readonly: true,
                          controller: TextEditingController(text: email),
                        ),
                        const SizedBox(height: 4),
                        Material(
                          color: AppColors.surface,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                            side: const BorderSide(color: AppColors.border),
                          ),
                          child: ListTile(
                            onTap: () async {
                              final ok = await showDialog<bool>(
                                context: context,
                                builder: (ctx) => AlertDialog(
                                  backgroundColor: AppColors.surface,
                                  title: const Text('Reset your password?'),
                                  content: Text(
                                    'We will send a reset link to $email.',
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.of(ctx).pop(false),
                                      child: const Text('Cancel'),
                                    ),
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.of(ctx).pop(true),
                                      child: const Text('Send link'),
                                    ),
                                  ],
                                ),
                              );
                              if (ok == true) _changePassword();
                            },
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                            leading: const Icon(
                              Icons.lock_outline_rounded,
                              color: AppColors.gold,
                            ),
                            title: Text(
                              'Change password',
                              style: TextStyle(
                                fontSize: 14,
                                fontFamily: Appfonts.interFont,
                                fontWeight: FontWeight.w600,
                                color: AppColors.ivory,
                              ),
                            ),
                            subtitle: Text(
                              'We will email you a reset link',
                              style: TextStyle(
                                fontSize: 12,
                                fontFamily: Appfonts.interFont,
                                color: AppColors.muted,
                              ),
                            ),
                            trailing: const Icon(
                              Icons.chevron_right,
                              color: AppColors.muted,
                            ),
                          ),
                        ),
                        const SizedBox(height: 32),
Center(
  child: TextButton(
    onPressed: _saving ? null : _deleteAccount,
    child: Text(
      'Delete account',
      style: TextStyle(
        fontSize: 14,
        fontFamily: Appfonts.interFont,
        fontWeight: FontWeight.w600,
        color: const Color(0xFFF2A6A0),
      ),
    ),
  ),
),
                      ],
                    ),
                  ),
                ),
              ),
              AppButton(
                text: _saving ? 'Saving...' : 'Save changes',
                onPressed: _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
