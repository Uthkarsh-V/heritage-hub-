class HeritageEvent {
  const HeritageEvent({
    required this.id,
    required this.title,
    required this.titleKn,
    required this.titleHi,
    required this.eventType,
    required this.state,
    required this.district,
    required this.town,
    required this.venue,
    required this.dateLabel,
    required this.startDate,
    required this.entryFeeInr,
    required this.organiserName,
    required this.organiserPhone,
    required this.isVerifiedOrganiser,
    required this.highlights,
    required this.goingCount,
    required this.latitude,
    required this.longitude,
    this.imageUrl,
    this.isJathra = false,
    this.isLiveNow = false,
    this.isUserGoing = false,
    this.isCheckedIn = false,
    this.isApproved = true,
    this.schedule = const ['5:30 PM Welcome & Lamps', '6:30 PM Cultural Procession', '8:00 PM Folk Performance'],
    this.liveUpdates = const ['Crowd flow smooth at main gate', 'Free drinking water & helpdesk active'],
    this.ticketsBooked = 0,
  });

  final String id;
  final String title;
  final String titleKn;
  final String titleHi;
  final String eventType;
  final String state;
  final String district;
  final String town;
  final String venue;
  final String dateLabel;
  final DateTime startDate;
  final int entryFeeInr;
  final String organiserName;
  final String organiserPhone;
  final bool isVerifiedOrganiser;
  final List<String> highlights;
  final int goingCount;
  final double latitude;
  final double longitude;
  final String? imageUrl;
  final bool isJathra;
  final bool isLiveNow;
  final bool isUserGoing;
  final bool isCheckedIn;
  final bool isApproved;
  final List<String> schedule;
  final List<String> liveUpdates;
  final int ticketsBooked;

  bool get isFree => entryFeeInr == 0;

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

  HeritageEvent copyWith({
    int? goingCount,
    bool? isUserGoing,
    bool? isCheckedIn,
    bool? isApproved,
    int? ticketsBooked,
    List<String>? liveUpdates,
  }) {
    return HeritageEvent(
      id: id,
      title: title,
      titleKn: titleKn,
      titleHi: titleHi,
      eventType: eventType,
      state: state,
      district: district,
      town: town,
      venue: venue,
      dateLabel: dateLabel,
      startDate: startDate,
      entryFeeInr: entryFeeInr,
      organiserName: organiserName,
      organiserPhone: organiserPhone,
      isVerifiedOrganiser: isVerifiedOrganiser,
      highlights: highlights,
      goingCount: goingCount ?? this.goingCount,
      latitude: latitude,
      longitude: longitude,
      imageUrl: imageUrl,
      isJathra: isJathra,
      isLiveNow: isLiveNow,
      isUserGoing: isUserGoing ?? this.isUserGoing,
      isCheckedIn: isCheckedIn ?? this.isCheckedIn,
      isApproved: isApproved ?? this.isApproved,
      schedule: schedule,
      liveUpdates: liveUpdates ?? this.liveUpdates,
      ticketsBooked: ticketsBooked ?? this.ticketsBooked,
    );
  }
}

class ShopProduct {
  const ShopProduct({
    required this.id,
    required this.name,
    required this.priceInr,
    required this.stock,
    required this.description,
  });

  final String id;
  final String name;
  final int priceInr;
  final int stock;
  final String description;

  ShopProduct copyWith({int? stock}) {
    return ShopProduct(
      id: id,
      name: name,
      priceInr: priceInr,
      stock: stock ?? this.stock,
      description: description,
    );
  }
}

class ArtisanShop {
  const ArtisanShop({
    required this.id,
    required this.name,
    required this.category,
    required this.district,
    required this.address,
    required this.rating,
    required this.distanceKm,
    required this.timings,
    required this.priceRange,
    required this.specialties,
    required this.acceptsVoucher,
    required this.isOpenNow,
    required this.latitude,
    required this.longitude,
    this.phone = '+91 98450 11223',
    this.imageUrl,
    this.products = const [],
    this.minPriceInr = 250,
  });

  final String id;
  final String name;
  final String category; // Art, Food, Textile, Souvenir
  final String district;
  final String address;
  final double rating;
  final double distanceKm;
  final String timings;
  final String priceRange;
  final List<String> specialties;
  final bool acceptsVoucher;
  final bool isOpenNow;
  final double latitude;
  final double longitude;
  final String phone;
  final String? imageUrl;
  final List<ShopProduct> products;
  final int minPriceInr;

  ArtisanShop copyWith({List<ShopProduct>? products}) {
    return ArtisanShop(
      id: id,
      name: name,
      category: category,
      district: district,
      address: address,
      rating: rating,
      distanceKm: distanceKm,
      timings: timings,
      priceRange: priceRange,
      specialties: specialties,
      acceptsVoucher: acceptsVoucher,
      isOpenNow: isOpenNow,
      latitude: latitude,
      longitude: longitude,
      phone: phone,
      imageUrl: imageUrl,
      products: products ?? this.products,
      minPriceInr: minPriceInr,
    );
  }
}

class VoucherModel {
  const VoucherModel({
    required this.id,
    required this.title,
    required this.partnerShop,
    required this.discountLabel,
    required this.expiryDate,
    required this.qrCode,
    this.isRedeemed = false,
  });

  final String id;
  final String title;
  final String partnerShop;
  final String discountLabel;
  final String expiryDate;
  final String qrCode;
  final bool isRedeemed;

  VoucherModel copyWith({bool? isRedeemed}) {
    return VoucherModel(
      id: id,
      title: title,
      partnerShop: partnerShop,
      discountLabel: discountLabel,
      expiryDate: expiryDate,
      qrCode: qrCode,
      isRedeemed: isRedeemed ?? this.isRedeemed,
    );
  }
}

class SquadMessage {
  const SquadMessage({
    required this.id,
    required this.senderName,
    required this.text,
    required this.timeAgo,
  });

  final String id;
  final String senderName;
  final String text;
  final String timeAgo;
}

class SquadModel {
  const SquadModel({
    required this.id,
    required this.name,
    required this.district,
    required this.memberIds,
    required this.challengeTitle,
    required this.challengeProgress,
    required this.challengeTarget,
    required this.points,
    this.sharedEventIds = const [],
    this.messages = const [],
  });

  final String id;
  final String name;
  final String district;
  final List<String> memberIds;
  final String challengeTitle;
  final int challengeProgress;
  final int challengeTarget;
  final int points;
  final List<String> sharedEventIds;
  final List<SquadMessage> messages;

  SquadModel copyWith({
    List<String>? memberIds,
    int? challengeProgress,
    int? points,
    List<String>? sharedEventIds,
    List<SquadMessage>? messages,
  }) {
    return SquadModel(
      id: id,
      name: name,
      district: district,
      memberIds: memberIds ?? this.memberIds,
      challengeTitle: challengeTitle,
      challengeProgress: challengeProgress ?? this.challengeProgress,
      challengeTarget: challengeTarget ?? this.challengeTarget,
      points: points ?? this.points,
      sharedEventIds: sharedEventIds ?? this.sharedEventIds,
      messages: messages ?? this.messages,
    );
  }
}

class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.titleKn,
    required this.titleHi,
    required this.body,
    required this.timeAgo,
    required this.category,
    this.isRead = false,
  });

  final String id;
  final String title;
  final String titleKn;
  final String titleHi;
  final String body;
  final String timeAgo;
  final String category;
  final bool isRead;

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
}

class HeritageTrail {
  const HeritageTrail({
    required this.id,
    required this.title,
    required this.district,
    required this.durationLabel,
    required this.distanceKm,
    required this.stops,
    required this.storySummary,
  });

  final String id;
  final String title;
  final String district;
  final String durationLabel;
  final double distanceKm;
  final List<String> stops;
  final String storySummary;
}

class FolkArtist {
  const FolkArtist({
    required this.id,
    required this.name,
    required this.artForm,
    required this.district,
    required this.bio,
    required this.bookingFeeInr,
    required this.craftItem,
    required this.craftPriceInr,
  });

  final String id;
  final String name;
  final String artForm;
  final String district;
  final String bio;
  final int bookingFeeInr;
  final String craftItem;
  final int craftPriceInr;
}

class AudioStory {
  const AudioStory({
    required this.id,
    required this.title,
    required this.titleKn,
    required this.place,
    required this.durationLabel,
    required this.transcript,
  });

  final String id;
  final String title;
  final String titleKn;
  final String place;
  final String durationLabel;
  final String transcript;
}

class HeritageSpot {
  const HeritageSpot({
    required this.id,
    required this.name,
    required this.type,
    required this.district,
    required this.timings,
    required this.entryFee,
    required this.rating,
    required this.arYearLabel,
    required this.arStory,
  });

  final String id;
  final String name;
  final String type;
  final String district;
  final String timings;
  final String entryFee;
  final double rating;
  final String arYearLabel;
  final String arStory;
}
