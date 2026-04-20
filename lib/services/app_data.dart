import '../models/language_model.dart';
import '../models/club_model.dart';
import '../models/lesson_model.dart';
import '../models/user_model.dart';
import '../models/message_model.dart';

class AppData {
  // =====================
  // FAKE USER (Admin)
  // =====================
  static final UserModel fakeAdmin = UserModel(
    id: 'admin_001',
    name: 'Nodira Karimova',
    email: 'nodira@example.com',
    avatar: 'https://ui-avatars.com/api/?name=Ahmedov+Otabek&background=2D6BE4&color=fff&size=128',
    bio: 'Chet Tili Klubi administratori. Ingliz va nemis tili mutaxassisi. 5 yillik tajriba.',
    xp: 3450,
    level: 7,
    badge: 'Til Ustasi 🥇',
    joinedClubIds: ['club_1', 'club_2', 'club_3'],
    completedLessonIds: ['lesson_1', 'lesson_2', 'lesson_3', 'lesson_4', 'lesson_5'],
    languages: ['English', 'German', 'French'],
    isAdmin: true,
    joinedAt: DateTime(2023, 1, 15),
    streakDays: 42,
  );

  // =====================
  // FAKE USER (oddiy)
  // =====================
  static final UserModel fakeUser = UserModel(
    id: 'user_001',
    name: 'Ahmedov Otabek',
    email: 'otabek.ahmedov@chettilik.uz',
    avatar: 'https://ui-avatars.com/api/?name=Nodira+Karimova&background=7C3AED&color=fff&size=128',
    bio: 'Ingliz tilini o\'rganmoqdaman. Surxandaryo viloyatidan.',
    xp: 560,
    level: 3,
    badge: 'O\'rganuvchi 🎯',
    joinedClubIds: ['club_1', 'club_4'],
    completedLessonIds: ['lesson_1', 'lesson_2'],
    languages: ['English'],
    isAdmin: false,
    joinedAt: DateTime(2024, 3, 10),
    streakDays: 7,
  );

  // =====================
  // 6 TA TIL
  // =====================
  static final List<LanguageModel> languages = [
    const LanguageModel(
      id: 'lang_en',
      name: 'English',
      flag: '🇬🇧',
      nativeName: 'Ingliz tili',
      learnerCount: 1240,
    ),
    const LanguageModel(
      id: 'lang_de',
      name: 'German',
      flag: '🇩🇪',
      nativeName: 'Nemis tili',
      learnerCount: 680,
    ),
    const LanguageModel(
      id: 'lang_fr',
      name: 'French',
      flag: '🇫🇷',
      nativeName: 'Fransuz tili',
      learnerCount: 520,
    ),
    const LanguageModel(
      id: 'lang_es',
      name: 'Spanish',
      flag: '🇪🇸',
      nativeName: 'Ispan tili',
      learnerCount: 390,
    ),
    const LanguageModel(
      id: 'lang_zh',
      name: 'Chinese',
      flag: '🇨🇳',
      nativeName: 'Xitoy tili',
      learnerCount: 275,
    ),
    const LanguageModel(
      id: 'lang_ja',
      name: 'Japanese',
      flag: '🇯🇵',
      nativeName: 'Yapon tili',
      learnerCount: 180,
    ),
  ];

  // =====================
  // 6 TA KLUB
  // =====================
  static final List<ClubModel> clubs = [
    ClubModel(
      id: 'club_1',
      name: 'Morning English Club',
      language: 'English',
      languageFlag: '🇬🇧',
      level: 'Boshlang\'ich',
      description: 'Har kuni ertalab 30 daqiqa ingliz tilida suhbat. Yangi boshlovchilar uchun qulay muhit.',
      schedule: 'Har kuni 07:00',
      memberCount: 28,
      maxMembers: 30,
      hostName: 'Ahmedov Otabek',
      hostAvatar: 'https://ui-avatars.com/api/?name=AO&background=2D6BE4&color=fff',
      isOnline: true,
      nextSession: '2024-12-20T07:00:00',
      tags: ['Suhbat', 'Yangi Boshlovchi', 'Ertalab'],
      memberIds: ['admin_001', 'user_001', 'user_002', 'user_003'],
    ),
    ClubModel(
      id: 'club_2',
      name: 'Deutsch Sprechen',
      language: 'German',
      languageFlag: '🇩🇪',
      level: 'O\'rta',
      description: 'Nemis tilida grammatika va suhbat amaliyoti. A2-B1 darajasidagi o\'quvchilar uchun.',
      schedule: 'Dushanba, Chorshanba 18:00',
      memberCount: 15,
      maxMembers: 20,
      hostName: 'Ahmedov Otabek',
      hostAvatar: 'https://ui-avatars.com/api/?name=AO&background=2D6BE4&color=fff',
      isOnline: false,
      nextSession: '2024-12-23T18:00:00',
      tags: ['Grammatika', 'Suhbat', 'A2-B1'],
      memberIds: ['admin_001', 'user_004', 'user_005'],
    ),
    ClubModel(
      id: 'club_3',
      name: 'French Café',
      language: 'French',
      languageFlag: '🇫🇷',
      level: 'Boshlang\'ich',
      description: 'Fransuz tili asoslarini o\'rganamiz. Talaffuz, so\'z boyligi va oddiy suhbat.',
      schedule: 'Seshanba, Payshanba 17:00',
      memberCount: 12,
      maxMembers: 25,
      hostName: 'Malika Yusupova',
      hostAvatar: 'https://ui-avatars.com/api/?name=MY&background=7C3AED&color=fff',
      isOnline: true,
      nextSession: '2024-12-24T17:00:00',
      tags: ['Talaffuz', 'Asoslar', 'Yangi'],
      memberIds: ['admin_001', 'user_006'],
    ),
    ClubModel(
      id: 'club_4',
      name: 'English Advanced Talk',
      language: 'English',
      languageFlag: '🇬🇧',
      level: 'Yuqori',
      description: 'Ilg\'or darajadagi ingliz tili suhbat klubi. Debat, prezentatsiya va biznes ingliz tili.',
      schedule: 'Juma 19:00',
      memberCount: 18,
      maxMembers: 20,
      hostName: 'Bobur Toshmatov',
      hostAvatar: 'https://ui-avatars.com/api/?name=BT&background=F59E0B&color=fff',
      isOnline: true,
      nextSession: '2024-12-27T19:00:00',
      tags: ['Debat', 'Biznes', 'C1-C2'],
      memberIds: ['user_001', 'user_007', 'user_008'],
    ),
    ClubModel(
      id: 'club_5',
      name: 'Español Para Todos',
      language: 'Spanish',
      languageFlag: '🇪🇸',
      level: 'O\'rta',
      description: 'Ispan tilida qo\'shiqlar, filmlar va suhbat orqali o\'rganamiz.',
      schedule: 'Shanba 10:00',
      memberCount: 9,
      maxMembers: 15,
      hostName: 'Zulfiya Nazarova',
      hostAvatar: 'https://ui-avatars.com/api/?name=ZN&background=F97316&color=fff',
      isOnline: false,
      nextSession: '2024-12-21T10:00:00',
      tags: ['Musiqa', 'Film', 'Madaniyat'],
      memberIds: ['user_009', 'user_010'],
    ),
    ClubModel(
      id: 'club_6',
      name: 'Anime & Japanese',
      language: 'Japanese',
      languageFlag: '🇯🇵',
      level: 'Boshlang\'ich',
      description: 'Yapon tili va madaniyatini anime, manga orqali o\'rganamiz. Hiragana, Katakana asoslari.',
      schedule: 'Yakshanba 14:00',
      memberCount: 22,
      maxMembers: 30,
      hostName: 'Jasur Raximov',
      hostAvatar: 'https://ui-avatars.com/api/?name=JR&background=EC4899&color=fff',
      isOnline: true,
      nextSession: '2024-12-22T14:00:00',
      tags: ['Anime', 'Hiragana', 'Madaniyat'],
      memberIds: ['user_011', 'user_012', 'user_013'],
    ),
  ];

  // =====================
  // 8 TA DARS
  // =====================
  static final List<LessonModel> lessons = [
    LessonModel(
      id: 'lesson_1',
      title: 'Ingliz tili — A1 dan boshlash: Salomlashish va tanishish',
      language: 'English',
      languageFlag: '🇬🇧',
      level: 'Boshlang\'ich',
      description: 'Bu darsda ingliz tilida birinchi suhbatni qanday boshlashni o\'rganasiz. Salomlashish iboralari, o\'zingizni tanishtirish va asosiy savollar.',
      youtubeId: 'hnHYpMzHBGo',
      thumbnailUrl: 'https://img.youtube.com/vi/hnHYpMzHBGo/maxresdefault.jpg',
      durationMin: 18,
      teacherName: 'Ahmedov Otabek',
      teacherAvatar: 'https://ui-avatars.com/api/?name=AO&background=2D6BE4&color=fff',
      viewCount: 1520,
      rating: 4.9,
      topics: ['Salomlashish', 'Tanishish', 'Asosiy ibora'],
      isFree: true,
      category: 'Suhbat',
    ),
    LessonModel(
      id: 'lesson_2',
      title: 'Ingliz tili Present Simple — to\'liq tushuntirish',
      language: 'English',
      languageFlag: '🇬🇧',
      level: 'Boshlang\'ich',
      description: 'Present Simple zamonni amaliy misollar bilan o\'rganamiz. Ijobiy, inkor va so\'roq gaplar.',
      youtubeId: 'muB1HFznY5c',
      thumbnailUrl: 'https://img.youtube.com/vi/muB1HFznY5c/maxresdefault.jpg',
      durationMin: 25,
      teacherName: 'Ahmedov Otabek',
      teacherAvatar: 'https://ui-avatars.com/api/?name=AO&background=2D6BE4&color=fff',
      viewCount: 2340,
      rating: 4.8,
      topics: ['Present Simple', 'Grammatika', 'Fe\'l'],
      isFree: true,
      category: 'Grammatika',
    ),
    LessonModel(
      id: 'lesson_3',
      title: 'Nemis tili — Zahlen 1-100 (Sonlar)',
      language: 'German',
      languageFlag: '🇩🇪',
      level: 'Boshlang\'ich',
      description: 'Nemis tilida 1 dan 100 gacha sonlarni to\'g\'ri aytishni o\'rganamiz. Talaffuz va yozuv mashqlari.',
      youtubeId: '9bZkp7q19f0',
      thumbnailUrl: 'https://img.youtube.com/vi/9bZkp7q19f0/maxresdefault.jpg',
      durationMin: 15,
      teacherName: 'Ahmedov Otabek',
      teacherAvatar: 'https://ui-avatars.com/api/?name=AO&background=2D6BE4&color=fff',
      viewCount: 980,
      rating: 4.7,
      topics: ['Sonlar', 'Talaffuz', 'Asoslar'],
      isFree: true,
      category: 'Leksika',
    ),
    LessonModel(
      id: 'lesson_4',
      title: 'Fransuz tili — Bonjour dan Merci gacha',
      language: 'French',
      languageFlag: '🇫🇷',
      level: 'Boshlang\'ich',
      description: 'Fransuz tilida eng zarur so\'z va iboralar. Talaffuz sirlarini bilib oling.',
      youtubeId: 'KdwsulMb8gg',
      thumbnailUrl: 'https://img.youtube.com/vi/KdwsulMb8gg/maxresdefault.jpg',
      durationMin: 20,
      teacherName: 'Malika Yusupova',
      teacherAvatar: 'https://ui-avatars.com/api/?name=MY&background=7C3AED&color=fff',
      viewCount: 760,
      rating: 4.6,
      topics: ['Salomlashish', 'Talaffuz', 'Leksika'],
      isFree: true,
      category: 'Suhbat',
    ),
    LessonModel(
      id: 'lesson_5',
      title: 'Business English — Email yozish',
      language: 'English',
      languageFlag: '🇬🇧',
      level: 'O\'rta',
      description: 'Rasmiy biznes emaillarni ingliz tilida qanday yozishni o\'rganasiz. Namunalar va shablonlar bilan.',
      youtubeId: 'jNQXAC9IVRw',
      thumbnailUrl: 'https://img.youtube.com/vi/jNQXAC9IVRw/maxresdefault.jpg',
      durationMin: 32,
      teacherName: 'Bobur Toshmatov',
      teacherAvatar: 'https://ui-avatars.com/api/?name=BT&background=F59E0B&color=fff',
      viewCount: 1890,
      rating: 4.9,
      topics: ['Email', 'Biznes', 'Rasmiy uslub'],
      isFree: true,
      category: 'Biznes',
    ),
    LessonModel(
      id: 'lesson_6',
      title: 'Ispan tili — Hola! Tanishish suhbati',
      language: 'Spanish',
      languageFlag: '🇪🇸',
      level: 'Boshlang\'ich',
      description: 'Ispan tilida birinchi qadamlar. O\'zingizni tanishtirish, yoshni aytish, qayerdan ekanligingizni ifodalash.',
      youtubeId: 'YQHsXMglC9A',
      thumbnailUrl: 'https://img.youtube.com/vi/YQHsXMglC9A/maxresdefault.jpg',
      durationMin: 22,
      teacherName: 'Zulfiya Nazarova',
      teacherAvatar: 'https://ui-avatars.com/api/?name=ZN&background=F97316&color=fff',
      viewCount: 640,
      rating: 4.7,
      topics: ['Tanishish', 'Asoslar', 'Suhbat'],
      isFree: true,
      category: 'Suhbat',
    ),
    LessonModel(
      id: 'lesson_7',
      title: 'Xitoy tili — Nihao! Pinyin asoslari',
      language: 'Chinese',
      languageFlag: '🇨🇳',
      level: 'Boshlang\'ich',
      description: 'Xitoy tilida Pinyin yozuvini o\'rganamiz. To\'rt ton, asosiy unlilar va undoshlar.',
      youtubeId: 'dQw4w9WgXcQ',
      thumbnailUrl: 'https://img.youtube.com/vi/dQw4w9WgXcQ/maxresdefault.jpg',
      durationMin: 28,
      teacherName: 'Li Wei',
      teacherAvatar: 'https://ui-avatars.com/api/?name=LW&background=EF4444&color=fff',
      viewCount: 430,
      rating: 4.5,
      topics: ['Pinyin', 'Ton', 'Talaffuz'],
      isFree: true,
      category: 'Yozuv',
    ),
    LessonModel(
      id: 'lesson_8',
      title: 'Yapon tili — Hiragana (あいうえお)',
      language: 'Japanese',
      languageFlag: '🇯🇵',
      level: 'Boshlang\'ich',
      description: 'Yapon tilining birinchi yozuvi — Hiragana ni o\'rganamiz. 46 ta belgi, yozish tartibi va amaliy mashqlar.',
      youtubeId: 'o_We9iIL6cs',
      thumbnailUrl: 'https://img.youtube.com/vi/o_We9iIL6cs/maxresdefault.jpg',
      durationMin: 35,
      teacherName: 'Jasur Raximov',
      teacherAvatar: 'https://ui-avatars.com/api/?name=JR&background=EC4899&color=fff',
      viewCount: 780,
      rating: 4.8,
      topics: ['Hiragana', 'Yozuv', 'Asoslar'],
      isFree: true,
      category: 'Yozuv',
    ),
  ];

  // =====================
  // FAKE MESSAGES
  // =====================
  static List<MessageModel> getClubMessages(String clubId, String myUserId) {
    final allMessages = <Map<String, dynamic>>[
      {
        'id': 'msg_1', 'clubId': 'club_1', 'userId': 'admin_001',
        'userName': 'Ahmedov Otabek', 'userAvatar': 'https://ui-avatars.com/api/?name=AO&background=2D6BE4&color=fff',
        'text': 'Salom hammaga! Bugungi darsimizga xush kelibsiz 👋', 'sentAt': '2024-12-20T06:55:00',
      },
      {
        'id': 'msg_2', 'clubId': 'club_1', 'userId': 'user_002',
        'userName': 'Sardor', 'userAvatar': 'https://ui-avatars.com/api/?name=S&background=10B981&color=fff',
        'text': 'Salom! Biz tayyor 😊', 'sentAt': '2024-12-20T06:57:00',
      },
      {
        'id': 'msg_3', 'clubId': 'club_1', 'userId': 'user_001',
        'userName': 'Nodira', 'userAvatar': 'https://ui-avatars.com/api/?name=N&background=7C3AED&color=fff',
        'text': 'Good morning everyone! 🌞', 'sentAt': '2024-12-20T06:58:00',
      },
      {
        'id': 'msg_4', 'clubId': 'club_1', 'userId': 'admin_001',
        'userName': 'Ahmedov Otabek', 'userAvatar': 'https://ui-avatars.com/api/?name=AO&background=2D6BE4&color=fff',
        'text': 'Bugun mavzu: "Daily Routine" — Kunlik tartib. Siz ertalab qanday ish qilasiz?', 'sentAt': '2024-12-20T07:01:00',
      },
      {
        'id': 'msg_5', 'clubId': 'club_1', 'userId': 'user_003',
        'userName': 'Jasur', 'userAvatar': 'https://ui-avatars.com/api/?name=J&background=F59E0B&color=fff',
        'text': 'I wake up at 6 AM and exercise for 30 minutes!', 'sentAt': '2024-12-20T07:03:00',
      },
    ];

    return allMessages
        .where((m) => m['clubId'] == clubId)
        .map((m) => MessageModel.fromJson(m, myUserId))
        .toList();
  }

  // =====================
  // LEADERBOARD
  // =====================
  static final List<Map<String, dynamic>> leaderboard = [
    {'rank': 1, 'name': 'Ahmedov Otabek', 'xp': 3450, 'level': 7, 'avatar': 'AO', 'color': '2D6BE4'},
    {'rank': 2, 'name': 'Bobur Toshmatov', 'xp': 2870, 'level': 6, 'avatar': 'BT', 'color': 'F59E0B'},
    {'rank': 3, 'name': 'Malika Yusupova', 'xp': 2340, 'level': 6, 'avatar': 'MY', 'color': '7C3AED'},
    {'rank': 4, 'name': 'Zulfiya Nazarova', 'xp': 1920, 'level': 5, 'avatar': 'ZN', 'color': 'F97316'},
    {'rank': 5, 'name': 'Jasur Raximov', 'xp': 1540, 'level': 5, 'avatar': 'JR', 'color': 'EC4899'},
    {'rank': 6, 'name': 'Nodira Karimova', 'xp': 560, 'level': 3, 'avatar': 'NK', 'color': '10B981'},
  ];
}
