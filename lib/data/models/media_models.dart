class ReelComment {
  const ReelComment({
    required this.id,
    required this.authorName,
    required this.text,
    required this.timeAgo,
  });

  final String id;
  final String authorName;
  final String text;
  final String timeAgo;
}

class HeritageReel {
  const HeritageReel({
    required this.id,
    required this.title,
    required this.titleKn,
    required this.titleHi,
    required this.creatorId,
    required this.creatorName,
    required this.location,
    required this.district,
    required this.category,
    required this.languageCode,
    required this.durationSeconds,
    required this.hashtags,
    required this.soundName,
    required this.likes,
    required this.views,
    required this.shares,
    required this.saves,
    this.thumbnailUrl,
    this.videoUrl,
    this.isLiked = false,
    this.isSaved = false,
    this.comments = const [],
  });

  final String id;
  final String title;
  final String titleKn;
  final String titleHi;
  final String creatorId;
  final String creatorName;
  final String location;
  final String district;
  final String category;
  final String languageCode;
  final int durationSeconds;
  final List<String> hashtags;
  final String soundName;
  final int likes;
  final int views;
  final int shares;
  final int saves;
  final String? thumbnailUrl;
  final String? videoUrl;
  final bool isLiked;
  final bool isSaved;
  final List<ReelComment> comments;

  String localizedTitle(String code) {
    switch (code) {
      case 'kn':
        return titleKn;
      case 'hi':
        return titleHi;
      default:
        return title;
    }
  }

  HeritageReel copyWith({
    int? likes,
    int? views,
    int? shares,
    int? saves,
    bool? isLiked,
    bool? isSaved,
    List<ReelComment>? comments,
  }) {
    return HeritageReel(
      id: id,
      title: title,
      titleKn: titleKn,
      titleHi: titleHi,
      creatorId: creatorId,
      creatorName: creatorName,
      location: location,
      district: district,
      category: category,
      languageCode: languageCode,
      durationSeconds: durationSeconds,
      hashtags: hashtags,
      soundName: soundName,
      likes: likes ?? this.likes,
      views: views ?? this.views,
      shares: shares ?? this.shares,
      saves: saves ?? this.saves,
      thumbnailUrl: thumbnailUrl,
      videoUrl: videoUrl,
      isLiked: isLiked ?? this.isLiked,
      isSaved: isSaved ?? this.isSaved,
      comments: comments ?? this.comments,
    );
  }
}

class HeritagePhoto {
  const HeritagePhoto({
    required this.id,
    required this.title,
    required this.story,
    required this.storyKn,
    required this.storyHi,
    required this.creatorId,
    required this.creatorName,
    required this.location,
    required this.district,
    required this.category,
    required this.likes,
    this.imageUrl,
    this.isPhotoOfDay = false,
    this.contestTheme,
    this.isLiked = false,
    this.isSaved = false,
    this.collectionName,
    this.comments = const [],
  });

  final String id;
  final String title;
  final String story;
  final String storyKn;
  final String storyHi;
  final String creatorId;
  final String creatorName;
  final String location;
  final String district;
  final String category;
  final int likes;
  final String? imageUrl;
  final bool isPhotoOfDay;
  final String? contestTheme;
  final bool isLiked;
  final bool isSaved;
  final String? collectionName;
  final List<ReelComment> comments;

  String localizedStory(String code) {
    switch (code) {
      case 'kn':
        return storyKn;
      case 'hi':
        return storyHi;
      default:
        return story;
    }
  }

  HeritagePhoto copyWith({
    int? likes,
    bool? isLiked,
    bool? isSaved,
    String? collectionName,
    List<ReelComment>? comments,
  }) {
    return HeritagePhoto(
      id: id,
      title: title,
      story: story,
      storyKn: storyKn,
      storyHi: storyHi,
      creatorId: creatorId,
      creatorName: creatorName,
      location: location,
      district: district,
      category: category,
      likes: likes ?? this.likes,
      imageUrl: imageUrl,
      isPhotoOfDay: isPhotoOfDay,
      contestTheme: contestTheme,
      isLiked: isLiked ?? this.isLiked,
      isSaved: isSaved ?? this.isSaved,
      collectionName: collectionName ?? this.collectionName,
      comments: comments ?? this.comments,
    );
  }
}
