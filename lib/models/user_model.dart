class UserModel {
  final String id;
  final String name;
  final String email;
  final String avatar;
  final String bio;
  final int xp;
  final int level;
  final String badge;
  final List<String> joinedClubIds;
  final List<String> completedLessonIds;
  final List<String> languages;
  final bool isAdmin;
  final DateTime joinedAt;
  final int streakDays;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.avatar,
    required this.bio,
    required this.xp,
    required this.level,
    required this.badge,
    required this.joinedClubIds,
    required this.completedLessonIds,
    required this.languages,
    required this.isAdmin,
    required this.joinedAt,
    required this.streakDays,
  });

  // XP dan darajani hisoblash
  static int xpToLevel(int xp) {
    if (xp < 100) return 1;
    if (xp < 300) return 2;
    if (xp < 600) return 3;
    if (xp < 1000) return 4;
    if (xp < 1500) return 5;
    if (xp < 2200) return 6;
    if (xp < 3000) return 7;
    if (xp < 4000) return 8;
    if (xp < 5500) return 9;
    return 10;
  }

  static String levelToBadge(int level) {
    const badges = [
      '', 'Yangi Boshlovchi 🌱',
      'Izlanuvchi 📚', 'O\'rganuvchi 🎯',
      'Faol O\'quvchi ⭐', 'Til Sevari 💫',
      'Ustoz Shogird 🏆', 'Til Ustasi 🥇',
      'Champion 🎖️', 'Grand Master 👑',
      'Til Afsonaviysi 🦁',
    ];
    return badges[level.clamp(0, 10)];
  }

  int get xpToNextLevel {
    const thresholds = [0, 100, 300, 600, 1000, 1500, 2200, 3000, 4000, 5500, 7000];
    if (level >= 10) return 0;
    return thresholds[level] - xp;
  }

  int get currentLevelXp {
    const thresholds = [0, 0, 100, 300, 600, 1000, 1500, 2200, 3000, 4000, 5500];
    return xp - thresholds[level.clamp(0, 10)];
  }

  int get levelTotalXp {
    const ranges = [100, 100, 200, 300, 400, 500, 700, 800, 1000, 1500, 1500];
    return ranges[level.clamp(0, 10)];
  }

  double get levelProgress {
    if (level >= 10) return 1.0;
    return (currentLevelXp / levelTotalXp).clamp(0.0, 1.0);
  }

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        id: json['id'],
        name: json['name'],
        email: json['email'],
        avatar: json['avatar'],
        bio: json['bio'],
        xp: json['xp'],
        level: json['level'],
        badge: json['badge'],
        joinedClubIds: List<String>.from(json['joinedClubIds']),
        completedLessonIds: List<String>.from(json['completedLessonIds']),
        languages: List<String>.from(json['languages']),
        isAdmin: json['isAdmin'] ?? false,
        joinedAt: DateTime.parse(json['joinedAt']),
        streakDays: json['streakDays'] ?? 0,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'avatar': avatar,
        'bio': bio,
        'xp': xp,
        'level': level,
        'badge': badge,
        'joinedClubIds': joinedClubIds,
        'completedLessonIds': completedLessonIds,
        'languages': languages,
        'isAdmin': isAdmin,
        'joinedAt': joinedAt.toIso8601String(),
        'streakDays': streakDays,
      };

  UserModel copyWith({
    int? xp,
    int? level,
    String? badge,
    List<String>? joinedClubIds,
    List<String>? completedLessonIds,
    int? streakDays,
    String? name,
    String? bio,
    String? avatar,
    List<String>? languages,
  }) =>
      UserModel(
        id: id,
        name: name ?? this.name,
        email: email,
        avatar: avatar ?? this.avatar,
        bio: bio ?? this.bio,
        xp: xp ?? this.xp,
        level: level ?? this.level,
        badge: badge ?? this.badge,
        joinedClubIds: joinedClubIds ?? this.joinedClubIds,
        completedLessonIds: completedLessonIds ?? this.completedLessonIds,
        languages: languages ?? this.languages,
        isAdmin: isAdmin,
        joinedAt: joinedAt,
        streakDays: streakDays ?? this.streakDays,
      );
}
