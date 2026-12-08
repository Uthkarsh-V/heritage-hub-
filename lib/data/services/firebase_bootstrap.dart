import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

/// Initializes Firebase when platform credentials exist (google-services.json /
/// GoogleService-Info.plist). When absent, the app seamlessly enters Demo Mode
/// with full local state and seeded cultural data.
class FirebaseBootstrap {
  FirebaseBootstrap._();

  static bool isLiveFirebase = false;

  static Future<void> initialize() async {
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp();
      }
      isLiveFirebase = Firebase.apps.isNotEmpty;

      if (isLiveFirebase) {
        await FirebaseMessaging.instance.requestPermission(
          alert: true,
          badge: true,
          sound: true,
        );
      }
    } catch (_) {
      isLiveFirebase = false;
    }
  }
}
