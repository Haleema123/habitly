import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:habitly/core/constants/app_colors.dart';
import 'package:habitly/core/constants/fonts.dart';
import 'package:habitly/core/widgets/app_snackbar_widget.dart';
import 'package:habitly/core/widgets/my_button_widget.dart';
import 'package:habitly/core/widgets/my_text_widget.dart';
import 'package:habitly/features/auth/bloc/auth_bloc.dart';
import 'package:material_ui/material_ui.dart';

class ResetPasswordSuccessScreen extends StatelessWidget {
  const ResetPasswordSuccessScreen({super.key, required this.email});
  final String email;

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listenWhen: (prev, curr) => prev.status != curr.status,
      listener: (context, state) {
        if (ModalRoute.of(context)?.isCurrent != true) return;
        if (state.status == AuthStatus.resetSent) {
          AppSnackBar.show(
            context,
            'If an account exists for email, we sent a reset link.',
            type: SnackType.success,
          );
        } else if (state.status == AuthStatus.failure) {
          AppSnackBar.show(context, state.message ?? 'Something went wrong.');
        }
      },
      child: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset('assets/images/email.png', height: 69, width: 69),
                SizedBox(height: 20),
                MyText(
                  text: "Check your email",
                  style: TextStyle(
                    fontFamily: Appfonts.playFairFont,
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 20),
                Text.rich(
                  TextSpan(
                    style: TextStyle(
                      fontFamily: Appfonts.interFont,
                      fontSize: 16,
                      height: 1.5,
                      color: AppColors.muted,
                      fontWeight: FontWeight.w500,
                    ),
                    children: [
                      const TextSpan(text: 'We sent a password reset link to '),
                      TextSpan(
                        text: email,
                        style: const TextStyle(
                          color: AppColors.ivory,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const TextSpan(text: '. It may take a minute to arrive.'),
                    ],
                  ),
                  textAlign: TextAlign.center,
                ),

                SizedBox(height: 44),
                AppButton(
                  text: 'Back to log in',
                  onPressed: () {
                    context.go('/login');
                  },
                ),
                SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    MyText(
                      text: "Did not get it?  ",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        fontFamily: Appfonts.interFont,
                        color: AppColors.muted,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    MyText(
                      text: "Resend",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        fontFamily: Appfonts.interFont,
                        color: AppColors.gold,
                        fontWeight: FontWeight.bold,
                      ),
                      onTap: () => context.read<AuthBloc>().add(
                        AuthPasswordResetRequested(email),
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
