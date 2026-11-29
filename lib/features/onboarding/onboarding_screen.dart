import 'package:habitly/core/constants/app_colors.dart';
import 'package:habitly/core/constants/fonts.dart';
import 'package:habitly/core/widgets/my_button_widget.dart';
import 'package:habitly/core/widgets/my_text_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();

  int _currentPage = 0;

  final List<OnboardingModel> _pages = const [
    OnboardingModel(
      image: 'assets/images/onboarding_1.png',
      title: 'Build Better Habits',
      description:
          'Small consistent actions create meaningful changes. '
          'Start building habits that move you forward.',
    ),
    OnboardingModel(
      image: 'assets/images/onboarding_2.png',
      title: 'Stay Consistent',
      description:
          'Track your daily progress, maintain streaks and '
          'turn your goals into lasting routines.',
    ),
    OnboardingModel(
      image: 'assets/images/onboarding_3.png',
      title: 'Celebrate Your Growth',
      description:
          'Every completed habit brings you closer to '
          'becoming your best self.',
    ),
  ];

  void _nextPage() {
    if (_currentPage < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeInOutCubic,
      );
    } else {
      _finishOnboarding();
    }
  }

  void _skipOnboarding() {
    _finishOnboarding();
  }

  Future<void> _finishOnboarding() async {
   final prefs = await SharedPreferences.getInstance();
await prefs.setBool('onboarding_seen', true);
if (!mounted) return;
context.go('/login');
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isLastPage = _currentPage == _pages.length - 1;

    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            children: [
              // Top section
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: _skipOnboarding,
                  child: MyText(
                    text: 'Skip',
                    style: TextStyle(
                      color: AppColors.muted,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),

              // Onboarding pages
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _pages.length,
                  onPageChanged: (index) {
                    setState(() {
                      _currentPage = index;
                    });
                  },
                  itemBuilder: (context, index) {
                    return OnboardingPage(model: _pages[index]);
                  },
                ),
              ),

              // const SizedBox(height: 16),

              // Smooth page indicator
              SmoothPageIndicator(
                controller: _pageController,
                count: _pages.length,
                effect: const ExpandingDotsEffect(
                  dotHeight: 8,
                  dotWidth: 8,
                  spacing: 10,
                  activeDotColor: AppColors.gold,
                  dotColor: AppColors.outline,
                ),
              ),

              const SizedBox(height: 24),

              // Next / Get Started button
              AppButton(
                text: isLastPage ? 'Get Started' : 'Next',
                onPressed:_nextPage
              ),

              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}

class OnboardingModel {
  final String image;
  final String title;
  final String description;

  const OnboardingModel({
    required this.image,
    required this.title,
    required this.description,
  });
}

class OnboardingPage extends StatelessWidget {
  final OnboardingModel model;

  const OnboardingPage({super.key, required this.model});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Spacer(flex: 2),

          // Illustration
          Expanded(
            flex: 7,
            child: Center(
              child: Image.asset(
                model.image,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return const Icon(
                    Icons.image_outlined,
                    color: Color(0xFFD6B76A),
                    size: 100,
                  );
                },
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Heading
          MyText(
            text: model.title,
            style: TextStyle(
              fontSize: 30,
              fontFamily: Appfonts.playFairFont,
              fontWeight: FontWeight.bold,
              color: AppColors.ivory,
            ),
          ),

          const SizedBox(height: 16),

          // Description
          MyText(
            text: model.description,
            style: const TextStyle(fontSize: 16, color: AppColors.muted),
          ),

          const Spacer(flex: 3),
        ],
      ),
    );
  }
}
