import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:habitly/core/constants/app_colors.dart';
import 'package:habitly/core/constants/fonts.dart';
import 'package:habitly/core/router/app_routers.dart';
import 'package:habitly/features/auth/bloc/auth_bloc.dart';
import 'package:habitly/features/auth/data/auth_repository.dart';
import 'package:habitly/features/home/cubit/habits_cubit.dart';
import 'package:habitly/firebase_options.dart';
import 'package:material_ui/material_ui.dart';
import 'package:habitly/core/services/reminder_service.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
Future<void> main() async {
  final binding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: binding);

  // Safety net: the native splash never stays longer than 6 seconds.
  Future.delayed(const Duration(seconds: 6), FlutterNativeSplash.remove);

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  try {
    await ReminderService.instance.init();
    debugPrint('MAIN: reminders ready');
  } catch (e) {
    debugPrint('MAIN: reminders failed: $e');
  }

  debugPrint('MAIN: calling runApp');
  runApp(const HabitlyApp());
}

class HabitlyApp extends StatelessWidget {
  const HabitlyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider(
      create: (_) => AuthRepository(),
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (context) => AuthBloc(context.read<AuthRepository>()),
          ),
          BlocProvider(
            create: (context) => HabitsCubit(context.read<AuthRepository>()),
          ),
        ],
        child: MaterialApp.router(
          title: 'Habitly',
          routerConfig: appRouter,
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            brightness: Brightness.dark,
            useMaterial3: true,
            fontFamily: Appfonts.interFont,
            scaffoldBackgroundColor: AppColors.background,
            colorScheme: const ColorScheme.dark(
              primary: AppColors.gold,
              surface: AppColors.surface,
            ),
          ),
        ),
      ),
    );
  }
}
