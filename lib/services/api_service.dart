import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/club_model.dart';
import '../models/lesson_model.dart';
import '../models/user_model.dart';
import '../models/message_model.dart';
import 'app_data.dart';

class ApiService {
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://127.0.0.1:8080/v1',
  );
  static const Duration timeout = Duration(seconds: 10);

  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  final http.Client _client = http.Client();

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };

  // =====================
  // HELPER — web-safe catch (no dart:io, no dart:async TimeoutException)
  // =====================
  Future<Map<String, dynamic>?> _get(String endpoint) async {
    try {
      final response = await _client
          .get(Uri.parse('$baseUrl$endpoint'), headers: _headers)
          .timeout(timeout);
      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
      return null;
    } catch (_) {
      return null; // Offline or timeout fallback
    }
  }

  Future<Map<String, dynamic>?> _post(
      String endpoint, Map<String, dynamic> body) async {
    try {
      final response = await _client
          .post(Uri.parse('$baseUrl$endpoint'),
              headers: _headers, body: json.encode(body))
          .timeout(timeout);
      if (response.statusCode == 200 || response.statusCode == 201) {
        return json.decode(response.body);
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<bool> _delete(String endpoint) async {
    try {
      final response = await _client
          .delete(Uri.parse('$baseUrl$endpoint'), headers: _headers)
          .timeout(timeout);
      return response.statusCode == 200 || response.statusCode == 204;
    } catch (_) {
      return false;
    }
  }

  Future<bool> _put(String endpoint, Map<String, dynamic> body) async {
    try {
      final response = await _client
          .put(Uri.parse('$baseUrl$endpoint'),
              headers: _headers, body: json.encode(body))
          .timeout(timeout);
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  // =====================
  // CLUBS
  // =====================
  Future<List<ClubModel>> getClubs() async {
    final data = await _get('/clubs');
    if (data != null && data['clubs'] != null) {
      return (data['clubs'] as List)
          .map((c) => ClubModel.fromJson(c))
          .toList();
    }
    return AppData.clubs;
  }

  Future<ClubModel?> getClub(String clubId) async {
    final data = await _get('/clubs/$clubId');
    if (data != null) return ClubModel.fromJson(data);
    return AppData.clubs.firstWhere(
      (c) => c.id == clubId,
      orElse: () => AppData.clubs.first,
    );
  }

  Future<bool> joinClub(String clubId, String userId) async {
    final result = await _post('/clubs/$clubId/join', {'userId': userId});
    return result != null;
  }

  Future<bool> leaveClub(String clubId, String userId) async {
    final result = await _post('/clubs/$clubId/leave', {'userId': userId});
    return result != null;
  }

  Future<ClubModel?> createClub(Map<String, dynamic> clubData) async {
    final data = await _post('/clubs', clubData);
    if (data != null) return ClubModel.fromJson(data);
    return null;
  }

  Future<bool> updateClub(String clubId, Map<String, dynamic> data) async {
    return await _put('/clubs/$clubId', data);
  }

  Future<bool> deleteClub(String clubId) async {
    return await _delete('/clubs/$clubId');
  }

  // =====================
  // LESSONS
  // =====================
  Future<List<LessonModel>> getLessons() async {
    final data = await _get('/lessons');
    if (data != null && data['lessons'] != null) {
      return (data['lessons'] as List)
          .map((l) => LessonModel.fromJson(l))
          .toList();
    }
    return AppData.lessons;
  }

  Future<LessonModel?> getLesson(String lessonId) async {
    final data = await _get('/lessons/$lessonId');
    if (data != null) return LessonModel.fromJson(data);
    return AppData.lessons.firstWhere(
      (l) => l.id == lessonId,
      orElse: () => AppData.lessons.first,
    );
  }

  Future<LessonModel?> createLesson(Map<String, dynamic> lessonData) async {
    final data = await _post('/lessons', lessonData);
    if (data != null) return LessonModel.fromJson(data);
    return null;
  }

  Future<bool> updateLesson(String lessonId, Map<String, dynamic> data) async {
    return await _put('/lessons/$lessonId', data);
  }

  Future<bool> deleteLesson(String lessonId) async {
    return await _delete('/lessons/$lessonId');
  }

  // =====================
  // MESSAGES
  // =====================
  Future<List<MessageModel>> getMessages(
      String clubId, String myUserId) async {
    final data = await _get('/clubs/$clubId/messages');
    if (data != null && data['messages'] != null) {
      return (data['messages'] as List)
          .map((m) => MessageModel.fromJson(m, myUserId))
          .toList();
    }
    return AppData.getClubMessages(clubId, myUserId);
  }

  Future<MessageModel?> sendMessage(
      String clubId, Map<String, dynamic> msgData, String myUserId) async {
    final data = await _post('/clubs/$clubId/messages', msgData);
    if (data != null) return MessageModel.fromJson(data, myUserId);
    return null;
  }

  // =====================
  // USER
  // =====================
  Future<UserModel?> getUser(String userId) async {
    final data = await _get('/users/$userId');
    if (data != null) return UserModel.fromJson(data);
    return AppData.fakeUser;
  }

  Future<bool> updateUser(String userId, Map<String, dynamic> data) async {
    return await _put('/users/$userId', data);
  }

  Future<bool> addXp(String userId, int xp) async {
    final result = await _post('/users/$userId/xp', {'xp': xp});
    return result != null;
  }

  // =====================
  // ADMIN
  // =====================
  Future<List<UserModel>> getAllUsers() async {
    final data = await _get('/admin/users');
    if (data != null && data['users'] != null) {
      return (data['users'] as List)
          .map((u) => UserModel.fromJson(u))
          .toList();
    }
    return [AppData.fakeAdmin, AppData.fakeUser];
  }

  Future<Map<String, dynamic>> getStats() async {
    final data = await _get('/admin/stats');
    return data ??
        {
          'totalUsers': 1560,
          'activeToday': 234,
          'totalClubs': AppData.clubs.length,
          'totalLessons': AppData.lessons.length,
          'totalXpAwarded': 145230,
          'newUsersThisWeek': 48,
        };
  }
}
