import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../auth/presentation/screens/welcome_screen.dart';

class OnboardingWelcomeScreen extends StatelessWidget {
  const OnboardingWelcomeScreen({super.key});

  static const _page = _OnboardingPageData(
    illustration: 'hero-welcome.png',
    title: 'Welcome to SpaciMore',
    description:
        'Discover a seamless way to buy, sell and access services - all in one place',
    hasSkip: false,
    illustrationTop: 0.147,
    illustrationWidth: 0.832,
    titleTop: 0.498,
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.onboardingPurple,
      body: _OnboardingScreen(
        page: _page,
        onContinue: () {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute<void>(builder: (_) => const OnboardingFlow()),
          );
        },
      ),
    );
  }
}

class OnboardingFlow extends StatefulWidget {
  const OnboardingFlow({super.key});

  @override
  State<OnboardingFlow> createState() => _OnboardingFlowState();
}

class _OnboardingFlowState extends State<OnboardingFlow> {
  static const _pages = <_OnboardingPageData>[
    _OnboardingPageData(
      illustration: 'hero-products.png',
      title: 'Buy Products,\nSell Goods',
      description:
          'Discover a seamless way to buy, sell and access services - all in one place',
      illustrationTop: 0.147,
      illustrationWidth: 0.822,
      titleTop: 0.474,
    ),
    _OnboardingPageData(
      illustration: 'hero-artisan.png',
      title: 'Book Artisans,\nOffer Skilled Services',
      description:
          'Book qualified artisans right on the platform and offer verified services to customers',
      illustrationTop: 0.177,
      illustrationWidth: 0.832,
      titleTop: 0.5,
    ),
    _OnboardingPageData(
      illustration: 'hero-agent.png',
      title: 'Become An Agent',
      description:
          'List, promote and manage offerings on behalf of business or individuals',
      illustrationTop: 0.177,
      illustrationWidth: 0.907,
      titleTop: 0.5,
    ),
    _OnboardingPageData(
      illustration: 'hero-storage.png',
      title: 'Find Storage,\nLease Space',
      description:
          'Find and rent a space from our listings, lease space to people for business',
      illustrationTop: 0.175,
      illustrationWidth: 0.879,
      titleTop: 0.511,
      continueTop: 0.762,
    ),
    _OnboardingPageData(
      illustration: 'hero-rewards.png',
      title: 'Earn Rewards from\nProduct Sales',
      description: 'Market products and earn rewards from sales through you',
      illustrationTop: 0.179,
      illustrationWidth: 0.944,
      titleTop: 0.499,
    ),
    _OnboardingPageData(
      illustration: 'hero-spacecoins.png',
      title: 'Get SpaceKoins',
      description:
          'Get vouchers and earn point when you participates in loads of activities',
      illustrationTop: 0.156,
      illustrationWidth: 0.888,
      titleTop: 0.5,
    ),
  ];

  final _pageController = PageController();
  int _currentPage = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _continue() {
    if (_currentPage == _pages.length - 1) {
      _finishOnboarding();
      return;
    }

    _pageController.nextPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void _finishOnboarding() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const AuthWelcomeScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.onboardingPurple,
      body: PageView.builder(
        controller: _pageController,
        itemCount: _pages.length,
        onPageChanged: (page) => setState(() => _currentPage = page),
        itemBuilder: (context, index) {
          final page = _pages[index];
          return _OnboardingScreen(
            page: page,
            onContinue: _continue,
            onSkip: _finishOnboarding,
          );
        },
      ),
    );
  }
}

class _OnboardingPageData {
  const _OnboardingPageData({
    required this.illustration,
    required this.title,
    required this.description,
    this.hasSkip = true,
    this.continueTop = 0.751,
    required this.illustrationTop,
    required this.illustrationWidth,
    required this.titleTop,
  });

  final String illustration;
  final String title;
  final String description;
  final bool hasSkip;
  final double continueTop;
  final double illustrationTop;
  final double illustrationWidth;
  final double titleTop;
}

class _OnboardingScreen extends StatelessWidget {
  const _OnboardingScreen({
    required this.page,
    required this.onContinue,
    this.onSkip,
  });

  final _OnboardingPageData page;
  final VoidCallback onContinue;
  final VoidCallback? onSkip;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final height = constraints.maxHeight;
        const continueButtonHeight = 50.0;
        final continueBottom =
            height * page.continueTop + continueButtonHeight;
        final skipTop = (height * 0.862 + continueBottom) / 2;

        return Stack(
          fit: StackFit.expand,
          children: [
            const ColoredBox(color: AppColors.onboardingPurple),
            Positioned(
              top: height * page.illustrationTop,
              left: (width * (1 - page.illustrationWidth)) / 2,
              width: width * page.illustrationWidth,
              child: Image.asset(
                'assets/images/${page.illustration}',
                fit: BoxFit.contain,
              ),
            ),
            Positioned(
              top: height * page.titleTop,
              left: width * 0.075,
              right: width * 0.075,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    page.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 30,
                      height: 1.65,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    page.description,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      height: 1.5,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              left: width * 0.056,
              right: width * 0.056,
              top: height * page.continueTop,
              height: continueButtonHeight,
              child: SizedBox.expand(
                child: FilledButton(
                  onPressed: onContinue,
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.onboardingPurple,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  child: const Text('Continue'),
                ),
              ),
            ),
            if (page.hasSkip && onSkip != null)
              Positioned(
                left: width * 0.25,
                right: width * 0.25,
                top: skipTop,
                height: height * 0.06,
                child: TextButton(
                  onPressed: onSkip,
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.white,
                    textStyle: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  child: const Text('Skip'),
                ),
              ),
          ],
        );
      },
    );
  }
}
