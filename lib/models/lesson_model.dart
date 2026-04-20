class LessonModel {
  final String id;
  final String title;
  final String language;
  final String languageFlag;
  final String level;
  final String description;
  final String youtubeId;
  final String thumbnailUrl;
  final int durationMin;
  final String teacherName;
  final String teacherAvatar;
  final int viewCount;
  final double rating;
  final List<String> topics;
  final bool isFree;
  final String category;

  const LessonModel({
    required this.id,
    required this.title,
    required this.language,
    required this.languageFlag,
    required this.level,
    required this.description,
    required this.youtubeId,
    required this.thumbnailUrl,
    required this.durationMin,
    required this.teacherName,
    required this.teacherAvatar,
    required this.viewCount,
    required this.rating,
    required this.topics,
    required this.isFree,
    required this.category,
  });

  factory LessonModel.fromJson(Map<String, dynamic> json) => LessonModel(
        id: json['id'],
        title: json['title'],
        language: json['language'],
        languageFlag: json['languageFlag'],
        level: json['level'],
        description: json['description'],
        youtubeId: json['youtubeId'],
        thumbnailUrl: json['thumbnailUrl'],
        durationMin: json['durationMin'],
        teacherName: json['teacherName'],
        teacherAvatar: json['teacherAvatar'],
        viewCount: json['viewCount'],
        rating: (json['rating'] as num).toDouble(),
        topics: List<String>.from(json['topics']),
        isFree: json['isFree'],
        category: json['category'],
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'language': language,
        'languageFlag': languageFlag,
        'level': level,
        'description': description,
        'youtubeId': youtubeId,
        'thumbnailUrl': thumbnailUrl,
        'durationMin': durationMin,
        'teacherName': teacherName,
        'teacherAvatar': teacherAvatar,
        'viewCount': viewCount,
        'rating': rating,
        'topics': topics,
        'isFree': isFree,
        'category': category,
      };

  String get durationText => durationMin < 60
      ? '$durationMin daq'
      : '${durationMin ~/ 60}s ${durationMin % 60}daq';

  String get youtubeThumbnail =>
      thumbnailUrl.isNotEmpty
          ? thumbnailUrl
          : 'https://img.youtube.com/vi/$youtubeId/maxresdefault.jpg';
}
