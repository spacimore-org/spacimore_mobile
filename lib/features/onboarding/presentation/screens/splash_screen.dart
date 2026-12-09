import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'onboarding_flow.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final Timer _timer;
  late final AnimationController _controller;
  late final Animation<double> _logoScale;
  late final Animation<double> _logoOpacity;
  late final Animation<Offset> _wordmarkOffset;
  late final Animation<double> _wordmarkOpacity;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
    _logoScale = Tween<double>(begin: 0.6, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0, 0.65, curve: Curves.easeOutBack),
      ),
    );
    _logoOpacity = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0, 0.3, curve: Curves.easeOut),
    );
    final wordmarkCurve = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.25, 0.95, curve: Curves.easeOutCubic),
    );
    _wordmarkOffset = Tween<Offset>(
      begin: const Offset(0.25, 0),
      end: Offset.zero,
    ).animate(wordmarkCurve);
    _wordmarkOpacity = wordmarkCurve;
    _controller.forward();
    _timer = Timer(const Duration(milliseconds: 1400), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => const OnboardingWelcomeScreen(),
        ),
      );
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scale = MediaQuery.sizeOf(context).width / 428;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              FadeTransition(
                opacity: reduceMotion
                    ? const AlwaysStoppedAnimation(1.0)
                    : _logoOpacity,
                child: ScaleTransition(
                  scale: reduceMotion
                      ? const AlwaysStoppedAnimation(1.0)
                      : _logoScale,
                  child: Image.asset(
                    'assets/images/splash-mark.png',
                    width: 101 * scale,
                    height: 96 * scale,
                  ),
                ),
              ),
              SizedBox(height: 20 * scale),
              FadeTransition(
                opacity: reduceMotion
                    ? const AlwaysStoppedAnimation(1.0)
                    : _wordmarkOpacity,
                child: SlideTransition(
                  position: reduceMotion
                      ? const AlwaysStoppedAnimation(Offset.zero)
                      : _wordmarkOffset,
                  child: Image.asset(
                    'assets/images/splash-wordmark.png',
                    width: 219 * scale,
                    height: 40 * scale,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
