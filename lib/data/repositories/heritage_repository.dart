import '../models/cultural_models.dart';
import '../models/media_models.dart';
import '../models/user_model.dart';
import '../seed/demo_seed_data.dart';

/// Clean Architecture repository providing cultural feed data.
/// Backed by DemoSeedData locally and ready for Cloud Firestore synchronization.
class HeritageRepository {
  List<HeritageReel> getReels() => DemoSeedData.reels;

  List<HeritagePhoto> getPhotos() => DemoSeedData.photos;

  List<HeritageEvent> getEvents() => DemoSeedData.events;

  List<ArtisanShop> getShops() => DemoSeedData.shops;

  List<SquadModel> getSquads() => DemoSeedData.squads;

  List<VoucherModel> getVouchers() => DemoSeedData.vouchers;

  List<HeritageTrail> getTrails() => DemoSeedData.trails;

  List<FolkArtist> getFolkArtists() => DemoSeedData.folkArtists;

  List<AudioStory> getAudioStories() => DemoSeedData.audioStories;

  List<HeritageSpot> getHeritageSpots() => DemoSeedData.heritageSpots;

  List<AppUser> getLeaderboardUsers() {
    final list = [...DemoSeedData.users];
    list.sort((a, b) => b.points.compareTo(a.points));
    return list;
  }

  List<AppNotification> getNotifications() => DemoSeedData.notifications;
}
