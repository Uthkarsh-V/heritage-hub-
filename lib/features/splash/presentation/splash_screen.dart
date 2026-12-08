import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/heritage_theme.dart';
import '../../auth/presentation/auth_controller.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();
    _scaleAnim = CurvedAnimation(parent: _controller, curve: Curves.easeOutBack);

    Future<void>.delayed(const Duration(milliseconds: 1600), () {
      if (!mounted) return;
      final auth = ref.read(authControllerProvider);
      final onboarding = ref.read(onboardingProvider);
      if (auth.isAuthenticated) {
        context.go('/home');
      } else if (onboarding.completed) {
        context.go('/login');
      } else {
        context.go('/onboarding');
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              HeritageColors.royalMaroon,
              HeritageColors.deepMaroon,
              Color(0xFF91341D),
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: ScaleTransition(
              scale: _scaleAnim,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 108,
                      height: 108,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: HeritageColors.cream.withValues(alpha: 0.12),
                        border: Border.all(
                          color: HeritageColors.antiqueGold,
                          width: 2.2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: HeritageColors.gold.withValues(alpha: 0.32),
                            blurRadius: 28,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.temple_hindu_rounded,
                        size: 54,
                        color: HeritageColors.antiqueGold,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      s.t('app_name'),
                      style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                            color: HeritageColors.antiqueGold,
                            fontSize: 34,
                            letterSpacing: 0.6,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      s.t('tagline'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: HeritageColors.cream,
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: HeritageColors.gold.withValues(alpha: 0.45),
                        ),
                      ),
                      child: Text(
                        s.t('splash_sub'),
                        style: const TextStyle(
                          color: HeritageColors.antiqueGold,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 36),
                    const SizedBox(
                      width: 26,
                      height: 26,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.4,
                        color: HeritageColors.antiqueGold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
