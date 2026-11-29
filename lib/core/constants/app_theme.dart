// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'app_colors.dart';

// class AppTheme {
//   static ThemeData get dark {
//     final base = ThemeData.dark(useMaterial3: true);
//     final body = GoogleFonts.interTextTheme(base.textTheme)
//         .apply(bodyColor: AppColors.ivory, displayColor: AppColors.ivory);

//     TextStyle serif(double size) => GoogleFonts.playfairDisplay(
//         fontSize: size, fontWeight: FontWeight.w700, color: AppColors.ivory);

//     OutlineInputBorder inputBorder(Color c) => OutlineInputBorder(
//         borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: c));

//     return base.copyWith(
//       scaffoldBackgroundColor: AppColors.background,
//       colorScheme: const ColorScheme.dark(
//         primary: AppColors.gold,
//         onPrimary: AppColors.background,
//         surface: AppColors.surface,
//         onSurface: AppColors.ivory,
//       ),
//       textTheme: body.copyWith(
//         headlineLarge: serif(40),
//         headlineMedium: serif(32),
//         titleLarge: serif(20),
//       ),
//       elevatedButtonTheme: ElevatedButtonThemeData(
//         style: ElevatedButton.styleFrom(
//           backgroundColor: AppColors.gold,
//           foregroundColor: AppColors.background,
//           minimumSize: const Size.fromHeight(56),
//           elevation: 0,
//           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//           textStyle: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600),
//         ),
//       ),
//       inputDecorationTheme: InputDecorationTheme(
//         filled: true,
//         fillColor: AppColors.surface,
//         contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
//         border: inputBorder(AppColors.border),
//         enabledBorder: inputBorder(AppColors.border),
//         focusedBorder: inputBorder(AppColors.gold),
//       ),
//       cardTheme: CardThemeData(
//         color: AppColors.surface,
//         elevation: 0,
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(20),
//           side: const BorderSide(color: AppColors.border),
//         ),
//       ),
//     );
//   }
// }