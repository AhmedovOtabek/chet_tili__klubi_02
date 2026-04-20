import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../models/club_model.dart';
import '../models/lesson_model.dart';
import '../models/message_model.dart';
import '../services/api_service.dart';
import '../services/app_data.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppProvider extends ChangeNotifier with WidgetsBindingObserver {
  final ApiService _api = ApiService();

  // =====================
  // STATE
  // =====================
  UserModel _currentUser = AppData.fakeUser;
  List<ClubModel> _clubs = [];
  List<LessonModel> _lessons = [];
  Map<String, List<MessageModel>> _messages = {};
  List<UserModel> _allUsers = [];
  Map<String, dynamic> _adminStats = {};
  SharedPreferences? _prefs;

  bool _isLoading = true;
  bool _isAdmin = false;
  bool _hasCompletedOnboarding = false;
  String _selectedLanguageFilter = 'Barchasi';
  String _selectedLevelFilter = 'Barchasi';
  String _searchQuery = '';

  // =====================
  // GETTERS
  // =====================
  UserModel get currentUser => _currentUser;
  List<ClubModel> get clubs => _clubs;
  List<LessonModel> get lessons => _lessons;
  List<UserModel> get allUsers => _allUsers;
  Map<String, dynamic> get adminStats => _adminStats;
  bool get isLoading => _isLoading;
  bool get isAdmin => _isAdmin;
  bool get hasCompletedOnboarding => _hasCompletedOnboarding;
  String get selectedLanguageFilter => _selectedLanguageFilter;
  String get selectedLevelFilter => _selectedLevelFilter;
  String get searchQuery => _searchQuery;

  List<ClubModel> get filteredClubs {
    return _clubs.where((club) {
      final matchLang = _selectedLanguageFilter == 'Barchasi' ||
          club.language == _selectedLanguageFilter;
      final matchLevel = _selectedLevelFilter == 'Barchasi' ||
          club.level == _selectedLevelFilter;
      final matchSearch = _searchQuery.isEmpty ||
          club.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          club.description.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchLang && matchLevel && matchSearch;
    }).toList();
  }

  List<LessonModel> get filteredLessons {
    return _lessons.where((lesson) {
      final matchLang = _selectedLanguageFilter == 'Barchasi' ||
          lesson.language == _selectedLanguageFilter;
      final matchLevel = _selectedLevelFilter == 'Barchasi' ||
          lesson.level == _selectedLevelFilter;
      final matchSearch = _searchQuery.isEmpty ||
          lesson.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          lesson.teacherName.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchLang && matchLevel && matchSearch;
    }).toList();
  }

  List<ClubModel> get myClubs =>
      _clubs.where((c) => _currentUser.joinedClubIds.contains(c.id)).toList();

  List<LessonModel> get completedLessons => _lessons
      .where((l) => _currentUser.completedLessonIds.contains(l.id))
      .toList();

  // =====================
  // INIT
  // =====================
  Future<void> init({bool asAdmin = false}) async {
    _isLoading = true;
    notifyListeners();
    WidgetsBinding.instance.addObserver(this);

    _prefs = await SharedPreferences.getInstance();
    final savedName = _prefs?.getString('user_name')?.trim();
    _hasCompletedOnboarding = savedName != null && savedName.isNotEmpty;

    _currentUser = asAdmin
        ? AppData.fakeAdmin
        : _buildUserProfile(savedName);
    _isAdmin = asAdmin || _currentUser.isAdmin;

    await Future.wait([_loadClubs(), _loadLessons()]);
    await _syncCurrentUserFromBackend();
    await _loadAdminData();

    _isLoading = false;
    notifyListeners();
  }

  UserModel _buildUserProfile(String? name) {
    final displayName = (name == null || name.isEmpty)
        ? AppData.fakeUser.name
        : name;
    return AppData.fakeUser.copyWith(
      name: displayName,
      avatar: _avatarUrlForName(displayName),
    );
  }

  String _avatarUrlForName(String name) {
    final encoded = Uri.encodeComponent(name);
    return 'https://ui-avatars.com/api/?name=$encoded&background=7C3AED&color=fff&size=128';
  }

  Future<void> _loadClubs() async {
    _clubs = await _api.getClubs();
  }

  Future<void> _loadLessons() async {
    _lessons = await _api.getLessons();
  }

  Future<void> _loadAdminData() async {
    _allUsers = await _api.getAllUsers();
    _adminStats = await _api.getStats();
  }

  Future<void> _syncCurrentUserFromBackend() async {
    final backendUser = await _api.getUser(_currentUser.id);
    if (backendUser == null) return;

    _currentUser = backendUser.copyWith(
      name: _currentUser.name,
      avatar: _currentUser.avatar,
    );
  }

  Future<void> _saveCurrentUserToBackend() async {
    await _api.updateUser(_currentUser.id, _currentUser.toJson());
  }

  Future<void> refreshData() async {
    await Future.wait([
      _loadClubs(),
      _loadLessons(),
      _loadAdminData(),
      _syncCurrentUserFromBackend(),
    ]);
    notifyListeners();
  }

  // =====================
  // FILTERS & SEARCH
  // =====================
  void setLanguageFilter(String lang) {
    _selectedLanguageFilter = lang;
    notifyListeners();
  }

  void setLevelFilter(String level) {
    _selectedLevelFilter = level;
    notifyListeners();
  }

  void setSearchQuery(String q) {
    _searchQuery = q;
    notifyListeners();
  }

  void clearFilters() {
    _selectedLanguageFilter = 'Barchasi';
    _selectedLevelFilter = 'Barchasi';
    _searchQuery = '';
    notifyListeners();
  }

  // =====================
  // CLUB ACTIONS
  // =====================
  Future<bool> joinClub(String clubId) async {
    if (_currentUser.joinedClubIds.contains(clubId)) return false;

    final success = await _api.joinClub(clubId, _currentUser.id);
    if (!success) return false;

    // XP qo'shish: klub qo'shilganda +20 XP
    await _addXp(20, 'Klub qo\'shildi +20 XP');
    await refreshData();
    return true;
  }

  Future<bool> leaveClub(String clubId) async {
    if (!_currentUser.joinedClubIds.contains(clubId)) return false;

    final success = await _api.leaveClub(clubId, _currentUser.id);
    if (!success) return false;

    await refreshData();
    return true;
  }

  void _updateClubMemberCount(String clubId, int delta) {
    _clubs = _clubs.map((c) {
      if (c.id == clubId) {
        // ClubModel immutable, shuning uchun qayta yaratamiz
        return ClubModel(
          id: c.id, name: c.name, language: c.language,
          languageFlag: c.languageFlag, level: c.level,
          description: c.description, schedule: c.schedule,
          memberCount: c.memberCount + delta, maxMembers: c.maxMembers,
          hostName: c.hostName, hostAvatar: c.hostAvatar,
          isOnline: c.isOnline, nextSession: c.nextSession,
          tags: c.tags, memberIds: c.memberIds,
        );
      }
      return c;
    }).toList();
  }

  // =====================
  // LESSON ACTIONS
  // =====================
  Future<void> completeLesson(String lessonId) async {
    if (_currentUser.completedLessonIds.contains(lessonId)) return;

    final updatedIds = [..._currentUser.completedLessonIds, lessonId];
    _currentUser = _currentUser.copyWith(completedLessonIds: updatedIds);

    // XP qo'shish: dars tugatilganda +50 XP
    await _addXp(50, 'Dars tugatildi +50 XP');
    await _saveCurrentUserToBackend();
    await refreshData();
    notifyListeners();
  }

  // =====================
  // XP SYSTEM
  // =====================
  Future<void> _addXp(int amount, String reason) async {
    final newXp = _currentUser.xp + amount;
    final newLevel = UserModel.xpToLevel(newXp);
    final newBadge = UserModel.levelToBadge(newLevel);

    _currentUser = _currentUser.copyWith(
      xp: newXp,
      level: newLevel,
      badge: newBadge,
    );

    await _api.addXp(_currentUser.id, amount);
    notifyListeners();
  }

  Future<void> addXpManual(int amount) async {
    await _addXp(amount, 'Qo\'lda qo\'shildi');
  }

  Future<void> completeOnboarding(String name) async {
    final cleaned = name.trim();
    if (cleaned.isEmpty) return;

    _currentUser = AppData.fakeUser.copyWith(
      name: cleaned,
      avatar: _avatarUrlForName(cleaned),
    );
    _hasCompletedOnboarding = true;
    await _prefs?.setString('user_name', cleaned);
    await _saveCurrentUserToBackend();
    notifyListeners();
  }

  // =====================
  // CHAT
  // =====================
  List<MessageModel> getMessages(String clubId) {
    return _messages[clubId] ?? AppData.getClubMessages(clubId, _currentUser.id);
  }

  Future<void> loadMessages(String clubId) async {
    final msgs = await _api.getMessages(clubId, _currentUser.id);
    _messages[clubId] = msgs;
    notifyListeners();
  }

  Future<void> sendMessage(String clubId, String text) async {
    if (text.trim().isEmpty) return;

    final newMsg = MessageModel(
      id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
      clubId: clubId,
      userId: _currentUser.id,
      userName: _currentUser.name,
      userAvatar: _currentUser.avatar,
      text: text.trim(),
      sentAt: DateTime.now(),
      isMe: true,
    );

    final existing = _messages[clubId] ?? [];
    _messages[clubId] = [...existing, newMsg];

    // XP qo'shish: xabar uchun +5 XP
    await _addXp(5, 'Xabar yuborildi +5 XP');
    notifyListeners();

    await _api.sendMessage(clubId, newMsg.toJson(), _currentUser.id);
  }

  // =====================
  // ADMIN: CRUD
  // =====================
  Future<bool> adminCreateLesson(LessonModel lesson) async {
    final result = await _api.createLesson(lesson.toJson());
    if (result != null) {
      _lessons = [..._lessons, result];
    } else {
      // Offline mode — mahalliy qo'shish
      _lessons = [..._lessons, lesson];
    }
    notifyListeners();
    return true;
  }

  Future<bool> adminUpdateLesson(LessonModel lesson) async {
    await _api.updateLesson(lesson.id, lesson.toJson());
    _lessons = _lessons.map((l) => l.id == lesson.id ? lesson : l).toList();
    notifyListeners();
    return true;
  }

  Future<bool> adminDeleteLesson(String lessonId) async {
    await _api.deleteLesson(lessonId);
    _lessons = _lessons.where((l) => l.id != lessonId).toList();
    notifyListeners();
    return true;
  }

  Future<bool> adminCreateClub(ClubModel club) async {
    final result = await _api.createClub(club.toJson());
    if (result != null) {
      _clubs = [..._clubs, result];
    } else {
      _clubs = [..._clubs, club];
    }
    notifyListeners();
    return true;
  }

  Future<bool> adminUpdateClub(ClubModel club) async {
    await _api.updateClub(club.id, club.toJson());
    _clubs = _clubs.map((c) => c.id == club.id ? club : c).toList();
    notifyListeners();
    return true;
  }

  Future<bool> adminDeleteClub(String clubId) async {
    await _api.deleteClub(clubId);
    _clubs = _clubs.where((c) => c.id != clubId).toList();
    notifyListeners();
    return true;
  }

  // =====================
  // SWITCH USER (demo)
  // =====================
  void switchToAdmin() {
    _currentUser = AppData.fakeAdmin;
    _isAdmin = true;
    notifyListeners();
  }

  void switchToUser() {
    final name = _prefs?.getString('user_name') ?? AppData.fakeUser.name;
    _currentUser = _buildUserProfile(name);
    _isAdmin = false;
    notifyListeners();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      refreshData();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }
}
