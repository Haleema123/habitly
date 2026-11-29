import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:habitly/core/constants/app_colors.dart';
import 'package:habitly/core/constants/fonts.dart';
import 'package:habitly/core/widgets/my_button_widget.dart';
import 'package:habitly/core/widgets/my_text_widget.dart';
import 'package:habitly/features/auth/bloc/auth_bloc.dart';
import 'package:habitly/features/auth/data/auth_repository.dart';
import 'package:habitly/features/profile/presentation/widgets/settings_tile.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:habitly/core/services/reminder_service.dart';
import 'package:habitly/core/widgets/app_snackbar_widget.dart';
import 'package:habitly/features/home/cubit/habits_cubit.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _reminders = true;
  @override
  void initState() {
    super.initState();
    _loadReminders();
  }

  Future<void> _loadReminders() async {
    final on = await ReminderService.instance.isEnabled();
    if (mounted) setState(() => _reminders = on);
  }

  Future<void> _toggleReminders(bool value) async {
    final service = ReminderService.instance;
    final habits = context.read<HabitsCubit>().state.habits;

    setState(() => _reminders = value); // move the switch right away

    if (value) {
      final ok = await service.turnOn(habits);
      if (!mounted) return;
      if (!ok) {
        setState(() => _reminders = false); // the phone said no
        AppSnackBar.show(
          context,
          'Notifications are blocked for Habitly. '
          'Allow them in your phone settings, then try again.',
          type: SnackType.info,
        );
      }
    } else {
      await service.turnOff();
    }
  }

  Future<void> _confirmLogout() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Log out?'),
        content: const Text(
          'You will need to log in again to sync your habits.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Log out'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    context.read<AuthBloc>().add(const AuthLogoutRequested());
    context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 20),
              MyText(
                text: "Settings",
                style: TextStyle(
                  fontFamily: Appfonts.playFairFont,
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              _ProfileHeader(),
              const SizedBox(height: 16),
              SettingsTile(
                title: 'Profile',
                subtitle: 'Manage your personal information',
                icon: Icons.person_outline,
                onTap: () async {
                  await context.push('/edit-profile');
                  if (mounted)
                    setState(() {}); // refresh the header with the new name
                },
              ),

              const SizedBox(height: 12),
              // SettingsTile(
              //   title: 'Daily Reminders',
              //   subtitle: 'Stay consistent with your habits',
              //   icon: Icons.alarm_outlined,
              // ),

              // const SizedBox(height: 12),
              SettingsTile(
                title: 'Privacy policy',
                subtitle: 'How we handle your data',
                icon: Icons.shield_outlined,
                onTap: () => context.push('/privacy-policy'),
              ),

              const SizedBox(height: 12),

              SettingsTile(
                title: 'Reminders',
                subtitle: 'Get a notification for habits that have a reminder',
                icon: Icons.notifications_none_rounded,
                switchValue: _reminders,
                onSwitchChanged: _toggleReminders,
              ),
              const SizedBox(height: 24),
              AppButton(
                text: "Logout",
                backgroundColor: AppColors.background,
                textColor: Color(0xFFF2A6A0),
                borderColor: AppColors.border,
                onPressed: _confirmLogout,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader();

  @override
  Widget build(BuildContext context) {
    final user = context.read<AuthRepository>().currentUser;
    final rawName = user?.displayName?.trim() ?? '';
    final name = rawName.isEmpty ? 'Habitly member' : rawName;
    final email = user?.email ?? '';

    return Semantics(
      container: true,
      label: 'Signed in as $name, $email',
      child: ExcludeSemantics(
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.gold.withValues(alpha: 0.4)),
          ),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: AppColors.gold,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  name[0].toUpperCase(),
                  style: TextStyle(
                    fontSize: 22,
                    fontFamily: Appfonts.playFairFont,
                    fontWeight: FontWeight.bold,
                    color: AppColors.background,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 18,
                        fontFamily: Appfonts.playFairFont,
                        fontWeight: FontWeight.bold,
                        color: AppColors.ivory,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      email,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontFamily: Appfonts.interFont,
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
