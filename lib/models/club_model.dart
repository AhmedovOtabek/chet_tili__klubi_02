class ClubModel {
  final String id;
  final String name;
  final String language;
  final String languageFlag;
  final String level;
  final String description;
  final String schedule;
  final int memberCount;
  final int maxMembers;
  final String hostName;
  final String hostAvatar;
  final bool isOnline;
  final String nextSession;
  final List<String> tags;
  final List<String> memberIds;

  const ClubModel({
    required this.id,
    required this.name,
    required this.language,
    required this.languageFlag,
    required this.level,
    required this.description,
    required this.schedule,
    required this.memberCount,
    required this.maxMembers,
    required this.hostName,
    required this.hostAvatar,
    required this.isOnline,
    required this.nextSession,
    required this.tags,
    required this.memberIds,
  });

  factory ClubModel.fromJson(Map<String, dynamic> json) => ClubModel(
        id: json['id'],
        name: json['name'],
        language: json['language'],
        languageFlag: json['languageFlag'],
        level: json['level'],
        description: json['description'],
        schedule: json['schedule'],
        memberCount: json['memberCount'],
        maxMembers: json['maxMembers'],
        hostName: json['hostName'],
        hostAvatar: json['hostAvatar'],
        isOnline: json['isOnline'],
        nextSession: json['nextSession'],
        tags: List<String>.from(json['tags']),
        memberIds: List<String>.from(json['memberIds']),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'language': language,
        'languageFlag': languageFlag,
        'level': level,
        'description': description,
        'schedule': schedule,
        'memberCount': memberCount,
        'maxMembers': maxMembers,
        'hostName': hostName,
        'hostAvatar': hostAvatar,
        'isOnline': isOnline,
        'nextSession': nextSession,
        'tags': tags,
        'memberIds': memberIds,
      };

  double get fillPercent => memberCount / maxMembers;
}
