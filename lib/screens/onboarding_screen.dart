import 'package:flutter/material.dart';
import 'auth_screen.dart';

class OnboardingData {
  final String title;
  final String subtitle;
  final String imagePath;
  final IconData fallbackIcon;
  final Color iconColor;

  const OnboardingData({
    required this.title,
    required this.subtitle,
    required this.imagePath,
    required this.fallbackIcon,
    required this.iconColor,
  });
}

final List<OnboardingData> onboardingPages = [
  OnboardingData(
    title: 'Best Price Guarantee',
    subtitle: 'We offer the most competitive prices\nfor premium pet grooming services.',
    imagePath: 'assets/images/onboarding_dog.png',
    fallbackIcon: Icons.pets,
    iconColor: Colors.purple,
  ),
  OnboardingData(
    title: 'Quality Assurance',
    subtitle: 'Trained professionals who treat\nyour pet like family.',
    imagePath: 'assets/images/onboarding_walk.png',
    fallbackIcon: Icons.verified,
    iconColor: Colors.green,
  ),
  OnboardingData(
    title: 'No Minimum Buy',
    subtitle: 'Book any service, any time.\nNo package required!',
    imagePath: 'assets/images/onboarding_cat.png',
    fallbackIcon: Icons.shopping_bag_outlined,
    iconColor: Colors.orange,
  ),
];

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with TickerProviderStateMixin {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  late List<AnimationController> _imageControllers;
  late List<AnimationController> _textControllers;

  late List<Animation<Offset>> _imageSlide;
  late List<Animation<double>> _imageFade;
  late List<Animation<Offset>> _textSlide;
  late List<Animation<double>> _textFade;

  @override
  void initState() {
    super.initState();

    _imageControllers = List.generate(
      3,
      (_) => AnimationController(vsync: this, duration: const Duration(milliseconds: 700)),
    );

    _textControllers = List.generate(
      3,
      (_) => AnimationController(vsync: this, duration: const Duration(milliseconds: 600)),
    );

    _imageSlide = _imageControllers.map((ctrl) {
      return Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero)
          .animate(CurvedAnimation(parent: ctrl, curve: Curves.easeOutCubic));
    }).toList();

    _imageFade = _imageControllers.map((ctrl) {
      return Tween<double>(begin: 0.0, end: 1.0)
          .animate(CurvedAnimation(parent: ctrl, curve: Curves.easeIn));
    }).toList();

    _textSlide = _textControllers.map((ctrl) {
      return Tween<Offset>(begin: const Offset(0, 0.4), end: Offset.zero)
          .animate(CurvedAnimation(parent: ctrl, curve: Curves.easeOutCubic));
    }).toList();

    _textFade = _textControllers.map((ctrl) {
      return Tween<double>(begin: 0.0, end: 1.0)
          .animate(CurvedAnimation(parent: ctrl, curve: Curves.easeIn));
    }).toList();

    _animatePage(0);
  }

  void _animatePage(int index) async {
    _imageControllers[index].reset();
    _textControllers[index].reset();
    _imageControllers[index].forward();
    await Future.delayed(const Duration(milliseconds: 200));
    _textControllers[index].forward();
  }

  void _onPageChanged(int index) {
    setState(() => _currentPage = index);
    _animatePage(index);
  }

  void _nextPage() {
    if (_currentPage < 2) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOutCubic,
      );
    } else {
      // ✅ Navigate to AuthScreen when Get Started is tapped
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          pageBuilder: (_, __, ___) => const AuthScreen(),
          transitionsBuilder: (_, animation, __, child) {
            return FadeTransition(opacity: animation, child: child);
          },
          transitionDuration: const Duration(milliseconds: 400),
        ),
      );
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    for (final c in _imageControllers) { c.dispose(); }
    for (final c in _textControllers) { c.dispose(); }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5A623),
      body: SafeArea(
        child: Stack(
          children: [
            // Skip button
            Positioned(
              top: 12,
              right: 16,
              child: TextButton(
                onPressed: () {
                  Navigator.of(context).pushReplacement(
                    PageRouteBuilder(
                      pageBuilder: (_, __, ___) => const AuthScreen(),
                      transitionsBuilder: (_, animation, __, child) =>
                          FadeTransition(opacity: animation, child: child),
                      transitionDuration: const Duration(milliseconds: 400),
                    ),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      Text('Skip', style: TextStyle(color: Colors.white, fontSize: 13)),
                      SizedBox(width: 4),
                      Icon(Icons.chevron_right, color: Colors.white, size: 16),
                    ],
                  ),
                ),
              ),
            ),

            Column(
              children: [
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    onPageChanged: _onPageChanged,
                    itemCount: onboardingPages.length,
                    itemBuilder: (context, index) {
                      return _OnboardingPage(
                        data: onboardingPages[index],
                        imageAnimation: _imageSlide[index],
                        imageFade: _imageFade[index],
                        textAnimation: _textSlide[index],
                        textFade: _textFade[index],
                      );
                    },
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(3, (i) {
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            width: _currentPage == i ? 24 : 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: _currentPage == i
                                  ? Colors.white
                                  : Colors.white.withOpacity(0.4),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          );
                        }),
                      ),
                      const SizedBox(height: 32),
                      if (_currentPage == 2)
                        _GetStartedButton(onPressed: _nextPage)
                      else
                        const SizedBox(height: 48),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _OnboardingPage extends StatelessWidget {
  final OnboardingData data;
  final Animation<Offset> imageAnimation;
  final Animation<double> imageFade;
  final Animation<Offset> textAnimation;
  final Animation<double> textFade;

  const _OnboardingPage({
    required this.data,
    required this.imageAnimation,
    required this.imageFade,
    required this.textAnimation,
    required this.textFade,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 60),
          FadeTransition(
            opacity: imageFade,
            child: SlideTransition(
              position: imageAnimation,
              child: Image.asset(
                data.imagePath,
                height: 280,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return Icon(data.fallbackIcon, size: 130, color: Colors.white.withOpacity(0.6));
                },
              ),
            ),
          ),
          const SizedBox(height: 32),
          FadeTransition(
            opacity: textFade,
            child: SlideTransition(
              position: textAnimation,
              child: Text(
                data.title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.3,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          FadeTransition(
            opacity: textFade,
            child: SlideTransition(
              position: textAnimation,
              child: Text(
                data.subtitle,
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white.withOpacity(0.85), fontSize: 15, height: 1.5),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GetStartedButton extends StatefulWidget {
  final VoidCallback onPressed;
  const _GetStartedButton({required this.onPressed});

  @override
  State<_GetStartedButton> createState() => _GetStartedButtonState();
}

class _GetStartedButtonState extends State<_GetStartedButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _btnController;
  late Animation<double> _btnScale;
  late Animation<double> _btnFade;

  @override
  void initState() {
    super.initState();
    _btnController = AnimationController(vsync: this, duration: const Duration(milliseconds: 500));
    _btnScale = Tween<double>(begin: 0.7, end: 1.0).animate(
      CurvedAnimation(parent: _btnController, curve: Curves.elasticOut),
    );
    _btnFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _btnController, curve: Curves.easeIn),
    );
    _btnController.forward();
  }

  @override
  void dispose() {
    _btnController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _btnFade,
      child: ScaleTransition(
        scale: _btnScale,
        child: GestureDetector(
          onTap: widget.onPressed,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(30),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.15),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: const Center(
              child: Text(
                'Get Started',
                style: TextStyle(
                  color: Color(0xFFF5A623),
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}