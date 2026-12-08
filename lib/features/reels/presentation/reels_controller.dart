import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/media_models.dart';
import '../../auth/presentation/auth_controller.dart';

enum ReelFeedType { forYou, following, nearby }

class ReelsState {
  const ReelsState({
    required this.reels,
    this.feedType = ReelFeedType.forYou,
    this.followedCreatorIds = const {'u1', 'u2', 'u5'},
    this.activeHashtag,
    this.activeSound,
    this.activeCategory,
    this.reportedReelIds = const {},
  });

  final List<HeritageReel> reels;
  final ReelFeedType feedType;
  final Set<String> followedCreatorIds;
  final String? activeHashtag;
  final String? activeSound;
  final String? activeCategory;
  final Set<String> reportedReelIds;

  ReelsState copyWith({
    List<HeritageReel>? reels,
    ReelFeedType? feedType,
    Set<String>? followedCreatorIds,
    String? activeHashtag,
    bool clearHashtag = false,
    String? activeSound,
    bool clearSound = false,
    String? activeCategory,
    bool clearCategory = false,
    Set<String>? reportedReelIds,
  }) {
    return ReelsState(
      reels: reels ?? this.reels,
      feedType: feedType ?? this.feedType,
      followedCreatorIds: followedCreatorIds ?? this.followedCreatorIds,
      activeHashtag: clearHashtag ? null : (activeHashtag ?? this.activeHashtag),
      activeSound: clearSound ? null : (activeSound ?? this.activeSound),
      activeCategory: clearCategory ? null : (activeCategory ?? this.activeCategory),
      reportedReelIds: reportedReelIds ?? this.reportedReelIds,
    );
  }

  List<String> get trendingHashtags {
    final counts = <String, int>{};
    for (final r in reels) {
      for (final h in r.hashtags) {
        counts[h] = (counts[h] ?? 0) + r.views;
      }
    }
    final list = counts.keys.toList()
      ..sort((a, b) => (counts[b] ?? 0).compareTo(counts[a] ?? 0));
    return list;
  }

  List<String> get trendingSounds {
    final counts = <String, int>{};
    for (final r in reels) {
      counts[r.soundName] = (counts[r.soundName] ?? 0) + r.likes;
    }
    final list = counts.keys.toList()
      ..sort((a, b) => (counts[b] ?? 0).compareTo(counts[a] ?? 0));
    return list;
  }

  List<HeritageReel> visibleReels({
    required String district,
    required List<String> userInterests,
  }) {
    var list = reels.where((r) => !reportedReelIds.contains(r.id)).toList();

    if (activeHashtag != null) {
      list = list.where((r) => r.hashtags.contains(activeHashtag)).toList();
    }
    if (activeSound != null) {
      list = list.where((r) => r.soundName == activeSound).toList();
    }
    if (activeCategory != null) {
      list = list.where((r) => r.category == activeCategory).toList();
    }

    switch (feedType) {
      case ReelFeedType.following:
        return list
            .where((r) => followedCreatorIds.contains(r.creatorId))
            .toList();
      case ReelFeedType.nearby:
        final exact = list.where((r) => r.district == district).toList();
        return exact.isNotEmpty ? exact : list;
      case ReelFeedType.forYou:
        list.sort((a, b) {
          final scoreA = _recommendScore(a, district, userInterests);
          final scoreB = _recommendScore(b, district, userInterests);
          return scoreB.compareTo(scoreA);
        });
        return list;
    }
  }

  int _recommendScore(
    HeritageReel reel,
    String district,
    List<String> interests,
  ) {
    var score = reel.likes + (reel.saves * 2) + (reel.views ~/ 100);
    if (reel.district == district) score += 1200;
    for (final interest in interests) {
      if (interest.toLowerCase().contains(reel.category.toLowerCase())) {
        score += 900;
      }
    }
    return score;
  }
}

class ReelsController extends StateNotifier<ReelsState> {
  ReelsController(this._ref)
      : super(
          ReelsState(
            reels: _ref.read(heritageRepositoryProvider).getReels(),
          ),
        );

  final Ref _ref;

  void setFeedType(ReelFeedType type) {
    state = state.copyWith(feedType: type);
  }

  void toggleHashtagFilter(String? tag) {
    if (tag == null || state.activeHashtag == tag) {
      state = state.copyWith(clearHashtag: true);
    } else {
      state = state.copyWith(activeHashtag: tag, clearSound: true);
    }
  }

  void toggleSoundFilter(String? sound) {
    if (sound == null || state.activeSound == sound) {
      state = state.copyWith(clearSound: true);
    } else {
      state = state.copyWith(activeSound: sound, clearHashtag: true);
    }
  }

  void clearFilters() {
    state = state.copyWith(
      clearHashtag: true,
      clearSound: true,
      clearCategory: true,
    );
  }

  void toggleLike(String reelId) {
    state = state.copyWith(
      reels: state.reels.map((r) {
        if (r.id != reelId) return r;
        final nextLiked = !r.isLiked;
        return r.copyWith(
          isLiked: nextLiked,
          likes: nextLiked ? r.likes + 1 : r.likes - 1,
        );
      }).toList(),
    );
  }

  void toggleSave(String reelId) {
    state = state.copyWith(
      reels: state.reels.map((r) {
        if (r.id != reelId) return r;
        final nextSaved = !r.isSaved;
        return r.copyWith(
          isSaved: nextSaved,
          saves: nextSaved ? r.saves + 1 : r.saves - 1,
        );
      }).toList(),
    );
  }

  void incrementShare(String reelId) {
    state = state.copyWith(
      reels: state.reels.map((r) {
        if (r.id != reelId) return r;
        return r.copyWith(shares: r.shares + 1);
      }).toList(),
    );
  }

  void addComment(String reelId, String authorName, String text) {
    final clean = text.trim();
    if (clean.isEmpty) return;

    final comment = ReelComment(
      id: 'c_${DateTime.now().millisecondsSinceEpoch}',
      authorName: authorName,
      text: clean,
      timeAgo: 'Just now',
    );
    state = state.copyWith(
      reels: state.reels.map((r) {
        if (r.id != reelId) return r;
        return r.copyWith(comments: [comment, ...r.comments]);
      }).toList(),
    );
  }

  void toggleFollow(String creatorId) {
    final next = {...state.followedCreatorIds};
    if (next.contains(creatorId)) {
      next.remove(creatorId);
    } else {
      next.add(creatorId);
    }
    state = state.copyWith(followedCreatorIds: next);
  }

  void reportReel(String reelId) {
    final next = {...state.reportedReelIds, reelId};
    state = state.copyWith(reportedReelIds: next);
  }

  HeritageReel uploadReel({
    required String title,
    required String location,
    required String district,
    required String category,
    required String languageCode,
    required int durationSeconds,
    required List<String> hashtags,
    required String soundName,
  }) {
    final user = _ref.read(authControllerProvider).user;
    final clampedDuration = durationSeconds.clamp(15, 90);
    final newReel = HeritageReel(
      id: 'r_${DateTime.now().millisecondsSinceEpoch}',
      title: title.trim(),
      titleKn: title.trim(),
      titleHi: title.trim(),
      creatorId: user?.id ?? 'u1',
      creatorName: user?.name ?? 'Kavya Gowda',
      location: location.trim(),
      district: district,
      category: category,
      languageCode: languageCode,
      durationSeconds: clampedDuration,
      hashtags: hashtags.isEmpty ? const ['#MyJathra'] : hashtags,
      soundName: soundName,
      likes: 1,
      views: 1,
      shares: 0,
      saves: 0,
    );

    state = state.copyWith(
      reels: [newReel, ...state.reels],
      feedType: ReelFeedType.forYou,
      clearHashtag: true,
      clearSound: true,
      clearCategory: true,
    );
    _ref.read(authControllerProvider.notifier).awardPoints(10);
    return newReel;
  }
}

final reelsControllerProvider =
    StateNotifierProvider<ReelsController, ReelsState>((ref) {
  return ReelsController(ref);
});
