import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Supported languages: Kannada (default for Karnataka), English, Hindi.
enum AppLanguage {
  kn('kn', 'ಕನ್ನಡ', 'Kannada'),
  en('en', 'English', 'English'),
  hi('hi', 'हिन्दी', 'Hindi');

  const AppLanguage(this.code, this.nativeName, this.englishName);
  final String code;
  final String nativeName;
  final String englishName;

  Locale get locale => Locale(code);

  static AppLanguage fromCode(String? code) {
    return AppLanguage.values.firstWhere(
      (lang) => lang.code == code,
      orElse: () => AppLanguage.kn,
    );
  }
}

class LanguageNotifier extends StateNotifier<AppLanguage> {
  LanguageNotifier() : super(AppLanguage.kn) {
    _loadSavedLanguage();
  }

  static const _prefKey = 'heritage_hub_language';

  Future<void> _loadSavedLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_prefKey);
    if (saved != null) {
      state = AppLanguage.fromCode(saved);
    }
  }

  Future<void> setLanguage(AppLanguage language) async {
    state = language;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefKey, language.code);
  }
}

final languageProvider = StateNotifierProvider<LanguageNotifier, AppLanguage>((ref) {
  return LanguageNotifier();
});

class AppStrings {
  AppStrings(this.lang);
  final AppLanguage lang;

  String t(String key) {
    return _localized[lang.code]?[key] ?? _localized['en']![key] ?? key;
  }

  static const Map<String, Map<String, String>> _localized = {
    'en': {
      'app_name': 'Heritage Hub',
      'tagline': 'Explore, Celebrate & Preserve Indian Culture',
      'splash_sub': 'Jathras • Temples • Folk Art • Bazaar',
      'choose_language': 'Choose Your Language',
      'kn_default_note': 'Kannada is default for Karnataka. You can switch anytime.',
      'choose_region': 'Select Your State & District',
      'choose_interests': 'What heritage inspires you?',
      'continue_btn': 'Continue',
      'get_started': 'Start Exploring',
      'login_title': 'Welcome to Heritage Hub',
      'login_subtitle': 'Connect with regional festivals, creators, and local artisans',
      'demo_login': 'Instant Demo Explorer Login',
      'google_signin': 'Continue with Google',
      'phone_otp': 'Phone OTP Login',
      'email_login': 'Email Sign In',
      'email_signup': 'Create Account',
      'email_hint': 'Email address',
      'password_hint': 'Password',
      'phone_hint': '+91 98765 43210',
      'send_otp': 'Send OTP',
      'verify_otp': 'Verify & Enter',
      'otp_hint': 'Enter 6-digit OTP (demo: 123456)',
      'tab_home': 'Home',
      'tab_reels': 'Reels',
      'tab_photos': 'Photos',
      'tab_events': 'Events',
      'tab_bazaar': 'Bazaar',
      'tab_leaderboard': 'Ranks',
      'good_namaskara': 'Namaskara',
      'search_heritage': 'Search jathras, temples, silk shops...',
      'trending_now': 'Trending Heritage',
      'upcoming_events': 'Upcoming Jathras & Festivals',
      'featured_reels': 'Folk & Culture Reels',
      'photo_of_day': 'Photo of the Day',
      'nearby_bazaar': 'Artisan Bazaar Near You',
      'hub_mitra': 'Hub Mitra AI',
      'ask_mitra_hint': 'Ask Hub Mitra in KN / EN / HI',
      'notifications': 'Notifications',
      'settings': 'Settings',
      'language': 'App Language',
      'dark_mode': 'Dark Theme',
      'offline_mode': 'Offline Jathra Cache',
      'demo_mode_badge': 'Demo Mode (Firebase Ready)',
      'sign_out': 'Sign Out',
      'see_all': 'See All',
      'going': 'Going',
      'free_entry': 'Free Entry',
      'coming_next_step': 'Full module unlocks in the next build step',
      'squads_shortcut': 'Friends & Squads',
      'passport_shortcut': 'Heritage Passport',
      'leaderboard_shortcut': 'Leaderboard & Vouchers',
      'for_you': 'For You',
      'following': 'Following',
      'nearby': 'Nearby',
      'upload_reel': 'Upload Reel',
      'follow': 'Follow',
      'following_btn': 'Following',
      'trending_challenges': 'Trending Sounds & Challenges',
      'comments': 'Comments',
      'add_comment': 'Write a respectful comment...',
      'report_reel': 'Report Reel',
    },
    'kn': {
      'app_name': 'ಹೆರಿಟೇಜ್ ಹಬ್',
      'tagline': 'ಭಾರತೀಯ ಸಂಸ್ಕೃತಿ, ಜಾತ್ರೆ ಮತ್ತು ಪರಂಪರೆಯನ್ನು ಸಂಭ್ರಮಿಸಿ',
      'splash_sub': 'ಜಾತ್ರೆಗಳು • ದೇವಾಲಯಗಳು • ಜಾನಪದ ಕಲೆ • ಬಜಾರ್',
      'choose_language': 'ನಿಮ್ಮ ಭಾಷೆಯನ್ನು ಆಯ್ಕೆಮಾಡಿ',
      'kn_default_note': 'ಕರ್ನಾಟಕದ ಬಳಕೆದಾರರಿಗೆ ಕನ್ನಡ ಪೂರ್ವನಿಯೋಜಿತ ಭಾಷೆಯಾಗಿದೆ.',
      'choose_region': 'ನಿಮ್ಮ ರಾಜ್ಯ ಮತ್ತು ಜಿಲ್ಲೆಯನ್ನು ಆಯ್ಕೆಮಾಡಿ',
      'choose_interests': 'ನಿಮಗೆ ಆಸಕ್ತಿಯಿರುವ ಪರಂಪರೆ ಯಾವುದು?',
      'continue_btn': 'ಮುಂದುವರಿಸಿ',
      'get_started': 'ಪ್ರಾರಂಭಿಸಿ',
      'login_title': 'ಹೆರಿಟೇಜ್ ಹಬ್‌ಗೆ ಸುಸ್ವಾಗತ',
      'login_subtitle': 'ಪ್ರಾದೇಶಿಕ ಜಾತ್ರೆಗಳು, ಕಲಾವಿದರು ಮತ್ತು ಸ್ಥಳೀಯ ಮಾರುಕಟ್ಟೆಗಳೊಂದಿಗೆ ಸೇರಿ',
      'demo_login': 'ತ್ವರಿತ ಡೆಮೊ ಪ್ರವೇಶ (Demo Login)',
      'google_signin': 'Google ಮೂಲಕ ಮುಂದುವರಿಸಿ',
      'phone_otp': 'ಫೋನ್ OTP ಲಾಗಿನ್',
      'email_login': 'ಇಮೇಲ್ ಸೈನ್ ಇನ್',
      'email_signup': 'ಹೊಸ ಖಾತೆ ತೆರೆಯಿರಿ',
      'email_hint': 'ಇಮೇಲ್ ವಿಳಾಸ',
      'password_hint': 'ಪಾಸ್‌ವರ್ಡ್',
      'phone_hint': '+91 98765 43210',
      'send_otp': 'OTP ಕಳುಹಿಸಿ',
      'verify_otp': 'ದೃಢೀಕರಿಸಿ ಮತ್ತು ಪ್ರವೇಶಿಸಿ',
      'otp_hint': '6-ಅಂಕಿಯ OTP ನಮೂದಿಸಿ (demo: 123456)',
      'tab_home': 'ಮುಖಪುಟ',
      'tab_reels': 'ರೀಲ್ಸ್',
      'tab_photos': 'ಫೋಟೋಗಳು',
      'tab_events': 'ಕಾರ್ಯಕ್ರಮ',
      'tab_bazaar': 'ಬಜಾರ್',
      'tab_leaderboard': 'ಶ್ರೇಣಿ',
      'good_namaskara': 'ನಮಸ್ಕಾರ',
      'search_heritage': 'ಜಾತ್ರೆ, ದೇವಾಲಯ, ರೇಷ್ಮೆ ಅಂಗಡಿ ಹುಡುಕಿ...',
      'trending_now': 'ಟ್ರೆಂಡಿಂಗ್ ಪರಂಪರೆ',
      'upcoming_events': 'ಮುಂಬರುವ ಜಾತ್ರೆ ಮತ್ತು ಉತ್ಸವಗಳು',
      'featured_reels': 'ಜಾನಪದ ಮತ್ತು ಸಂಸ್ಕೃತಿ ರೀಲ್ಸ್',
      'photo_of_day': 'ಇಂದಿನ ವಿಶೇಷ ಫೋಟೋ',
      'nearby_bazaar': 'ಹತ್ತಿರದ ಕರಕುಶಲ ಬಜಾರ್',
      'hub_mitra': 'ಹಬ್ ಮಿತ್ರ AI',
      'ask_mitra_hint': 'ಕನ್ನಡ / EN / HI ನಲ್ಲಿ ಕೇಳಿ',
      'notifications': 'ಸೂಚನೆಗಳು',
      'settings': 'ಸೆಟ್ಟಿಂಗ್‌ಗಳು',
      'language': 'ಆ್ಯಪ್ ಭಾಷೆ',
      'dark_mode': 'ಡಾರ್ಕ್ ಥೀಮ್',
      'offline_mode': 'ಆಫ್‌ಲೈನ್ ಜಾತ್ರೆ ಕ್ಯಾಶ್',
      'demo_mode_badge': 'ಡೆಮೊ ಮೋಡ್ (Firebase ಸಿದ್ಧ)',
      'sign_out': 'ಲಾಗ್ ಔಟ್',
      'see_all': 'ಎಲ್ಲಾ ನೋಡಿ',
      'going': 'ಭಾಗವಹಿಸುತ್ತಿದ್ದಾರೆ',
      'free_entry': 'ಉಚಿತ ಪ್ರವೇಶ',
      'coming_next_step': 'ಮುಂದಿನ ಹಂತದಲ್ಲಿ ಪೂರ್ಣ ಮಾಡ್ಯೂಲ್ ಲಭ್ಯವಾಗುತ್ತದೆ',
      'squads_shortcut': 'ಸ್ನೇಹಿತರು ಮತ್ತು ಸ್ಕ್ವಾಡ್',
      'passport_shortcut': 'ಹೆರಿಟೇಜ್ ಪಾಸ್‌ಪೋರ್ಟ್',
      'leaderboard_shortcut': 'ಲೀಡರ್‌ಬೋರ್ಡ್ ಮತ್ತು ವೋಚರ್‌ಗಳು',
      'for_you': 'ನಿಮಗಾಗಿ',
      'following': 'ಅನುಸರಿಸುವವರು',
      'nearby': 'ಹತ್ತಿರದವು',
      'upload_reel': 'ರೀಲ್ ಅಪ್‌ಲೋಡ್',
      'follow': 'ಅನುಸರಿಸಿ',
      'following_btn': 'ಅನುಸರಿಸಲಾಗಿದೆ',
      'trending_challenges': 'ಟ್ರೆಂಡಿಂಗ್ ಸೌಂಡ್ ಮತ್ತು ಸವಾಲುಗಳು',
      'comments': 'ಕಾಮೆಂಟ್‌ಗಳು',
      'add_comment': 'ನಿಮ್ಮ ಅಭಿಪ್ರಾಯ ಬರೆಯಿರಿ...',
      'report_reel': 'ವರದಿ ಮಾಡಿ',
    },
    'hi': {
      'app_name': 'हेरिटेज हब',
      'tagline': 'भारतीय क्षेत्रीय विरासत, उत्सव और परंपराओं को संजोएं',
      'splash_sub': 'जात्रा • मंदिर • लोक कला • बाज़ार',
      'choose_language': 'अपनी भाषा चुनें',
      'kn_default_note': 'कर्नाटक के उपयोगकर्ताओं के लिए कन्नड़ डिफ़ॉल्ट है। आप कभी भी बदल सकते हैं।',
      'choose_region': 'अपना राज्य और जिला चुनें',
      'choose_interests': 'आपको कौन-सी विरासत पसंद है?',
      'continue_btn': 'आगे बढ़ें',
      'get_started': 'खोज शुरू करें',
      'login_title': 'हेरिटेज हब में स्वागत है',
      'login_subtitle': 'क्षेत्रीय उत्सवों, कलाकारों और स्थानीय बाज़ारों से जुड़ें',
      'demo_login': 'त्वरित डेमो लॉगिन (Demo)',
      'google_signin': 'Google से जारी रखें',
      'phone_otp': 'फ़ोन OTP लॉगिन',
      'email_login': 'ईमेल साइन इन',
      'email_signup': 'नया खाता बनाएं',
      'email_hint': 'ईमेल पता',
      'password_hint': 'पासवर्ड',
      'phone_hint': '+91 98765 43210',
      'send_otp': 'OTP भेजें',
      'verify_otp': 'सत्यापित करें',
      'otp_hint': '6-अंकीय OTP दर्ज करें (demo: 123456)',
      'tab_home': 'होम',
      'tab_reels': 'रील्स',
      'tab_photos': 'फ़ोटो',
      'tab_events': 'कार्यक्रम',
      'tab_bazaar': 'बाज़ार',
      'tab_leaderboard': 'रैंकिंग',
      'good_namaskara': 'नमस्कार',
      'search_heritage': 'जात्रा, मंदिर, सिल्क दुकानें खोजें...',
      'trending_now': 'ट्रेंडिंग विरासत',
      'upcoming_events': 'आगामी जात्रा और उत्सव',
      'featured_reels': 'लोक और संस्कृति रील्स',
      'photo_of_day': 'आज की विशेष फ़ोटो',
      'nearby_bazaar': 'पास का शिल्प बाज़ार',
      'hub_mitra': 'हब मित्र AI',
      'ask_mitra_hint': 'कन्नड़ / EN / HI में पूछें',
      'notifications': 'सूचनाएं',
      'settings': 'सेटिंग्स',
      'language': 'ऐप भाषा',
      'dark_mode': 'डार्क थीम',
      'offline_mode': 'ऑफ़लाइन जात्रा कैश',
      'demo_mode_badge': 'डेमो मोड (Firebase तैयार)',
      'sign_out': 'साइन आउट',
      'see_all': 'सभी देखें',
      'going': 'जा रहे हैं',
      'free_entry': 'निःशुल्क प्रवेश',
      'coming_next_step': 'अगले चरण में पूरा मॉड्यूल खुलेगा',
      'squads_shortcut': 'मित्र और स्क्वाड',
      'passport_shortcut': 'हेरिटेज पासपोर्ट',
      'leaderboard_shortcut': 'लीडरबोर्ड और वाउचर',
      'for_you': 'आपके लिए',
      'following': 'फ़ॉलोइंग',
      'nearby': 'आस-पास',
      'upload_reel': 'रील अपलोड',
      'follow': 'फ़ॉलो करें',
      'following_btn': 'फ़ॉलो किया',
      'trending_challenges': 'ट्रेंडिंग साउंड और चैलेंज',
      'comments': 'टिप्पणियाँ',
      'add_comment': 'एक टिप्पणी लिखें...',
      'report_reel': 'रिपोर्ट करें',
    },
  };
}

final stringsProvider = Provider<AppStrings>((ref) {
  final lang = ref.watch(languageProvider);
  return AppStrings(lang);
});
