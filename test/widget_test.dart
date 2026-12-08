import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:heritage_hub/core/l10n/app_localizations.dart';
import 'package:heritage_hub/data/repositories/auth_repository.dart';
import 'package:heritage_hub/data/seed/demo_seed_data.dart';
import 'package:heritage_hub/features/auth/presentation/auth_controller.dart';
import 'package:heritage_hub/features/events/presentation/events_controller.dart';
import 'package:heritage_hub/features/photos/presentation/photos_controller.dart';
import 'package:heritage_hub/features/reels/presentation/reels_controller.dart';

void main() {
  test('Seeded demo dataset contains required counts', () {
    expect(DemoSeedData.reels.length, 12);
    expect(DemoSeedData.photos.length, 20);
    expect(DemoSeedData.events.length, 15);
    expect(DemoSeedData.users.length, 10);
    expect(DemoSeedData.squads.length, 3);
  });

  test('Default language is Kannada and supports EN/HI switching', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    expect(container.read(languageProvider), AppLanguage.kn);
    expect(container.read(stringsProvider).t('app_name'), 'ಹೆರಿಟೇಜ್ ಹಬ್');

    container.read(languageProvider.notifier).setLanguage(AppLanguage.en);
    expect(container.read(stringsProvider).t('app_name'), 'Heritage Hub');

    container.read(languageProvider.notifier).setLanguage(AppLanguage.hi);
    expect(container.read(stringsProvider).t('app_name'), 'हेरिटेज हब');
  });

  test('AuthRepository demo login and demo OTP verification succeed', () async {
    final repo = AuthRepository();
    final demoUser = await repo.signInDemo(
      state: 'Karnataka',
      district: 'Mysuru',
      languageCode: 'kn',
      interests: const ['Jathras & Festivals'],
    );
    expect(demoUser.district, 'Mysuru');

    final otpReq = await repo.sendPhoneOtp('+91 98450 22331');
    expect(otpReq.verificationId, isNotNull);

    final otpVerify = await repo.verifyPhoneOtp(
      verificationId: otpReq.verificationId!,
      smsCode: '123456',
      phoneNumber: '+91 98450 22331',
      state: 'Karnataka',
      district: 'Mysuru',
      languageCode: 'kn',
      interests: const [],
    );
    expect(otpVerify.isSuccess, isTrue);
  });

  test('ReelsController supports like, comment, filter, and upload +10 pts', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    await container.read(authControllerProvider.notifier).loginAsDemo();
    final initialPts = container.read(authControllerProvider).user!.points;

    final reelsCtrl = container.read(reelsControllerProvider.notifier);
    final firstReel = container.read(reelsControllerProvider).reels.first;
    final initialLikes = firstReel.likes;

    reelsCtrl.toggleLike(firstReel.id);
    expect(
      container.read(reelsControllerProvider).reels.first.likes,
      initialLikes + 1,
    );

    reelsCtrl.addComment(firstReel.id, 'Kavya', 'Superb cultural reel!');
    expect(
      container.read(reelsControllerProvider).reels.first.comments.first.text,
      'Superb cultural reel!',
    );

    reelsCtrl.toggleHashtagFilter('#MyJathra');
    final filtered = container.read(reelsControllerProvider).visibleReels(
          district: 'Mysuru',
          userInterests: const [],
        );
    expect(filtered.every((r) => r.hashtags.contains('#MyJathra')), isTrue);

    reelsCtrl.uploadReel(
      title: 'Kambala Dawn Run',
      location: 'Moodabidri',
      district: 'Mangaluru',
      category: 'Festival',
      languageCode: 'kn',
      durationSeconds: 30,
      hashtags: const ['#MyJathra'],
      soundName: 'Traditional Dollu Rhythm - Mysuru Troupe',
    );

    expect(container.read(reelsControllerProvider).reels.length, 13);
    expect(container.read(authControllerProvider).user!.points, initialPts + 10);
  });

  test('PhotosController & EventsController update likes, check-in points, and stamps', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    await container.read(authControllerProvider.notifier).loginAsDemo();
    final startPts = container.read(authControllerProvider).user!.points;
    final startStamps = container.read(authControllerProvider).user!.passportStamps;

    final photosCtrl = container.read(photosControllerProvider.notifier);
    photosCtrl.uploadPhoto(
      title: 'Hoysala Pillar',
      story: 'Intricate carving in Belur',
      location: 'Belur',
      district: 'Hassan',
      category: 'Temple',
      contestTheme: 'Temple Architecture',
    );
    expect(container.read(photosControllerProvider).photos.length, 21);
    expect(container.read(authControllerProvider).user!.points, startPts + 10);

    final eventsCtrl = container.read(eventsControllerProvider.notifier);
    eventsCtrl.setFilter(EventFilter.jathraOnly);
    final jathras = container
        .read(eventsControllerProvider)
        .filteredEvents(userDistrict: 'Mysuru');
    expect(jathras.isNotEmpty, isTrue);

    final earned = eventsCtrl.checkIn(jathras.first.id, broughtFriend: true);
    expect(earned, 80);
    expect(container.read(authControllerProvider).user!.points, startPts + 90);
    expect(
      container.read(authControllerProvider).user!.passportStamps,
      startStamps + 1,
    );
  });
}
