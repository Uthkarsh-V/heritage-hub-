import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../models/user_model.dart';
import '../seed/demo_seed_data.dart';
import 'firebase_bootstrap.dart';

class AuthResult {
  const AuthResult({this.user, this.error, this.verificationId});

  final AppUser? user;
  final String? error;
  final String? verificationId;

  bool get isSuccess => user != null && error == null;
}

class AuthRepository {
  Future<AppUser> signInDemo({
    required String state,
    required String district,
    required String languageCode,
    required List<String> interests,
  }) async {
    final base = DemoSeedData.users.first;
    return base.copyWith(
      state: state,
      district: district,
      languageCode: languageCode,
      interests: interests.isEmpty ? base.interests : interests,
    );
  }

  Future<AuthResult> signInWithEmail({
    required String email,
    required String password,
    required String state,
    required String district,
    required String languageCode,
    required List<String> interests,
  }) async {
    if (email.trim().isEmpty || !email.contains('@')) {
      return const AuthResult(error: 'Please enter a valid email address.');
    }
    if (password.length < 6) {
      return const AuthResult(error: 'Password must be at least 6 characters.');
    }

    if (!FirebaseBootstrap.isLiveFirebase) {
      final namePart = email.split('@').first;
      final cleanName = namePart.isEmpty
          ? 'Explorer'
          : '${namePart[0].toUpperCase()}${namePart.substring(1)}';
      return AuthResult(
        user: AppUser(
          id: 'demo_${email.hashCode}',
          name: cleanName,
          handle: '@${namePart.toLowerCase()}',
          email: email.trim(),
          state: state,
          district: district,
          languageCode: languageCode,
          interests: interests,
          points: 120,
          badges: const ['New Explorer'],
          passportStamps: 1,
        ),
      );
    }

    try {
      final cred = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = await _fetchOrCreateFirestoreUser(
        cred.user!,
        state: state,
        district: district,
        languageCode: languageCode,
        interests: interests,
      );
      return AuthResult(user: user);
    } on FirebaseAuthException catch (e) {
      return AuthResult(error: e.message ?? 'Email sign-in failed.');
    }
  }

  Future<AuthResult> signUpWithEmail({
    required String name,
    required String email,
    required String password,
    required String state,
    required String district,
    required String languageCode,
    required List<String> interests,
  }) async {
    if (name.trim().isEmpty) {
      return const AuthResult(error: 'Please enter your name.');
    }
    if (!email.contains('@') || password.length < 6) {
      return const AuthResult(error: 'Enter a valid email and 6+ character password.');
    }

    if (!FirebaseBootstrap.isLiveFirebase) {
      return AuthResult(
        user: AppUser(
          id: 'demo_${DateTime.now().millisecondsSinceEpoch}',
          name: name.trim(),
          handle: '@${name.trim().toLowerCase().replaceAll(' ', '_')}',
          email: email.trim(),
          state: state,
          district: district,
          languageCode: languageCode,
          interests: interests,
          points: 50,
          badges: const ['Heritage Beginner'],
          passportStamps: 1,
        ),
      );
    }

    try {
      final cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      await cred.user?.updateDisplayName(name.trim());
      final user = await _fetchOrCreateFirestoreUser(
        cred.user!,
        fallbackName: name.trim(),
        state: state,
        district: district,
        languageCode: languageCode,
        interests: interests,
      );
      return AuthResult(user: user);
    } on FirebaseAuthException catch (e) {
      return AuthResult(error: e.message ?? 'Sign-up failed.');
    }
  }

  Future<AuthResult> signInWithGoogle({
    required String state,
    required String district,
    required String languageCode,
    required List<String> interests,
  }) async {
    if (!FirebaseBootstrap.isLiveFirebase) {
      return AuthResult(
        user: DemoSeedData.users.first.copyWith(
          state: state,
          district: district,
          languageCode: languageCode,
          interests: interests,
        ),
      );
    }

    try {
      final googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) {
        return const AuthResult(error: 'Google sign-in cancelled.');
      }
      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      final cred = await FirebaseAuth.instance.signInWithCredential(credential);
      final user = await _fetchOrCreateFirestoreUser(
        cred.user!,
        state: state,
        district: district,
        languageCode: languageCode,
        interests: interests,
      );
      return AuthResult(user: user);
    } catch (e) {
      return AuthResult(error: 'Google sign-in failed: $e');
    }
  }

  Future<AuthResult> sendPhoneOtp(String phoneNumber) async {
    final normalized = phoneNumber.trim();
    if (normalized.length < 10) {
      return const AuthResult(error: 'Enter a valid mobile number with country code.');
    }

    if (!FirebaseBootstrap.isLiveFirebase) {
      return const AuthResult(verificationId: 'demo-otp-verification-id');
    }

    final completer = Completer<AuthResult>();
    await FirebaseAuth.instance.verifyPhoneNumber(
      phoneNumber: normalized.startsWith('+') ? normalized : '+91$normalized',
      verificationCompleted: (credential) async {
        final res = await FirebaseAuth.instance.signInWithCredential(credential);
        if (!completer.isCompleted && res.user != null) {
          final appUser = await _fetchOrCreateFirestoreUser(
            res.user!,
            state: 'Karnataka',
            district: 'Mysuru',
            languageCode: 'kn',
            interests: const [],
          );
          completer.complete(AuthResult(user: appUser));
        }
      },
      verificationFailed: (e) {
        if (!completer.isCompleted) {
          completer.complete(AuthResult(error: e.message ?? 'OTP request failed.'));
        }
      },
      codeSent: (verificationId, _) {
        if (!completer.isCompleted) {
          completer.complete(AuthResult(verificationId: verificationId));
        }
      },
      codeAutoRetrievalTimeout: (_) {},
    );
    return completer.future;
  }

  Future<AuthResult> verifyPhoneOtp({
    required String verificationId,
    required String smsCode,
    required String phoneNumber,
    required String state,
    required String district,
    required String languageCode,
    required List<String> interests,
  }) async {
    if (smsCode.trim().length != 6) {
      return const AuthResult(error: 'Please enter the 6-digit OTP.');
    }

    if (!FirebaseBootstrap.isLiveFirebase) {
      if (smsCode.trim() != '123456') {
        return const AuthResult(error: 'Invalid demo OTP. Use 123456.');
      }
      return AuthResult(
        user: AppUser(
          id: 'demo_phone_${phoneNumber.hashCode}',
          name: 'Karnataka Explorer',
          handle: '@explorer_${phoneNumber.substring(phoneNumber.length - 4)}',
          phone: phoneNumber,
          state: state,
          district: district,
          languageCode: languageCode,
          interests: interests,
          points: 80,
          badges: const ['OTP Verified'],
          passportStamps: 1,
        ),
      );
    }

    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: smsCode.trim(),
      );
      final res = await FirebaseAuth.instance.signInWithCredential(credential);
      final user = await _fetchOrCreateFirestoreUser(
        res.user!,
        state: state,
        district: district,
        languageCode: languageCode,
        interests: interests,
      );
      return AuthResult(user: user);
    } on FirebaseAuthException catch (e) {
      return AuthResult(error: e.message ?? 'OTP verification failed.');
    }
  }

  Future<void> signOut() async {
    if (FirebaseBootstrap.isLiveFirebase) {
      await FirebaseAuth.instance.signOut();
      await GoogleSignIn().signOut();
    }
  }

  Future<AppUser> _fetchOrCreateFirestoreUser(
    User fbUser, {
    String? fallbackName,
    required String state,
    required String district,
    required String languageCode,
    required List<String> interests,
  }) async {
    final docRef = FirebaseFirestore.instance.collection('users').doc(fbUser.uid);
    final snap = await docRef.get();
    if (snap.exists && snap.data() != null) {
      final d = snap.data()!;
      return AppUser(
        id: fbUser.uid,
        name: (d['name'] as String?) ?? fbUser.displayName ?? 'Explorer',
        handle: (d['handle'] as String?) ?? '@explorer',
        email: d['email'] as String?,
        phone: d['phone'] as String?,
        state: (d['state'] as String?) ?? state,
        district: (d['district'] as String?) ?? district,
        languageCode: (d['languageCode'] as String?) ?? languageCode,
        interests: List<String>.from((d['interests'] as List?) ?? interests),
        points: (d['points'] as int?) ?? 0,
        badges: List<String>.from((d['badges'] as List?) ?? const []),
        passportStamps: (d['passportStamps'] as int?) ?? 0,
      );
    }

    final name = fallbackName ?? fbUser.displayName ?? 'Heritage Explorer';
    final newUser = AppUser(
      id: fbUser.uid,
      name: name,
      handle: '@${name.toLowerCase().replaceAll(' ', '_')}',
      email: fbUser.email,
      phone: fbUser.phoneNumber,
      state: state,
      district: district,
      languageCode: languageCode,
      interests: interests,
      points: 50,
      badges: const ['Welcome Explorer'],
      passportStamps: 1,
    );
    await docRef.set(newUser.toMap());
    return newUser;
  }
}
