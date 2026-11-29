import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:habitly/core/constants/app_colors.dart';
import 'package:habitly/core/constants/fonts.dart';
import 'package:habitly/core/widgets/app_bar_widget.dart';
import 'package:habitly/core/widgets/app_snackbar_widget.dart';
import 'package:habitly/core/widgets/my_button_widget.dart';
import 'package:habitly/core/widgets/my_text_field_widget.dart';
import 'package:habitly/core/widgets/my_text_widget.dart';
import 'package:habitly/features/auth/bloc/auth_bloc.dart';
import 'package:material_ui/material_ui.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  AutovalidateMode _autoMode = AutovalidateMode.disabled;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  String? _validateEmail(String? v) {
    final value = v?.trim() ?? '';
    if (value.isEmpty) return 'Enter your email';
    final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value);
    return ok ? null : 'Enter a valid email address';
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (context.read<AuthBloc>().state.isLoading) return;
    if (!_formKey.currentState!.validate()) {
      setState(() => _autoMode = AutovalidateMode.onUserInteraction);
      return;
    }
    context
        .read<AuthBloc>()
        .add(AuthPasswordResetRequested(_emailController.text));
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.select((AuthBloc b) => b.state.isLoading);

    return BlocListener<AuthBloc, AuthState>(
      listenWhen: (prev, curr) => prev.status != curr.status,
      listener: (context, state) {
        if (ModalRoute.of(context)?.isCurrent != true) return;

        if (state.status == AuthStatus.failure) {
          AppSnackBar.show(context, state.message ?? 'Something went wrong.');
        } else if (state.status == AuthStatus.resetSent) {
          context.pushReplacement(
            '/reset-password-success',
            extra: _emailController.text.trim(),
          );
        }
      },
      child: Scaffold(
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
                      autovalidateMode: _autoMode,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Image.asset(
                            'assets/images/forgot_pass.png',
                            height: 69,
                            width: 69,
                          ),
                          const SizedBox(height: 20),
                          MyText(
                            text: 'Forgot your password?',
                            style: TextStyle(
                              fontFamily: Appfonts.playFairFont,
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          MyText(
                            text:
                                'Enter the email linked to your account and we will send you a link to reset your password.',
                            style: TextStyle(
                              fontFamily: Appfonts.interFont,
                              fontSize: 16,
                              color: AppColors.muted,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 24),
                          MyTextField(
                            label: 'Email',
                            hint: 'you@example.com',
                            isFloating: false,
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            validator: _validateEmail,
                          ),
                          const SizedBox(height: 4),
                          AppButton(
                            text: isLoading ? 'Sending...' : 'Send reset link',
                            onPressed: _submit,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    MyText(
                      text: 'Remembered it?  ',
                      style: TextStyle(
                        fontSize: 16,
                        fontFamily: Appfonts.interFont,
                        color: AppColors.muted,
                      ),
                    ),
                    MyText(
                      text: 'Log in',
                      onTap: () =>
                          context.canPop() ? context.pop() : context.go('/login'),
                      style: TextStyle(
                        fontSize: 16,
                        fontFamily: Appfonts.interFont,
                        color: AppColors.gold,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}