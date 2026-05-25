import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../utils/app_colors.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  static const String routeName = '/splash';

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  static const String _logoPath = 'assets/roktosheba_logo.png';

  late final PageController _pageController;
  late final AnimationController _bgCtrl;
  late final AnimationController _pulseCtrl;

  late final Animation<double> _bgRotate;
  late final Animation<double> _pulseScale;
  late final Animation<double> _pulseOpacity;

  int _currentStep = 0;
  Timer? _stepTimer;
  Timer? _navigationTimer;

  final List<_SplashStep> _steps = const [
    _SplashStep(
      title: 'Rokto Sheba',
      subtitle: 'A Drop of Care, A Gift of Life',
      description:
          'Connect blood donors and recipients faster in emergency moments.',
      icon: Icons.bloodtype_rounded,
    ),
    _SplashStep(
      title: 'Find Donors Fast',
      subtitle: 'Search by blood group and location',
      description:
          'Reach nearby available donors with a clean and simple experience.',
      icon: Icons.people_alt_rounded,
    ),
    _SplashStep(
      title: 'Save Lives Together',
      subtitle: 'Every donation matters',
      description:
          'Create requests, manage donors, and help people when they need it most.',
      icon: Icons.favorite_rounded,
    ),
  ];

  @override
  void initState() {
    super.initState();

    _pageController = PageController();

    _bgCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();

    _bgRotate = Tween<double>(begin: 0, end: 2 * math.pi).animate(_bgCtrl);

    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);

    _pulseScale = Tween<double>(
      begin: 1.0,
      end: 1.18,
    ).animate(CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut));

    _pulseOpacity = Tween<double>(
      begin: 0.35,
      end: 0.0,
    ).animate(CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut));

    _startSplashFlow();
  }

  void _startSplashFlow() {
    _stepTimer = Timer.periodic(const Duration(milliseconds: 1600), (timer) {
      if (!mounted) return;

      if (_currentStep < _steps.length - 1) {
        _currentStep++;

        _pageController.animateToPage(
          _currentStep,
          duration: const Duration(milliseconds: 650),
          curve: Curves.easeInOutCubic,
        );

        setState(() {});
      } else {
        timer.cancel();
      }
    });

    _navigationTimer = Timer(const Duration(milliseconds: 5200), () {
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/auth-wrapper');
    });
  }

  void _skipSplash() {
    _stepTimer?.cancel();
    _navigationTimer?.cancel();

    Navigator.pushReplacementNamed(context, '/auth-wrapper');
  }

  @override
  void dispose() {
    _stepTimer?.cancel();
    _navigationTimer?.cancel();
    _pageController.dispose();
    _bgCtrl.dispose();
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(gradient: AppColors.splashGradient),
        child: Stack(
          children: [
            _AnimatedBackgroundCircle(
              animation: _bgRotate,
              top: -120,
              right: -120,
              size: 380,
              borderWidth: 60,
              opacity: 0.08,
              rotationMultiplier: 0.3,
            ),
            _AnimatedBackgroundCircle(
              animation: _bgRotate,
              bottom: -160,
              left: -100,
              size: 440,
              borderWidth: 80,
              opacity: 0.05,
              rotationMultiplier: -0.2,
            ),

            SafeArea(
              child: Column(
                children: [
                  Align(
                    alignment: Alignment.topRight,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 8, right: 16),
                      child: TextButton(
                        onPressed: _skipSplash,
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.white,
                          backgroundColor: Colors.white.withValues(alpha: 0.14),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                        child: const Text(
                          'Skip',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                  ),

                  Expanded(
                    child: PageView.builder(
                      controller: _pageController,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _steps.length,
                      itemBuilder: (context, index) {
                        final step = _steps[index];

                        return _SplashStepView(
                          step: step,
                          logoPath: _logoPath,
                          pulseScale: _pulseScale,
                          pulseOpacity: _pulseOpacity,
                          showLogo: index == 0,
                        );
                      },
                    ),
                  ),

                  _StepIndicator(
                    currentStep: _currentStep,
                    totalSteps: _steps.length,
                  ),

                  const SizedBox(height: 24),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 28),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(30),
                      child: LinearProgressIndicator(
                        minHeight: 5,
                        value: (_currentStep + 1) / _steps.length,
                        backgroundColor: Colors.white.withValues(alpha: 0.20),
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          Colors.white,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 34),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SplashStepView extends StatelessWidget {
  const _SplashStepView({
    required this.step,
    required this.logoPath,
    required this.pulseScale,
    required this.pulseOpacity,
    required this.showLogo,
  });

  final _SplashStep step;
  final String logoPath;
  final Animation<double> pulseScale;
  final Animation<double> pulseOpacity;
  final bool showLogo;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      key: ValueKey(step.title),
      tween: Tween<double>(begin: 0.92, end: 1.0),
      duration: const Duration(milliseconds: 650),
      curve: Curves.easeOutBack,
      builder: (context, scale, child) {
        return Opacity(
          opacity: ((scale - 0.92) / 0.08).clamp(0.0, 1.0),
          child: Transform.scale(scale: scale, child: child),
        );
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedBuilder(
              animation: pulseScale,
              builder: (context, child) {
                return Stack(
                  alignment: Alignment.center,
                  children: [
                    Transform.scale(
                      scale: pulseScale.value,
                      child: Container(
                        width: 160,
                        height: 160,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(
                            alpha: pulseOpacity.value,
                          ),
                        ),
                      ),
                    ),
                    child!,
                  ],
                );
              },
              child: Container(
                width: 128,
                height: 128,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.20),
                      blurRadius: 30,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                child: showLogo
                    ? Image.asset(
                        logoPath,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) {
                          return const Icon(
                            Icons.bloodtype_rounded,
                            size: 58,
                            color: AppColors.primary,
                          );
                        },
                      )
                    : Icon(step.icon, size: 62, color: AppColors.primary),
              ),
            ),

            const SizedBox(height: 38),

            Text(
              step.title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 38,
                fontWeight: FontWeight.w900,
                letterSpacing: -0.7,
              ),
            ),

            const SizedBox(height: 12),

            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 9),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
              ),
              child: Text(
                step.subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.2,
                ),
              ),
            ),

            const SizedBox(height: 18),

            Text(
              step.description,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.82),
                fontSize: 15,
                height: 1.5,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StepIndicator extends StatelessWidget {
  const _StepIndicator({required this.currentStep, required this.totalSteps});

  final int currentStep;
  final int totalSteps;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(totalSteps, (index) {
        final bool isActive = index == currentStep;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: isActive ? 26 : 8,
          height: 8,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: isActive ? 1.0 : 0.35),
            borderRadius: BorderRadius.circular(20),
          ),
        );
      }),
    );
  }
}

class _AnimatedBackgroundCircle extends StatelessWidget {
  const _AnimatedBackgroundCircle({
    required this.animation,
    required this.size,
    required this.borderWidth,
    required this.opacity,
    required this.rotationMultiplier,
    this.top,
    this.right,
    this.bottom,
    this.left,
  });

  final Animation<double> animation;
  final double size;
  final double borderWidth;
  final double opacity;
  final double rotationMultiplier;
  final double? top;
  final double? right;
  final double? bottom;
  final double? left;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        return Positioned(
          top: top,
          right: right,
          bottom: bottom,
          left: left,
          child: Transform.rotate(
            angle: animation.value * rotationMultiplier,
            child: Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withValues(alpha: opacity),
                  width: borderWidth,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SplashStep {
  const _SplashStep({
    required this.title,
    required this.subtitle,
    required this.description,
    required this.icon,
  });

  final String title;
  final String subtitle;
  final String description;
  final IconData icon;
}
