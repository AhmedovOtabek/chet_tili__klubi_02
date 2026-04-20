// lib/models/language_model.dart

class LanguageModel {
  final String id;
  final String name;
  final String flag;
  final String nativeName;
  final int learnerCount;

  const LanguageModel({
    required this.id,
    required this.name,
    required this.flag,
    required this.nativeName,
    required this.learnerCount,
  });

  factory LanguageModel.fromJson(Map<String, dynamic> json) => LanguageModel(
        id: json['id'],
        name: json['name'],
        flag: json['flag'],
        nativeName: json['nativeName'],
        learnerCount: json['learnerCount'],
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'flag': flag,
        'nativeName': nativeName,
        'learnerCount': learnerCount,
      };
}
