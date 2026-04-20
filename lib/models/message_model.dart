class MessageModel {
  final String id;
  final String clubId;
  final String userId;
  final String userName;
  final String userAvatar;
  final String text;
  final DateTime sentAt;
  final bool isMe;

  const MessageModel({
    required this.id,
    required this.clubId,
    required this.userId,
    required this.userName,
    required this.userAvatar,
    required this.text,
    required this.sentAt,
    required this.isMe,
  });

  factory MessageModel.fromJson(Map<String, dynamic> json, String myUserId) =>
      MessageModel(
        id: json['id'],
        clubId: json['clubId'],
        userId: json['userId'],
        userName: json['userName'],
        userAvatar: json['userAvatar'],
        text: json['text'],
        sentAt: DateTime.parse(json['sentAt']),
        isMe: json['userId'] == myUserId,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'clubId': clubId,
        'userId': userId,
        'userName': userName,
        'userAvatar': userAvatar,
        'text': text,
        'sentAt': sentAt.toIso8601String(),
      };

  String get timeString {
    final now = DateTime.now();
    final diff = now.difference(sentAt);
    if (diff.inMinutes < 1) return 'Hozir';
    if (diff.inMinutes < 60) return '${diff.inMinutes}d oldin';
    if (diff.inHours < 24) return '${diff.inHours}s oldin';
    return '${sentAt.day}/${sentAt.month}';
  }
}
