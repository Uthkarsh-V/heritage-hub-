import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/heritage_theme.dart';
import '../../../core/widgets/heritage_patterns.dart';
import '../../../data/services/firebase_bootstrap.dart';
import 'auth_controller.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController(text: '+91 98450 22331');
  final _otpCtrl = TextEditingController();
  bool _isSignup = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _phoneCtrl.dispose();
    _otpCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    final auth = ref.watch(authControllerProvider);

    return Scaffold(
      body: HeritagePatternBackdrop(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: HeritageColors.warmIvory,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: HeritageColors.gold.withValues(alpha: 0.45),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            FirebaseBootstrap.isLiveFirebase
                                ? Icons.cloud_done
                                : Icons.verified_user_outlined,
                            size: 16,
                            color: HeritageColors.templeGreen,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            FirebaseBootstrap.isLiveFirebase
                                ? 'Firebase Live'
                                : s.t('demo_mode_badge'),
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: HeritageColors.deepMaroon,
                            ),
                          ),
                        ],
                      ),
                    ),
                    _LanguageQuickSwitch(),
                  ],
                ),
                const SizedBox(height: 22),
                const Center(
                  child: CircleAvatar(
                    radius: 36,
                    backgroundColor: HeritageColors.deepMaroon,
                    child: Icon(
                      Icons.temple_hindu_rounded,
                      color: HeritageColors.antiqueGold,
                      size: 36,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  s.t('login_title'),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 6),
                Text(
                  s.t('login_subtitle'),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 22),

                // Instant Demo Login CTA
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: HeritageColors.saffron,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                  ),
                  onPressed: auth.isLoading
                      ? null
                      : () async {
                          final ok = await ref
                              .read(authControllerProvider.notifier)
                              .loginAsDemo();
                          if (ok && context.mounted) context.go('/home');
                        },
                  icon: const Icon(Icons.explore),
                  label: Text(s.t('demo_login')),
                ),
                const SizedBox(height: 12),

                // Google Sign-In
                OutlinedButton.icon(
                  onPressed: auth.isLoading
                      ? null
                      : () async {
                          final ok = await ref
                              .read(authControllerProvider.notifier)
                              .loginWithGoogle();
                          if (ok && context.mounted) context.go('/home');
                        },
                  icon: const Icon(Icons.g_mobiledata_rounded, size: 28),
                  label: Text(s.t('google_signin')),
                ),
                const SizedBox(height: 18),
                const TempleDivider(),
                const SizedBox(height: 18),

                // Email vs Phone OTP Card
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        TabBar(
                          controller: _tabController,
                          labelColor: HeritageColors.deepMaroon,
                          indicatorColor: HeritageColors.saffron,
                          tabs: [
                            Tab(text: s.t('email_login')),
                            Tab(text: s.t('phone_otp')),
                          ],
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          height: _isSignup ? 275 : 220,
                          child: TabBarView(
                            controller: _tabController,
                            children: [
                              _buildEmailTab(s, auth),
                              _buildPhoneTab(s, auth),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                if (auth.error != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: HeritageColors.crimsonAlert.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      auth.error!,
                      style: const TextStyle(
                        color: HeritageColors.crimsonAlert,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmailTab(AppStrings s, AuthState auth) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_isSignup) ...[
          TextField(
            controller: _nameCtrl,
            decoration: const InputDecoration(
              hintText: 'Full Name',
              prefixIcon: Icon(Icons.person_outline),
            ),
          ),
          const SizedBox(height: 10),
        ],
        TextField(
          controller: _emailCtrl,
          keyboardType: TextInputType.emailAddress,
          decoration: InputDecoration(
            hintText: s.t('email_hint'),
            prefixIcon: const Icon(Icons.email_outlined),
          ),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _passCtrl,
          obscureText: true,
          decoration: InputDecoration(
            hintText: s.t('password_hint'),
            prefixIcon: const Icon(Icons.lock_outline),
          ),
        ),
        const SizedBox(height: 12),
        ElevatedButton(
          onPressed: auth.isLoading
              ? null
              : () async {
                  final ctrl = ref.read(authControllerProvider.notifier);
                  final ok = _isSignup
                      ? await ctrl.signUpWithEmail(
                          _nameCtrl.text,
                          _emailCtrl.text,
                          _passCtrl.text,
                        )
                      : await ctrl.loginWithEmail(
                          _emailCtrl.text,
                          _passCtrl.text,
                        );
                  if (ok && mounted) context.go('/home');
                },
          child: Text(_isSignup ? s.t('email_signup') : s.t('email_login')),
        ),
        TextButton(
          onPressed: () => setState(() => _isSignup = !_isSignup),
          child: Text(
            _isSignup ? 'Already have an account? Sign In' : s.t('email_signup'),
          ),
        ),
      ],
    );
  }

  Widget _buildPhoneTab(AppStrings s, AuthState auth) {
    final otpSent = auth.otpVerificationId != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _phoneCtrl,
          keyboardType: TextInputType.phone,
          decoration: InputDecoration(
            hintText: s.t('phone_hint'),
            prefixIcon: const Icon(Icons.phone_android),
          ),
        ),
        const SizedBox(height: 10),
        if (otpSent) ...[
          TextField(
            controller: _otpCtrl,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              hintText: s.t('otp_hint'),
              prefixIcon: const Icon(Icons.sms_outlined),
            ),
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: auth.isLoading
                ? null
                : () async {
                    final ok = await ref
                        .read(authControllerProvider.notifier)
                        .verifyOtp(_otpCtrl.text);
                    if (ok && mounted) context.go('/home');
                  },
            child: Text(s.t('verify_otp')),
          ),
        ] else ...[
          const SizedBox(height: 10),
          ElevatedButton(
            onPressed: auth.isLoading
                ? null
                : () => ref
                    .read(authControllerProvider.notifier)
                    .requestOtp(_phoneCtrl.text),
            child: Text(s.t('send_otp')),
          ),
        ],
      ],
    );
  }
}

class _LanguageQuickSwitch extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(languageProvider);
    return PopupMenuButton<AppLanguage>(
      initialValue: current,
      onSelected: (lang) => ref.read(languageProvider.notifier).setLanguage(lang),
      itemBuilder: (_) => AppLanguage.values
          .map(
            (lang) => PopupMenuItem(
              value: lang,
              child: Text('${lang.nativeName} (${lang.englishName})'),
            ),
          )
          .toList(),
      child: Chip(
        avatar: const Icon(Icons.translate, size: 16, color: HeritageColors.deepMaroon),
        label: Text(current.nativeName),
      ),
    );
  }
}
