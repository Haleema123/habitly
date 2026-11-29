// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:go_router/go_router.dart';
// import 'package:habitly/core/constants/app_colors.dart';
// import 'package:habitly/core/constants/fonts.dart';
// import 'package:habitly/core/widgets/my_text_widget.dart';
// import 'package:habitly/features/auth/data/auth_repository.dart';
// import 'package:material_ui/material_ui.dart';
// import 'package:shared_preferences/shared_preferences.dart';

// class SplashScreen extends StatefulWidget {
//   const SplashScreen({super.key});

//   @override
//   State<SplashScreen> createState() => _SplashScreenState();
// }

// class _SplashScreenState extends State<SplashScreen> {
//   @override
//   void initState() {
//     super.initState();
//     _next();
//   }

//   Future<void> _next() async {
//     debugPrint('SPLASH: _next started');
//     final loggedIn = context.read<AuthRepository>().currentUser != null;
//     final prefs = await SharedPreferences.getInstance();
//     final seenOnboarding = prefs.getBool('onboarding_seen') ?? false;

//     await Future.delayed(const Duration(milliseconds: 1000));
//     if (!mounted) return;
//     debugPrint('SPLASH: going to next screen');

//     if (loggedIn) {
//       context.go('/home');
//     } else {
//       context.go(seenOnboarding ? '/login' : '/onboarding');
//     }
//   }

//   Widget _ring(double size, double alpha) {
//     return Container(
//       width: size,
//       height: size,
//       decoration: BoxDecoration(
//         shape: BoxShape.circle,
//         border: Border.all(color: AppColors.gold.withValues(alpha: alpha)),
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Center(
//         child: Stack(
//           alignment: Alignment.center,
//           children: [
//             _ring(360, 0.12),
//             _ring(300, 0.22),
//             Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 Image.asset('assets/images/logo.png', width: 120, height: 120),
//                 const SizedBox(height: 24),
//                 MyText(
//                   text: 'Habitly',
//                   style: TextStyle(
//                     fontFamily: Appfonts.playFairFont,
//                     fontSize: 42,
//                     fontWeight: FontWeight.w700,
//                     color: AppColors.ivory,
//                   ),
//                 ),
//                 const SizedBox(height: 8),
//                 MyText(
//                   text: 'SMALL STEPS, EVERY DAY',
//                   style: TextStyle(
//                     fontSize: 12,
//                     fontWeight: FontWeight.w600,
//                     letterSpacing: 2.4,
//                     color: AppColors.gold,
//                   ),
//                 ),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }


import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:go_router/go_router.dart';
import 'package:habitly/features/auth/data/auth_repository.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _next();
  }

  Future<void> _next() async {
    final loggedIn = context.read<AuthRepository>().currentUser != null;

    // Loading work, plus a minimum time so the splash is not just a flash.
    final results = await Future.wait([
      SharedPreferences.getInstance(),
      Future.delayed(const Duration(milliseconds: 1200)),
    ]);
    final prefs = results[0] as SharedPreferences;
    final seenOnboarding = prefs.getBool('onboarding_seen') ?? false;

    if (!mounted) return;
    if (loggedIn) {
      context.go('/home');
    } else {
      context.go(seenOnboarding ? '/login' : '/onboarding');
    }

    // Hide the native splash after the next screen is drawn.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      FlutterNativeSplash.remove();
    });
  }

  @override
  Widget build(BuildContext context) => const Scaffold();
}