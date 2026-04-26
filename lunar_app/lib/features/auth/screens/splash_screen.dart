// lib/features/auth/screens/splash_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/auth_provider.dart';
import '../../../core/theme/app_theme.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() =>
      _SplashScreenState();
}

class _SplashScreenState
    extends ConsumerState<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _logoCtrl;
  late final AnimationController _textCtrl;
  late final Animation<double> _logoFade;
  late final Animation<double> _logoScale;
  late final Animation<double> _textFade;
  late final Animation<Offset> _textSlide;

  @override
  void initState() {
    super.initState();
    _logoCtrl = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 900));
    _textCtrl = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 700));
    _logoFade = Tween<double>(begin: 0, end: 1).animate(
        CurvedAnimation(parent: _logoCtrl, curve: Curves.easeOut));
    _logoScale = Tween<double>(begin: 0.5, end: 1).animate(
        CurvedAnimation(parent: _logoCtrl, curve: Curves.easeOutBack));
    _textFade = Tween<double>(begin: 0, end: 1).animate(
        CurvedAnimation(parent: _textCtrl, curve: Curves.easeIn));
    _textSlide = Tween<Offset>(
            begin: const Offset(0, 0.3), end: Offset.zero)
        .animate(CurvedAnimation(
            parent: _textCtrl, curve: Curves.easeOutCubic));
    _run();
  }

  Future<void> _run() async {
    await Future.delayed(const Duration(milliseconds: 200));
    _logoCtrl.forward();
    await Future.delayed(const Duration(milliseconds: 600));
    _textCtrl.forward();
    await Future.delayed(const Duration(milliseconds: 1800));
    if (!mounted) return;
    await _navigate();
  }

  Future<void> _navigate() async {
    final user = ref.read(authStateProvider).valueOrNull;
    if (user == null) { context.go('/login'); return; }
    final exists = await ref
        .read(authNotifierProvider.notifier)
        .profileExists(user.uid);
    if (!mounted) return;
    if (exists) {
      context.go('/home');
    } else {
      context.go('/register', extra: {
        'uid': user.uid, 'phone': user.phoneNumber ?? '',
      });
    }
  }

  @override
  void dispose() {
    _logoCtrl.dispose();
    _textCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.navyDark,
      body: Stack(children: [
        // bg circles
        Positioned(top: -80, right: -80,
          child: Container(width: 250, height: 250,
            decoration: BoxDecoration(shape: BoxShape.circle,
              color: AppColors.navy.withValues(alpha: 0.6)))),
        Positioned(bottom: -100, left: -60,
          child: Container(width: 280, height: 280,
            decoration: BoxDecoration(shape: BoxShape.circle,
              color: AppColors.navyLight.withValues(alpha: 0.4)))),
        Positioned(top: 200, left: -40,
          child: Container(width: 120, height: 120,
            decoration: BoxDecoration(shape: BoxShape.circle,
              color: AppColors.gold.withValues(alpha: 0.06)))),

        Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Logo
              ScaleTransition(
                scale: _logoScale,
                child: FadeTransition(
                  opacity: _logoFade,
                  child: Container(
                    width: 120, height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.navyLight,
                      border: Border.all(color: AppColors.gold, width: 2),
                      boxShadow: [
                        BoxShadow(color: AppColors.gold.withValues(alpha: 0.3),
                          blurRadius: 30, spreadRadius: 2),
                      ],
                    ),
                    child: const Icon(Icons.diamond_outlined,
                        color: AppColors.gold, size: 50),
                  ),
                ),
              ),

              const SizedBox(height: 36),

              SlideTransition(
                position: _textSlide,
                child: FadeTransition(
                  opacity: _textFade,
                  child: Column(children: [
                    ShaderMask(
                      shaderCallback: (b) => const LinearGradient(
                        colors: [AppColors.goldLight, AppColors.gold, AppColors.goldDark],
                      ).createShader(b),
                      child: Text('LUNAR',
                        style: Theme.of(context).textTheme.displayLarge?.copyWith(
                          fontSize: 44, letterSpacing: 12,
                          color: Colors.white, fontWeight: FontWeight.w700)),
                    ),
                    Text('JEWELLERS',
                      style: TextStyle(
                        fontSize: 14, letterSpacing: 8,
                        color: AppColors.textOnDark.withValues(alpha: 0.7),
                        fontFamily: 'Cinzel', fontWeight: FontWeight.w300)),
                    const SizedBox(height: 16),
                    Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Container(width: 36, height: 1,
                        decoration: BoxDecoration(gradient: LinearGradient(
                          colors: [Colors.transparent, AppColors.gold]))),
                      Container(width: 5, height: 5, margin: const EdgeInsets.symmetric(horizontal: 8),
                        decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.gold)),
                      Container(width: 36, height: 1,
                        decoration: BoxDecoration(gradient: LinearGradient(
                          colors: [AppColors.gold, Colors.transparent]))),
                    ]),
                    const SizedBox(height: 10),
                    Text('Pure. Trusted. Timeless.',
                      style: TextStyle(fontSize: 12, letterSpacing: 2,
                        color: AppColors.textOnDark.withValues(alpha: 0.5),
                        fontStyle: FontStyle.italic)),
                  ]),
                ),
              ),

              const SizedBox(height: 80),

              SizedBox(width: 24, height: 24,
                child: CircularProgressIndicator(strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation(
                      AppColors.gold.withValues(alpha: 0.6)))),
            ],
          ),
        ),
      ]),
    );
  }
}
