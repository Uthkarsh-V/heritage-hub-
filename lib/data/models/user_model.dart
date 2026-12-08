class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.handle,
    this.email,
    this.phone,
    this.avatarUrl,
    required this.state,
    required this.district,
    required this.languageCode,
    required this.interests,
    this.points = 0,
    this.badges = const [],
    this.passportStamps = 0,
    this.friendIds = const [],
    this.squadIds = const [],
    this.isVerifiedCreator = false,
  });

  final String id;
  final String name;
  final String handle;
  final String? email;
  final String? phone;
  final String? avatarUrl;
  final String state;
  final String district;
  final String languageCode;
  final List<String> interests;
  final int points;
  final List<String> badges;
  final int passportStamps;
  final List<String> friendIds;
  final List<String> squadIds;
  final bool isVerifiedCreator;

  AppUser copyWith({
    String? name,
    String? handle,
    String? email,
    String? phone,
    String? avatarUrl,
    String? state,
    String? district,
    String? languageCode,
    List<String>? interests,
    int? points,
    List<String>? badges,
    int? passportStamps,
    List<String>? friendIds,
    List<String>? squadIds,
    bool? isVerifiedCreator,
  }) {
    return AppUser(
      id: id,
      name: name ?? this.name,
      handle: handle ?? this.handle,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      state: state ?? this.state,
      district: district ?? this.district,
      languageCode: languageCode ?? this.languageCode,
      interests: interests ?? this.interests,
      points: points ?? this.points,
      badges: badges ?? this.badges,
      passportStamps: passportStamps ?? this.passportStamps,
      friendIds: friendIds ?? this.friendIds,
      squadIds: squadIds ?? this.squadIds,
      isVerifiedCreator: isVerifiedCreator ?? this.isVerifiedCreator,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'handle': handle,
        'email': email,
        'phone': phone,
        'avatarUrl': avatarUrl,
        'state': state,
        'district': district,
        'languageCode': languageCode,
        'interests': interests,
        'points': points,
        'badges': badges,
        'passportStamps': passportStamps,
        'friendIds': friendIds,
        'squadIds': squadIds,
        'isVerifiedCreator': isVerifiedCreator,
      };
}
