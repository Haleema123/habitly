import 'package:go_router/go_router.dart';
import 'package:habitly/core/constants/app_colors.dart';
import 'package:habitly/core/constants/fonts.dart';
import 'package:material_ui/material_ui.dart';

class BottomNavbar extends StatelessWidget {
  final Widget child;
  final String location;

  const BottomNavbar({super.key, required this.child, required this.location});

  int get selectedIndex {
    if (location.startsWith('/stats')) return 1;
    if (location.startsWith('/profile')) return 2;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: child,

      bottomNavigationBar: Container(
        margin: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(34),
          border: Border.all(color: AppColors.gold.withOpacity(0.3)),
          // boxShadow: [
          //   BoxShadow(
          //     color: Colors.black.withOpacity(0.08),
          //     blurRadius: 15,
          //     offset: const Offset(0, 4),
          //   ),
          // ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(34),
          child: MediaQuery.removePadding(
            context: context,
            removeBottom: true,
            child: BottomNavigationBar(
              backgroundColor: AppColors.surface,
              selectedItemColor: AppColors.gold,
              unselectedItemColor: AppColors.muted,
              selectedLabelStyle: TextStyle(
                fontFamily: Appfonts.interFont,
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.muted,
              ),
              unselectedLabelStyle: TextStyle(
                fontFamily: Appfonts.interFont,
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.gold,
              ),
              elevation: 0,
              currentIndex: selectedIndex,
              onTap: (index) {
                switch (index) {
                  case 0:
                    context.go('/home');
                    break;
                  case 1:
                    context.go('/stats');
                    break;
                  case 2:
                    context.go('/profile');
                    break;
                }
              },
              type: BottomNavigationBarType.fixed,
              items: [
                BottomNavigationBarItem(
                  icon: Image.asset(
                    "assets/images/home.png",
                    color: AppColors.muted,
                    height: 24,
                    width: 24,
                  ),
                  activeIcon: Image.asset(
                    "assets/images/home.png",
                    color: AppColors.gold,
                    height: 24,
                    width: 24,
                  ),
                  label: 'Home',
                ),
                BottomNavigationBarItem(
                  icon: Image.asset(
                    "assets/images/stats.png",
                    height: 24,
                    width: 24,
                  ),
                  activeIcon: Image.asset(
                    "assets/images/stats.png",
                    color: AppColors.gold,
                    height: 24,
                    width: 24,
                  ),
                  label: 'Stats',
                ),
                BottomNavigationBarItem(
                  icon: Image.asset(
                    "assets/images/profile.png",
                    height: 24,
                    width: 24,
                  ),
                  activeIcon: Image.asset(
                    "assets/images/profile.png",
                    color: AppColors.gold,
                    height: 24,
                    width: 24,
                  ),
                  label: 'Profile',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
