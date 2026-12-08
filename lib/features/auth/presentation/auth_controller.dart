import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../data/models/user_model.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/repositories/heritage_repository.dart';
import '../../../data/services/botpress_service.dart';

class OnboardingPreferences {
  const OnboardingPreferences({
    this.completed = false,
    this.state = 'Karnataka',
    this.district = 'Mysuru',
    this.interests = const ['Jathras & Festivals', 'Temples & Architecture'],
  });

  final bool completed;
  final String state;
  final String district;
  final List<String> interests;

  OnboardingPreferences copyWith({
    bool? completed,
    String? state,
    String? district,
    List<String>? interests,
  }) {
    return OnboardingPreferences(
      completed: completed ?? this.completed,
      state: state ?? this.state,
      district: district ?? this.district,
      interests: interests ?? this.interests,
    );
  }
}

class OnboardingNotifier extends StateNotifier<OnboardingPreferences> {
  OnboardingNotifier() : super(const OnboardingPreferences()) {
    _load();
  }

  static const _kDone = 'hh_onboarding_done';
  static const _kState = 'hh_state';
  static const _kDistrict = 'hh_district';
  static const _kInterests = 'hh_interests';

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    state = OnboardingPreferences(
      completed: prefs.getBool(_kDone) ?? false,
      state: prefs.getString(_kState) ?? 'Karnataka',
      district: prefs.getString(_kDistrict) ?? 'Mysuru',
      interests: prefs.getStringList(_kInterests) ??
          const ['Jathras & Festivals', 'Temples & Architecture'],
    );
  }

  void setRegion({required String selectedState, required String district}) {
    state = state.copyWith(state: selectedState, district: district);
  }

  void toggleInterest(String interest) {
    final next = [...state.interests];
    if (next.contains(interest)) {
      next.remove(interest);
    } else {
      next.add(interest);
    }
    state = state.copyWith(interests: next);
  }

  Future<void> completeOnboarding() async {
    state = state.copyWith(completed: true);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kDone, true);
    await prefs.setString(_kState, state.state);
    await prefs.setString(_kDistrict, state.district);
    await prefs.setStringList(_kInterests, state.interests);
  }
}

class AuthState {
  const AuthState({
    this.user,
    this.isLoading = false,
    this.error,
    this.otpVerificationId,
    this.otpPhone,
  });

  final AppUser? user;
  final bool isLoading;
  final String? error;
  final String? otpVerificationId;
  final String? otpPhone;

  bool get isAuthenticated => user != null;

  AuthState copyWith({
    AppUser? user,
    bool clearUser = false,
    bool? isLoading,
    String? error,
    bool clearError = false,
    String? otpVerificationId,
    bool clearOtp = false,
    String? otpPhone,
  }) {
    return AuthState(
      user: clearUser ? null : (user ?? this.user),
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
      otpVerificationId: clearOtp ? null : (otpVerificationId ?? this.otpVerificationId),
      otpPhone: clearOtp ? null : (otpPhone ?? this.otpPhone),
    );
  }
}

class AuthController extends StateNotifier<AuthState> {
  AuthController(this._repo, this._ref) : super(const AuthState());

  final AuthRepository _repo;
  final Ref _ref;

  Future<bool> loginAsDemo() async {
    state = state.copyWith(isLoading: true, clearError: true);
    final prefs = _ref.read(onboardingProvider);
    final lang = _ref.read(languageProvider);
    final user = await _repo.signInDemo(
      state: prefs.state,
      district: prefs.district,
      languageCode: lang.code,
      interests: prefs.interests,
    );
    state = state.copyWith(user: user, isLoading: false);
    return true;
  }

  Future<bool> loginWithGoogle() async {
    state = state.copyWith(isLoading: true, clearError: true);
    final prefs = _ref.read(onboardingProvider);
    final lang = _ref.read(languageProvider);
    final res = await _repo.signInWithGoogle(
      state: prefs.state,
      district: prefs.district,
      languageCode: lang.code,
      interests: prefs.interests,
    );
    if (res.isSuccess) {
      state = state.copyWith(user: res.user, isLoading: false);
      return true;
    }
    state = state.copyWith(isLoading: false, error: res.error);
    return false;
  }

  Future<bool> loginWithEmail(String email, String password) async {
    state = state.copyWith(isLoading: true, clearError: true);
    final prefs = _ref.read(onboardingProvider);
    final lang = _ref.read(languageProvider);
    final res = await _repo.signInWithEmail(
      email: email,
      password: password,
      state: prefs.state,
      district: prefs.district,
      languageCode: lang.code,
      interests: prefs.interests,
    );
    if (res.isSuccess) {
      state = state.copyWith(user: res.user, isLoading: false);
      return true;
    }
    state = state.copyWith(isLoading: false, error: res.error);
    return false;
  }

  Future<bool> signUpWithEmail(String name, String email, String password) async {
    state = state.copyWith(isLoading: true, clearError: true);
    final prefs = _ref.read(onboardingProvider);
    final lang = _ref.read(languageProvider);
    final res = await _repo.signUpWithEmail(
      name: name,
      email: email,
      password: password,
      state: prefs.state,
      district: prefs.district,
      languageCode: lang.code,
      interests: prefs.interests,
    );
    if (res.isSuccess) {
      state = state.copyWith(user: res.user, isLoading: false);
      return true;
    }
    state = state.copyWith(isLoading: false, error: res.error);
    return false;
  }

  Future<bool> requestOtp(String phone) async {
    state = state.copyWith(isLoading: true, clearError: true);
    final res = await _repo.sendPhoneOtp(phone);
    if (res.verificationId != null) {
      state = state.copyWith(
        isLoading: false,
        otpVerificationId: res.verificationId,
        otpPhone: phone,
      );
      return true;
    }
    state = state.copyWith(isLoading: false, error: res.error);
    return false;
  }

  Future<bool> verifyOtp(String smsCode) async {
    final verId = state.otpVerificationId;
    final phone = state.otpPhone ?? '';
    if (verId == null) {
      state = state.copyWith(error: 'Please request OTP first.');
      return false;
    }
    state = state.copyWith(isLoading: true, clearError: true);
    final prefs = _ref.read(onboardingProvider);
    final lang = _ref.read(languageProvider);
    final res = await _repo.verifyPhoneOtp(
      verificationId: verId,
      smsCode: smsCode,
      phoneNumber: phone,
      state: prefs.state,
      district: prefs.district,
      languageCode: lang.code,
      interests: prefs.interests,
    );
    if (res.isSuccess) {
      state = state.copyWith(user: res.user, isLoading: false, clearOtp: true);
      return true;
    }
    state = state.copyWith(isLoading: false, error: res.error);
    return false;
  }

  void updateRegion(String newState, String newDistrict) {
    _ref.read(onboardingProvider.notifier).setRegion(
          selectedState: newState,
          district: newDistrict,
        );
    if (state.user != null) {
      state = state.copyWith(
        user: state.user!.copyWith(state: newState, district: newDistrict),
      );
    }
  }

  void awardPoints(int delta) {
    if (state.user == null || delta <= 0) return;
    state = state.copyWith(
      user: state.user!.copyWith(points: state.user!.points + delta),
    );
  }

  void addPassportStamp({String? unlockBadge}) {
    if (state.user == null) return;
    final nextStamps = state.user!.passportStamps + 1;
    final nextBadges = [...state.user!.badges];
    if (unlockBadge != null && !nextBadges.contains(unlockBadge)) {
      nextBadges.add(unlockBadge);
    }
    if (nextStamps >= 10 && !nextBadges.contains('Heritage Explorer')) {
      nextBadges.add('Heritage Explorer');
    }
    state = state.copyWith(
      user: state.user!.copyWith(
        passportStamps: nextStamps,
        badges: nextBadges,
      ),
    );
  }

  Future<void> signOut() async {
    await _repo.signOut();
    state = state.copyWith(clearUser: true, clearError: true, clearOtp: true);
  }
}

final authRepositoryProvider = Provider<AuthRepository>((ref) => AuthRepository());
final heritageRepositoryProvider = Provider<HeritageRepository>((ref) => HeritageRepository());
final botpressServiceProvider = Provider<BotpressService>((ref) => BotpressService());

final onboardingProvider =
    StateNotifierProvider<OnboardingNotifier, OnboardingPreferences>(
  (ref) => OnboardingNotifier(),
);

final authControllerProvider = StateNotifierProvider<AuthController, AuthState>(
  (ref) => AuthController(ref.watch(authRepositoryProvider), ref),
);

final darkModeProvider = StateProvider<bool>((ref) => false);
final offlineModeProvider = StateProvider<bool>((ref) => false);
