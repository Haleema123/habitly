import 'package:habitly/core/constants/app_colors.dart';
import 'package:habitly/core/constants/fonts.dart';
import 'package:habitly/core/widgets/app_bar_widget.dart';
import 'package:material_ui/material_ui.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  // Change this to the address people should write to.
  static const _contactEmail = 'dev.appsupport24@gmail.com';
  static const _updated = 'November 28, 2026';

  static const _sections = <(String, String)>[
    (
      'About Habitly',
      'Habitly is a habit tracking app. This policy explains what information '
          'the app uses and why.',
    ),
    (
      'Information we collect',
      'When you create an account, we collect your name and email address, '
          'and the password you choose. Your password is handled by Firebase '
          'Authentication, so we never see it.\n\n'
          'When you use the app, we store the habits you create (name, color, '
          'reminder time) and the days you mark them as done.',
    ),
    (
      'How we use it',
      'We use your information to create your account, keep you signed in, '
          'save your habits and streaks so you can see them on your devices, '
          'and send the reminders you set. The app does not include '
          'advertising or analytics tools.',
    ),
    (
      'Reminders',
      'Reminders are scheduled on your phone and need notification '
          'permission. You can turn reminders off at any time with the '
          'Reminders switch in Settings, or in your phone settings.',
    ),
    (
      'Where your data is stored',
      'Your account and habits are stored with Google Firebase '
          '(Authentication and Cloud Firestore). Data is sent over encrypted '
          'connections, and each account can only access its own data.',
    ),
    (
      'Sharing',
      'We do not sell your information and we do not share it with '
          'advertisers. Google Firebase processes it on our behalf as a '
          'service provider. We may disclose information if the law requires it.',
    ),
    (
      'Your choices and deleting your data',
      'You can change your name and delete any habit inside the app. To '
          'permanently delete your account and all your habits, open '
          'Settings, then Edit profile, then Delete account.\n\n'
          'If you cannot use the app, email us and we will delete your '
          'account and data for you.',
    ),
    (
      'Children',
      'Habitly is not meant for children under 13, and we do not knowingly '
          'collect information from them.',
    ),
    (
      'Changes to this policy',
      'We may update this policy from time to time. The date at the top '
          'shows when it was last changed.',
    ),
    (
      'Contact us',
      'Questions or requests about your data: $_contactEmail',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const MyAppBar(),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Privacy policy',
                style: TextStyle(
                  fontSize: 32,
                  fontFamily: Appfonts.playFairFont,
                  fontWeight: FontWeight.bold,
                  color: AppColors.ivory,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Last updated: $_updated',
                style: TextStyle(
                  fontSize: 13,
                  fontFamily: Appfonts.interFont,
                  color: AppColors.muted,
                ),
              ),
              const SizedBox(height: 24),
              for (final (title, body) in _sections) ...[
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 18,
                    fontFamily: Appfonts.playFairFont,
                    fontWeight: FontWeight.bold,
                    color: AppColors.ivory,
                  ),
                ),
                const SizedBox(height: 8),
                SelectableText(
                  body,
                  style: TextStyle(
                    fontSize: 15,
                    height: 1.6,
                    fontFamily: Appfonts.interFont,
                    color: AppColors.muted,
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ],
          ),
        ),
      ),
    );
  }
}