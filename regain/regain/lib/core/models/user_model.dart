class UserModel {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String city;
  final String? avatarUrl;
  final int points;
  final int level;
  final String levelTitle;
  final int tier;
  final int itemsRecycled;
  final int dropOffs;
  final int streakDays;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.phone = '',
    this.city = '',
    this.avatarUrl,
    this.points = 0,
    this.level = 1,
    this.levelTitle = '',
    this.tier = 1,
    this.itemsRecycled = 0,
    this.dropOffs = 0,
    this.streakDays = 0,
  });

  UserModel copyWith({
    String? name,
    String? email,
    String? phone,
    String? city,
    String? avatarUrl,
    int? points,
    int? level,
    String? levelTitle,
    int? tier,
    int? itemsRecycled,
    int? dropOffs,
    int? streakDays,
  }) {
    return UserModel(
      id: id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      city: city ?? this.city,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      points: points ?? this.points,
      level: level ?? this.level,
      levelTitle: levelTitle ?? this.levelTitle,
      tier: tier ?? this.tier,
      itemsRecycled: itemsRecycled ?? this.itemsRecycled,
      dropOffs: dropOffs ?? this.dropOffs,
      streakDays: streakDays ?? this.streakDays,
    );
  }
}
