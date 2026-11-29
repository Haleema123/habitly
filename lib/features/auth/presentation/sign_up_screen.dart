import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:habitly/core/constants/app_colors.dart';
import 'package:habitly/core/constants/fonts.dart';
import 'package:habitly/core/widgets/app_snackbar_widget.dart';
import 'package:habitly/core/widgets/my_button_widget.dart';
import 'package:habitly/core/widgets/my_text_field_widget.dart';
import 'package:habitly/core/widgets/my_text_widget.dart';
import 'package:habitly/features/auth/bloc/auth_bloc.dart';
import 'package:material_ui/material_ui.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  AutovalidateMode _autoMode = AutovalidateMode.disabled;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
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
    context.read<AuthBloc>().add(
      AuthSignUpRequested(
        name: _nameController.text,
        email: _emailController.text,
        password: _passwordController.text,
      ),
    );
  }

  void _goToLogin() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.select((AuthBloc b) => b.state.isLoading);

    return BlocListener<AuthBloc, AuthState>(
      listenWhen: (prev, curr) => prev.status != curr.status,
      listener: (context, state) {
        // Screens underneath this one are still listening, so only the
        // screen on top reacts.
        if (ModalRoute.of(context)?.isCurrent != true) return;

        if (state.status == AuthStatus.failure) {
          AppSnackBar.show(context, state.message ?? 'Something went wrong.');
        } else if (state.status == AuthStatus.authenticated) {
          context.go('/home');
        }
      },
      child: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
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
                            'assets/images/logo.png',
                            height: 69,
                            width: 69,
                          ),
                          const SizedBox(height: 20),
                          MyText(
                            text: 'Create your account',
                            style: TextStyle(
                              fontFamily: Appfonts.playFairFont,
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          MyText(
                            text: 'Start building habits that stick.',
                            style: TextStyle(
                              fontFamily: Appfonts.interFont,
                              fontSize: 16,
                              color: AppColors.muted,
                              fontWeight: FontWeight.w500,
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
                            hint: 'you@example.com',
                            isFloating: false,
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            validator: _validateEmail,
                          ),
                          MyTextField(
                            label: 'Password',
                            hint: 'At least 8 characters',
                            isFloating: false,
                            isObSecure: true,
                            controller: _passwordController,
                            validator: (v) => (v == null || v.length < 8)
                                ? 'Use at least 8 characters'
                                : null,
                          ),
                          MyTextField(
                            label: 'Confirm password',
                            hint: 'Repeat your password',
                            isFloating: false,
                            isObSecure: true,
                            controller: _confirmController,
                            validator: (v) => v != _passwordController.text
                                ? 'Passwords do not match'
                                : null,
                          ),
                          const SizedBox(height: 4),
                          AppButton(
                            text: isLoading
                                ? 'Creating account...'
                                : 'Create account',
                            onPressed: _submit,
                          ),
                          // const SizedBox(height: 20),
                          // Center(
                          //   child: MyText(
                          //     text: 'or',
                          //     style: TextStyle(
                          //       fontSize: 16,
                          //       fontFamily: Appfonts.interFont,
                          //       color: AppColors.muted,
                          //     ),
                          //   ),
                          // ),
                          // const SizedBox(height: 20),
                          // AppButton(
                          //   text: 'Sign up with Google',
                          //   textColor: AppColors.ivory,
                          //   backgroundColor: AppColors.surface,
                          //   icon: Image.asset(
                          //     'assets/images/google.png',
                          //     height: 20,
                          //   ),
                          //   onPressed: () {},
                          // ),
                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    MyText(
                      text: 'Already have an account? ',
                      style: TextStyle(
                        fontSize: 16,
                        fontFamily: Appfonts.interFont,
                        color: AppColors.muted,
                      ),
                    ),
                    MyText(
                      text: 'Log in',
                      onTap: _goToLogin,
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
