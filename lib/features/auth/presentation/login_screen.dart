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

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  AutovalidateMode _autoMode = AutovalidateMode.disabled;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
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
      AuthLoginRequested(
        email: _emailController.text,
        password: _passwordController.text,
      ),
    );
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
                            text: 'Welcome back',
                            style: TextStyle(
                              fontFamily: Appfonts.playFairFont,
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          MyText(
                            text: 'Log in to sync your habits across devices.',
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
                          MyTextField(
                            label: 'Password',
                            hint: 'Your password',
                            isFloating: false,
                            isObSecure: true,
                            controller: _passwordController,
                            validator: (v) => (v == null || v.isEmpty)
                                ? 'Enter your password'
                                : null,
                          ),
                          Align(
                            alignment: Alignment.centerRight,
                            child: MyText(
                              text: 'Forgot password?',
                              onTap: () => context.push('/forgot-password'),
                              style: TextStyle(
                                fontSize: 14,
                                fontFamily: Appfonts.interFont,
                                color: AppColors.gold,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          AppButton(
                            text: isLoading ? 'Logging in...' : 'Log in',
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
                          //   text: 'Continue with Google',
                          //   textColor: AppColors.ivory,
                          //   backgroundColor: AppColors.surface,
                          //   onPressed: () {}, // Google sign-in comes later
                          // ),
                        ],
                      ),
                    ),
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    MyText(
                      text: 'New here? ',
                      style: TextStyle(
                        fontSize: 16,
                        fontFamily: Appfonts.interFont,
                        color: AppColors.muted,
                      ),
                    ),
                    MyText(
                      text: 'Create an account',
                      onTap: () => context.push('/signup'),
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
