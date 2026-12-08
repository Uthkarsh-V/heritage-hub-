import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/media_models.dart';
import '../../auth/presentation/auth_controller.dart';

class PhotosState {
  const PhotosState({
    required this.photos,
    this.activeContestTheme,
    this.collections = const ['Temples', 'Jathra Moments', 'Food Trails', 'Folk Art'],
    this.reportedIds = const {},
  });

  final List<HeritagePhoto> photos;
  final String? activeContestTheme;
  final List<String> collections;
  final Set<String> reportedIds;

  PhotosState copyWith({
    List<HeritagePhoto>? photos,
    String? activeContestTheme,
    bool clearTheme = false,
    List<String>? collections,
    Set<String>? reportedIds,
  }) {
    return PhotosState(
      photos: photos ?? this.photos,
      activeContestTheme:
          clearTheme ? null : (activeContestTheme ?? this.activeContestTheme),
      collections: collections ?? this.collections,
      reportedIds: reportedIds ?? this.reportedIds,
    );
  }

  List<HeritagePhoto> get visiblePhotos {
    return photos.where((p) {
      if (reportedIds.contains(p.id)) return false;
      if (activeContestTheme != null && p.contestTheme != activeContestTheme) {
        return false;
      }
      return true;
    }).toList();
  }
}

class PhotosController extends StateNotifier<PhotosState> {
  PhotosController(this._ref)
      : super(
          PhotosState(
            photos: _ref.read(heritageRepositoryProvider).getPhotos(),
          ),
        );

  final Ref _ref;

  void setContestTheme(String? theme) {
    if (theme == null || state.activeContestTheme == theme) {
      state = state.copyWith(clearTheme: true);
    } else {
      state = state.copyWith(activeContestTheme: theme);
    }
  }

  void toggleLike(String photoId) {
    state = state.copyWith(
      photos: state.photos.map((p) {
        if (p.id != photoId) return p;
        final next = !p.isLiked;
        return p.copyWith(isLiked: next, likes: next ? p.likes + 1 : p.likes - 1);
      }).toList(),
    );
  }

  void saveToCollection(String photoId, String collectionName) {
    final nextCollections = state.collections.contains(collectionName)
        ? state.collections
        : [...state.collections, collectionName];
    state = state.copyWith(
      collections: nextCollections,
      photos: state.photos.map((p) {
        if (p.id != photoId) return p;
        return p.copyWith(isSaved: true, collectionName: collectionName);
      }).toList(),
    );
  }

  void addComment(String photoId, String authorName, String text) {
    final clean = text.trim();
    if (clean.isEmpty) return;
    final comment = ReelComment(
      id: 'pc_${DateTime.now().millisecondsSinceEpoch}',
      authorName: authorName,
      text: clean,
      timeAgo: 'Just now',
    );
    state = state.copyWith(
      photos: state.photos.map((p) {
        if (p.id != photoId) return p;
        return p.copyWith(comments: [comment, ...p.comments]);
      }).toList(),
    );
  }

  void reportPhoto(String photoId) {
    state = state.copyWith(reportedIds: {...state.reportedIds, photoId});
  }

  HeritagePhoto uploadPhoto({
    required String title,
    required String story,
    required String location,
    required String district,
    required String category,
    String? contestTheme,
  }) {
    final user = _ref.read(authControllerProvider).user;
    final photo = HeritagePhoto(
      id: 'p_${DateTime.now().millisecondsSinceEpoch}',
      title: title.trim(),
      story: story.trim(),
      storyKn: story.trim(),
      storyHi: story.trim(),
      creatorId: user?.id ?? 'u1',
      creatorName: user?.name ?? 'Kavya Gowda',
      location: location.trim(),
      district: district,
      category: category,
      likes: 1,
      contestTheme: contestTheme,
    );
    state = state.copyWith(photos: [photo, ...state.photos]);
    _ref.read(authControllerProvider.notifier).awardPoints(10);
    return photo;
  }
}

final photosControllerProvider =
    StateNotifierProvider<PhotosController, PhotosState>((ref) {
  return PhotosController(ref);
});
