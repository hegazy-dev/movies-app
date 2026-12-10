import 'package:flutter/material.dart';
import 'package:movies/core/theme/app_colors.dart';
import 'package:movies/core/theme/app_text_styles.dart';
import 'package:movies/features/auth/presentation/screens/login_screen.dart';
import 'package:movies/features/onboarding/presentation/widgets/onboarding_button.dart';

class OnboardingScreen extends StatefulWidget {
  static const String routeName = '/onboarding';

  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  int _currentPage = 0;

  static const _pages = [
    (
      image: 1,
      title: 'Find Your Next Favorite Movie Here',
      description: 'Get access to a huge library of movies to suit all tastes.',
      shade: AppColors.background,
      action: 'Explore Now',
    ),
    (
      image: 2,
      title: 'Discover Movies',
      description:
          'Explore movies in different genres and find your next favorite film.',
      shade: Color(0xFF0B3C49),
      action: 'Next',
    ),
    (
      image: 4,
      title: 'Create Watchlists',
      description:
          'Save movies to your watchlist to keep track of what you want to watch next.',
      shade: Color(0xFF4B1E6E),
      action: 'Next',
    ),
    (
      image: 3,
      title: 'Explore All Genres',
      description: 'Discover movies by genre and find something new to watch.',
      shade: Color(0xFF63240F),
      action: 'Next',
    ),
    (
      image: 5,
      title: 'See Ratings and Details',
      description:
          'Look up a movie’s rating, runtime, screenshots, and summary.',
      shade: Color(0xFF481721),
      action: 'Next',
    ),
    (
      image: 6,
      title: 'Start Watching Now',
      description: '',
      shade: Color(0xFF2A2B2E),
      action: 'Finish',
    ),
  ];

  void _goTo(int index) {
    if (index == _pages.length) {
      Navigator.pushReplacementNamed(context, LoginScreen.routeName);
      return;
    }

    _controller.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _currentPage == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _currentPage > 0) _goTo(_currentPage - 1);
      },
      child: Scaffold(
        body: PageView.builder(
          controller: _controller,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _pages.length,
          onPageChanged: (index) => setState(() => _currentPage = index),
          itemBuilder: (context, index) {
            final page = _pages[index];
            final isIntro = index == 0;

            return Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  'assets/images/OnBoarding${page.image}.png',
                  fit: BoxFit.cover,
                  alignment: Alignment.topCenter,
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.transparent, page.shade, page.shade],
                      stops: [isIntro ? 0.38 : 0.20, 0.82, 1],
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: SingleChildScrollView(
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: isIntro
                            ? Colors.transparent
                            : AppColors.background,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(36),
                        ),
                      ),
                      child: SafeArea(
                        top: false,
                        minimum: const EdgeInsets.only(bottom: 14),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 22, 16, 0),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                page.title,
                                textAlign: TextAlign.center,
                                style: isIntro
                                    ? const TextStyle(
                                        fontSize: 30,
                                        height: 1.18,
                                      )
                                    : AppTextStyles.textTheme.headlineMedium,
                              ),
                              if (page.description.isNotEmpty) ...[
                                const SizedBox(height: 10),
                                Text(
                                  page.description,
                                  textAlign: TextAlign.center,
                                  style: AppTextStyles.textTheme.titleMedium
                                      ?.copyWith(
                                        color: isIntro
                                            ? AppColors.grey
                                            : AppColors.white,
                                      ),
                                ),
                              ],
                              const SizedBox(height: 18),
                              OnboardingButton(
                                text: page.action,
                                onPressed: () => _goTo(index + 1),
                              ),
                              if (index > 1) ...[
                                const SizedBox(height: 8),
                                OnboardingButton(
                                  text: 'Back',
                                  onPressed: () => _goTo(index - 1),
                                  outlined: true,
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
