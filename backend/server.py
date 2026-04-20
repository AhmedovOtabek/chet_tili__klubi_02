from __future__ import annotations

import copy
import json
import threading
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from urllib.parse import urlparse


ROOT = Path(__file__).resolve().parent
DATA_FILE = ROOT / "data.json"
HOST = "0.0.0.0"
PORT = 8080

LEVEL_THRESHOLDS = [0, 100, 300, 600, 1000, 1500, 2200, 3000, 4000, 5500, 7000]


def level_to_badge(level: int) -> str:
    badges = [
        "",
        "Yangi Boshlovchi",
        "Izlanuvchi",
        "O'rganuvchi",
        "Faol O'quvchi",
        "Til Sevari",
        "Ustoz Shogird",
        "Til Ustasi",
        "Champion",
        "Grand Master",
        "Til Afsonaviysi",
    ]
    return badges[max(0, min(level, 10))]


def xp_to_level(xp: int) -> int:
    if xp < 100:
        return 1
    if xp < 300:
        return 2
    if xp < 600:
        return 3
    if xp < 1000:
        return 4
    if xp < 1500:
        return 5
    if xp < 2200:
        return 6
    if xp < 3000:
        return 7
    if xp < 4000:
        return 8
    if xp < 5500:
        return 9
    return 10


DEFAULT_DATA = {
    "users": [
        {
            "id": "admin_001",
            "name": "Ahmedov Otabek",
            "email": "otabek.ahmedov@chettilik.uz",
            "avatar": "https://ui-avatars.com/api/?name=Ahmedov+Otabek&background=2D6BE4&color=fff&size=128",
            "bio": "Chet Tili Klubi administratori. Ingliz va nemis tili mutaxassisi. 5 yillik tajriba.",
            "xp": 3450,
            "level": 7,
            "badge": "Til Ustasi",
            "joinedClubIds": ["club_1", "club_2", "club_3"],
            "completedLessonIds": ["lesson_1", "lesson_2", "lesson_3", "lesson_4", "lesson_5"],
            "languages": ["English", "German", "French"],
            "isAdmin": True,
            "joinedAt": "2023-01-15T00:00:00",
            "streakDays": 42,
        },
        {
            "id": "user_001",
            "name": "Ahmedov Otabek",
            "email": "otabek.ahmedov@chettilik.uz",
            "avatar": "https://ui-avatars.com/api/?name=Nodira+Karimova&background=7C3AED&color=fff&size=128",
            "bio": "Ingliz tilini o'rganmoqdaman. Surxandaryo viloyatidan.",
            "xp": 560,
            "level": 3,
            "badge": "O'rganuvchi",
            "joinedClubIds": ["club_1", "club_4"],
            "completedLessonIds": ["lesson_1", "lesson_2"],
            "languages": ["English"],
            "isAdmin": False,
            "joinedAt": "2024-03-10T00:00:00",
            "streakDays": 7,
        },
        {
            "id": "user_002",
            "name": "Sardor",
            "email": "sardor@example.com",
            "avatar": "https://ui-avatars.com/api/?name=Sardor&background=10B981&color=fff&size=128",
            "bio": "Klub a'zosi",
            "xp": 860,
            "level": 4,
            "badge": "Faol O'quvchi",
            "joinedClubIds": ["club_1"],
            "completedLessonIds": ["lesson_1", "lesson_3"],
            "languages": ["English", "German"],
            "isAdmin": False,
            "joinedAt": "2024-05-05T00:00:00",
            "streakDays": 12,
        },
        {
            "id": "user_003",
            "name": "Jasur",
            "email": "jasur@example.com",
            "avatar": "https://ui-avatars.com/api/?name=Jasur&background=F59E0B&color=fff&size=128",
            "bio": "Klub a'zosi",
            "xp": 1540,
            "level": 5,
            "badge": "Til Sevari",
            "joinedClubIds": ["club_1", "club_6"],
            "completedLessonIds": ["lesson_1", "lesson_2", "lesson_8"],
            "languages": ["English", "Japanese"],
            "isAdmin": False,
            "joinedAt": "2024-02-18T00:00:00",
            "streakDays": 18,
        },
        {
            "id": "user_004",
            "name": "Malika Yusupova",
            "email": "malika@example.com",
            "avatar": "https://ui-avatars.com/api/?name=Malika+Yusupova&background=7C3AED&color=fff&size=128",
            "bio": "Klub a'zosi",
            "xp": 2340,
            "level": 6,
            "badge": "Ustoz Shogird",
            "joinedClubIds": ["club_3"],
            "completedLessonIds": ["lesson_1", "lesson_2", "lesson_4"],
            "languages": ["French"],
            "isAdmin": False,
            "joinedAt": "2024-01-21T00:00:00",
            "streakDays": 24,
        },
        {
            "id": "user_005",
            "name": "Zulfiya Nazarova",
            "email": "zulfiya@example.com",
            "avatar": "https://ui-avatars.com/api/?name=Zulfiya+Nazarova&background=F97316&color=fff&size=128",
            "bio": "Klub a'zosi",
            "xp": 1920,
            "level": 5,
            "badge": "Til Sevari",
            "joinedClubIds": ["club_5"],
            "completedLessonIds": ["lesson_6"],
            "languages": ["Spanish"],
            "isAdmin": False,
            "joinedAt": "2024-04-11T00:00:00",
            "streakDays": 15,
        },
    ],
    "clubs": [
        {
            "id": "club_1",
            "name": "Morning English Club",
            "language": "English",
            "languageFlag": "🇬🇧",
            "level": "Boshlang'ich",
            "description": "Har kuni ertalab 30 daqiqa ingliz tilida suhbat. Yangi boshlovchilar uchun qulay muhit.",
            "schedule": "Har kuni 07:00",
            "memberCount": 28,
            "maxMembers": 30,
            "hostName": "Ahmedov Otabek",
            "hostAvatar": "https://ui-avatars.com/api/?name=AO&background=2D6BE4&color=fff",
            "isOnline": True,
            "nextSession": "2024-12-20T07:00:00",
            "tags": ["Suhbat", "Yangi Boshlovchi", "Ertalab"],
            "memberIds": ["admin_001", "user_001", "user_002", "user_003"],
        },
        {
            "id": "club_2",
            "name": "Deutsch Sprechen",
            "language": "German",
            "languageFlag": "🇩🇪",
            "level": "O'rta",
            "description": "Nemis tilida grammatika va suhbat amaliyoti. A2-B1 darajasidagi o'quvchilar uchun.",
            "schedule": "Dushanba, Chorshanba 18:00",
            "memberCount": 15,
            "maxMembers": 20,
            "hostName": "Ahmedov Otabek",
            "hostAvatar": "https://ui-avatars.com/api/?name=AO&background=2D6BE4&color=fff",
            "isOnline": False,
            "nextSession": "2024-12-23T18:00:00",
            "tags": ["Grammatika", "Suhbat", "A2-B1"],
            "memberIds": ["admin_001", "user_004", "user_005"],
        },
        {
            "id": "club_3",
            "name": "French Café",
            "language": "French",
            "languageFlag": "🇫🇷",
            "level": "Boshlang'ich",
            "description": "Fransuz tili asoslarini o'rganamiz. Talaffuz, so'z boyligi va oddiy suhbat.",
            "schedule": "Seshanba, Payshanba 17:00",
            "memberCount": 12,
            "maxMembers": 25,
            "hostName": "Malika Yusupova",
            "hostAvatar": "https://ui-avatars.com/api/?name=MY&background=7C3AED&color=fff",
            "isOnline": True,
            "nextSession": "2024-12-24T17:00:00",
            "tags": ["Talaffuz", "Asoslar", "Yangi"],
            "memberIds": ["admin_001", "user_004"],
        },
        {
            "id": "club_4",
            "name": "English Advanced Talk",
            "language": "English",
            "languageFlag": "🇬🇧",
            "level": "Yuqori",
            "description": "Ilg'or darajadagi ingliz tili suhbat klubi. Debat, prezentatsiya va biznes ingliz tili.",
            "schedule": "Juma 19:00",
            "memberCount": 18,
            "maxMembers": 20,
            "hostName": "Bobur Toshmatov",
            "hostAvatar": "https://ui-avatars.com/api/?name=BT&background=F59E0B&color=fff",
            "isOnline": True,
            "nextSession": "2024-12-27T19:00:00",
            "tags": ["Debat", "Biznes", "C1-C2"],
            "memberIds": ["user_001", "user_007", "user_008"],
        },
        {
            "id": "club_5",
            "name": "Español Para Todos",
            "language": "Spanish",
            "languageFlag": "🇪🇸",
            "level": "O'rta",
            "description": "Ispan tilida qo'shiqlar, filmlar va suhbat orqali o'rganamiz.",
            "schedule": "Shanba 10:00",
            "memberCount": 9,
            "maxMembers": 15,
            "hostName": "Zulfiya Nazarova",
            "hostAvatar": "https://ui-avatars.com/api/?name=ZN&background=F97316&color=fff",
            "isOnline": False,
            "nextSession": "2024-12-21T10:00:00",
            "tags": ["Musiqa", "Film", "Madaniyat"],
            "memberIds": ["user_005", "user_010"],
        },
        {
            "id": "club_6",
            "name": "Anime & Japanese",
            "language": "Japanese",
            "languageFlag": "🇯🇵",
            "level": "Boshlang'ich",
            "description": "Yapon tili va madaniyatini anime, manga orqali o'rganamiz. Hiragana, Katakana asoslari.",
            "schedule": "Yakshanba 14:00",
            "memberCount": 22,
            "maxMembers": 30,
            "hostName": "Jasur Raximov",
            "hostAvatar": "https://ui-avatars.com/api/?name=JR&background=EC4899&color=fff",
            "isOnline": True,
            "nextSession": "2024-12-22T14:00:00",
            "tags": ["Anime", "Hiragana", "Madaniyat"],
            "memberIds": ["user_003", "user_011", "user_012"],
        },
    ],
    "lessons": [
        {
            "id": "lesson_1",
            "title": "Ingliz tili - A1 dan boshlash: Salomlashish va tanishish",
            "language": "English",
            "languageFlag": "🇬🇧",
            "level": "Boshlang'ich",
            "description": "Bu darsda ingliz tilida birinchi suhbatni qanday boshlashni o'rganasiz. Salomlashish iboralari, o'zingizni tanishtirish va asosiy savollar.",
            "youtubeId": "hnHYpMzHBGo",
            "thumbnailUrl": "https://img.youtube.com/vi/hnHYpMzHBGo/maxresdefault.jpg",
            "durationMin": 18,
            "teacherName": "Ahmedov Otabek",
            "teacherAvatar": "https://ui-avatars.com/api/?name=AO&background=2D6BE4&color=fff",
            "viewCount": 1520,
            "rating": 4.9,
            "topics": ["Salomlashish", "Tanishish", "Asosiy ibora"],
            "isFree": True,
            "category": "Suhbat",
        },
        {
            "id": "lesson_2",
            "title": "Ingliz tili Present Simple - to'liq tushuntirish",
            "language": "English",
            "languageFlag": "🇬🇧",
            "level": "Boshlang'ich",
            "description": "Present Simple zamonni amaliy misollar bilan o'rganamiz. Ijobiy, inkor va so'roq gaplar.",
            "youtubeId": "muB1HFznY5c",
            "thumbnailUrl": "https://img.youtube.com/vi/muB1HFznY5c/maxresdefault.jpg",
            "durationMin": 25,
            "teacherName": "Ahmedov Otabek",
            "teacherAvatar": "https://ui-avatars.com/api/?name=AO&background=2D6BE4&color=fff",
            "viewCount": 2340,
            "rating": 4.8,
            "topics": ["Present Simple", "Grammatika", "Fe'l"],
            "isFree": True,
            "category": "Grammatika",
        },
        {
            "id": "lesson_3",
            "title": "Nemis tili - Zahlen 1-100 (Sonlar)",
            "language": "German",
            "languageFlag": "🇩🇪",
            "level": "Boshlang'ich",
            "description": "Nemis tilida 1 dan 100 gacha sonlarni to'g'ri aytishni o'rganamiz. Talaffuz va yozuv mashqlari.",
            "youtubeId": "9bZkp7q19f0",
            "thumbnailUrl": "https://img.youtube.com/vi/9bZkp7q19f0/maxresdefault.jpg",
            "durationMin": 15,
            "teacherName": "Ahmedov Otabek",
            "teacherAvatar": "https://ui-avatars.com/api/?name=AO&background=2D6BE4&color=fff",
            "viewCount": 980,
            "rating": 4.7,
            "topics": ["Sonlar", "Talaffuz", "Asoslar"],
            "isFree": True,
            "category": "Leksika",
        },
        {
            "id": "lesson_4",
            "title": "Fransuz tili - Bonjour dan Merci gacha",
            "language": "French",
            "languageFlag": "🇫🇷",
            "level": "Boshlang'ich",
            "description": "Fransuz tilida eng zarur so'z va iboralar. Talaffuz sirlarini bilib oling.",
            "youtubeId": "KdwsulMb8gg",
            "thumbnailUrl": "https://img.youtube.com/vi/KdwsulMb8gg/maxresdefault.jpg",
            "durationMin": 20,
            "teacherName": "Malika Yusupova",
            "teacherAvatar": "https://ui-avatars.com/api/?name=MY&background=7C3AED&color=fff",
            "viewCount": 760,
            "rating": 4.6,
            "topics": ["Salomlashish", "Talaffuz", "Leksika"],
            "isFree": True,
            "category": "Suhbat",
        },
        {
            "id": "lesson_5",
            "title": "Business English - Email yozish",
            "language": "English",
            "languageFlag": "🇬🇧",
            "level": "O'rta",
            "description": "Rasmiy biznes emaillarni ingliz tilida qanday yozishni o'rganasiz. Namunalar va shablonlar bilan.",
            "youtubeId": "jNQXAC9IVRw",
            "thumbnailUrl": "https://img.youtube.com/vi/jNQXAC9IVRw/maxresdefault.jpg",
            "durationMin": 32,
            "teacherName": "Bobur Toshmatov",
            "teacherAvatar": "https://ui-avatars.com/api/?name=BT&background=F59E0B&color=fff",
            "viewCount": 1890,
            "rating": 4.9,
            "topics": ["Email", "Biznes", "Rasmiy uslub"],
            "isFree": True,
            "category": "Biznes",
        },
        {
            "id": "lesson_6",
            "title": "Ispan tili - Hola! Tanishish suhbati",
            "language": "Spanish",
            "languageFlag": "🇪🇸",
            "level": "Boshlang'ich",
            "description": "Ispan tilida birinchi qadamlar. O'zingizni tanishtirish, yoshni aytish, qayerdan ekanligingizni ifodalash.",
            "youtubeId": "YQHsXMglC9A",
            "thumbnailUrl": "https://img.youtube.com/vi/YQHsXMglC9A/maxresdefault.jpg",
            "durationMin": 22,
            "teacherName": "Zulfiya Nazarova",
            "teacherAvatar": "https://ui-avatars.com/api/?name=ZN&background=F97316&color=fff",
            "viewCount": 640,
            "rating": 4.7,
            "topics": ["Tanishish", "Asoslar", "Suhbat"],
            "isFree": True,
            "category": "Suhbat",
        },
        {
            "id": "lesson_7",
            "title": "Xitoy tili - Nihao! Pinyin asoslari",
            "language": "Chinese",
            "languageFlag": "🇨🇳",
            "level": "Boshlang'ich",
            "description": "Xitoy tilida Pinyin yozuvini o'rganamiz. To'rt ton, asosiy unlilar va undoshlar.",
            "youtubeId": "dQw4w9WgXcQ",
            "thumbnailUrl": "https://img.youtube.com/vi/dQw4w9WgXcQ/maxresdefault.jpg",
            "durationMin": 28,
            "teacherName": "Li Wei",
            "teacherAvatar": "https://ui-avatars.com/api/?name=LW&background=EF4444&color=fff",
            "viewCount": 430,
            "rating": 4.5,
            "topics": ["Pinyin", "Ton", "Talaffuz"],
            "isFree": True,
            "category": "Yozuv",
        },
        {
            "id": "lesson_8",
            "title": "Yapon tili - Hiragana (あいうえお)",
            "language": "Japanese",
            "languageFlag": "🇯🇵",
            "level": "Boshlang'ich",
            "description": "Yapon tilining birinchi yozuvi - Hiragana ni o'rganamiz. 46 ta belgi, yozish tartibi va amaliy mashqlar.",
            "youtubeId": "o_We9iIL6cs",
            "thumbnailUrl": "https://img.youtube.com/vi/o_We9iIL6cs/maxresdefault.jpg",
            "durationMin": 35,
            "teacherName": "Jasur Raximov",
            "teacherAvatar": "https://ui-avatars.com/api/?name=JR&background=EC4899&color=fff",
            "viewCount": 780,
            "rating": 4.8,
            "topics": ["Hiragana", "Yozuv", "Asoslar"],
            "isFree": True,
            "category": "Yozuv",
        },
    ],
    "messages": [
        {
            "id": "msg_1",
            "clubId": "club_1",
            "userId": "admin_001",
            "userName": "Ahmedov Otabek",
            "userAvatar": "https://ui-avatars.com/api/?name=AO&background=2D6BE4&color=fff",
            "text": "Salom hammaga! Bugungi darsimizga xush kelibsiz 👋",
            "sentAt": "2024-12-20T06:55:00",
        },
        {
            "id": "msg_2",
            "clubId": "club_1",
            "userId": "user_002",
            "userName": "Sardor",
            "userAvatar": "https://ui-avatars.com/api/?name=S&background=10B981&color=fff",
            "text": "Salom! Biz tayyor 😊",
            "sentAt": "2024-12-20T06:57:00",
        },
        {
            "id": "msg_3",
            "clubId": "club_1",
            "userId": "user_001",
            "userName": "Nodira",
            "userAvatar": "https://ui-avatars.com/api/?name=N&background=7C3AED&color=fff",
            "text": "Good morning everyone! 🌞",
            "sentAt": "2024-12-20T06:58:00",
        },
        {
            "id": "msg_4",
            "clubId": "club_1",
            "userId": "admin_001",
            "userName": "Ahmedov Otabek",
            "userAvatar": "https://ui-avatars.com/api/?name=AO&background=2D6BE4&color=fff",
            "text": 'Bugun mavzu: "Daily Routine" — Kunlik tartib. Siz ertalab qanday ish qilasiz?',
            "sentAt": "2024-12-20T07:01:00",
        },
        {
            "id": "msg_5",
            "clubId": "club_1",
            "userId": "user_003",
            "userName": "Jasur",
            "userAvatar": "https://ui-avatars.com/api/?name=J&background=F59E0B&color=fff",
            "text": "I wake up at 6 AM and exercise for 30 minutes!",
            "sentAt": "2024-12-20T07:03:00",
        },
    ],
}


def deep_copy_seed():
    return copy.deepcopy(DEFAULT_DATA)


def ensure_state(state: dict) -> dict:
    state.setdefault("users", [])
    state.setdefault("clubs", [])
    state.setdefault("lessons", [])
    state.setdefault("messages", [])
    return state


def load_state() -> dict:
    if DATA_FILE.exists():
        return ensure_state(json.loads(DATA_FILE.read_text(encoding="utf-8")))
    state = deep_copy_seed()
    save_state(state)
    return state


def save_state(state: dict) -> None:
    DATA_FILE.write_text(
        json.dumps(state, ensure_ascii=False, indent=2),
        encoding="utf-8",
    )


STATE_LOCK = threading.Lock()
STATE = load_state()


def find_item(items: list[dict], item_id: str):
    for item in items:
        if item.get("id") == item_id:
            return item
    return None


def json_response(handler: BaseHTTPRequestHandler, status: int, payload: dict):
    body = json.dumps(payload, ensure_ascii=False).encode("utf-8")
    handler.send_response(status)
    handler.send_header("Content-Type", "application/json; charset=utf-8")
    handler.send_header("Content-Length", str(len(body)))
    handler.send_header("Access-Control-Allow-Origin", "*")
    handler.send_header("Access-Control-Allow-Methods", "GET, POST, PUT, DELETE, OPTIONS")
    handler.send_header("Access-Control-Allow-Headers", "Content-Type, Accept")
    handler.end_headers()
    handler.wfile.write(body)


def parse_json(handler: BaseHTTPRequestHandler) -> dict:
    length = int(handler.headers.get("Content-Length", "0") or "0")
    if length <= 0:
        return {}
    raw = handler.rfile.read(length).decode("utf-8")
    return json.loads(raw) if raw.strip() else {}


def normalize_user(user: dict) -> dict:
    xp = int(user.get("xp", 0))
    user["xp"] = xp
    user["level"] = xp_to_level(xp)
    user["badge"] = level_to_badge(user["level"])
    user.setdefault("joinedClubIds", [])
    user.setdefault("completedLessonIds", [])
    user.setdefault("languages", [])
    user.setdefault("isAdmin", False)
    user.setdefault("streakDays", 0)
    return user


def compute_stats(state: dict) -> dict:
    users = state["users"]
    clubs = state["clubs"]
    lessons = state["lessons"]
    messages = state["messages"]
    total_members = sum(int(c.get("memberCount", 0)) for c in clubs)
    online_clubs = sum(1 for c in clubs if c.get("isOnline"))
    avg_rating = (
        sum(float(l.get("rating", 0)) for l in lessons) / len(lessons)
        if lessons
        else 0.0
    )
    total_xp_awarded = sum(int(u.get("xp", 0)) for u in users)
    return {
        "totalUsers": len(users),
        "activeToday": sum(1 for u in users if int(u.get("streakDays", 0)) > 0),
        "totalClubs": len(clubs),
        "totalLessons": len(lessons),
        "totalMembers": total_members,
        "onlineClubs": online_clubs,
        "avgLessonRating": round(avg_rating, 1),
        "totalXpAwarded": total_xp_awarded,
        "messagesCount": len(messages),
        "newUsersThisWeek": 0,
    }


class ApiHandler(BaseHTTPRequestHandler):
    server_version = "ChetTiliKlubiAPI/1.0"

    def log_message(self, format, *args):
        return

    def do_OPTIONS(self):
        json_response(self, 200, {"ok": True})

    def do_GET(self):
        path = urlparse(self.path).path
        parts = [p for p in path.strip("/").split("/") if p]
        if not parts or parts[0] != "v1":
            return json_response(self, 404, {"error": "Not found"})

        with STATE_LOCK:
            if len(parts) == 2 and parts[1] == "health":
                return json_response(self, 200, {"ok": True})

            if len(parts) == 2 and parts[1] == "clubs":
                return json_response(self, 200, {"clubs": STATE["clubs"]})
            if len(parts) == 3 and parts[1] == "clubs":
                club = find_item(STATE["clubs"], parts[2])
                if club:
                    return json_response(self, 200, club)
                return json_response(self, 404, {"error": "Club not found"})
            if len(parts) == 4 and parts[1] == "clubs" and parts[3] == "messages":
                club_id = parts[2]
                msgs = [m for m in STATE["messages"] if m.get("clubId") == club_id]
                return json_response(self, 200, {"messages": msgs})

            if len(parts) == 2 and parts[1] == "lessons":
                return json_response(self, 200, {"lessons": STATE["lessons"]})
            if len(parts) == 3 and parts[1] == "lessons":
                lesson = find_item(STATE["lessons"], parts[2])
                if lesson:
                    return json_response(self, 200, lesson)
                return json_response(self, 404, {"error": "Lesson not found"})

            if len(parts) == 3 and parts[1] == "users":
                user = find_item(STATE["users"], parts[2])
                if user:
                    return json_response(self, 200, user)
                return json_response(self, 404, {"error": "User not found"})

            if len(parts) == 3 and parts[1] == "admin" and parts[2] == "users":
                return json_response(self, 200, {"users": STATE["users"]})
            if len(parts) == 3 and parts[1] == "admin" and parts[2] == "stats":
                return json_response(self, 200, compute_stats(STATE))

        return json_response(self, 404, {"error": "Not found"})

    def do_POST(self):
        path = urlparse(self.path).path
        parts = [p for p in path.strip("/").split("/") if p]
        if not parts or parts[0] != "v1":
            return json_response(self, 404, {"error": "Not found"})

        body = parse_json(self)

        with STATE_LOCK:
            if len(parts) == 4 and parts[1] == "clubs" and parts[3] == "join":
                club_id = parts[2]
                user_id = body.get("userId")
                club = find_item(STATE["clubs"], club_id)
                user = find_item(STATE["users"], user_id)
                if not club or not user:
                    return json_response(self, 404, {"error": "Club or user not found"})
                if user_id not in club["memberIds"]:
                    club["memberIds"].append(user_id)
                    club["memberCount"] = int(club.get("memberCount", 0)) + 1
                if club_id not in user["joinedClubIds"]:
                    user["joinedClubIds"].append(club_id)
                save_state(STATE)
                return json_response(self, 200, {"ok": True, "club": club, "user": user})

            if len(parts) == 4 and parts[1] == "clubs" and parts[3] == "leave":
                club_id = parts[2]
                user_id = body.get("userId")
                club = find_item(STATE["clubs"], club_id)
                user = find_item(STATE["users"], user_id)
                if not club or not user:
                    return json_response(self, 404, {"error": "Club or user not found"})
                if user_id in club["memberIds"]:
                    club["memberIds"].remove(user_id)
                    club["memberCount"] = max(0, int(club.get("memberCount", 0)) - 1)
                if club_id in user["joinedClubIds"]:
                    user["joinedClubIds"].remove(club_id)
                save_state(STATE)
                return json_response(self, 200, {"ok": True, "club": club, "user": user})

            if len(parts) == 2 and parts[1] == "clubs":
                club = {
                    "id": body.get("id") or f"club_{len(STATE['clubs']) + 1}",
                    "name": body.get("name", "").strip(),
                    "language": body.get("language", "English"),
                    "languageFlag": body.get("languageFlag", "🏳️"),
                    "level": body.get("level", "Boshlang'ich"),
                    "description": body.get("description", ""),
                    "schedule": body.get("schedule", ""),
                    "memberCount": int(body.get("memberCount", 0)),
                    "maxMembers": int(body.get("maxMembers", 20)),
                    "hostName": body.get("hostName", "Ahmedov Otabek"),
                    "hostAvatar": body.get("hostAvatar", ""),
                    "isOnline": bool(body.get("isOnline", False)),
                    "nextSession": body.get("nextSession", ""),
                    "tags": list(body.get("tags", [])),
                    "memberIds": list(body.get("memberIds", [])),
                }
                STATE["clubs"].append(club)
                save_state(STATE)
                return json_response(self, 201, club)

            if len(parts) == 2 and parts[1] == "lessons":
                lesson = {
                    "id": body.get("id") or f"lesson_{len(STATE['lessons']) + 1}",
                    "title": body.get("title", "").strip(),
                    "language": body.get("language", "English"),
                    "languageFlag": body.get("languageFlag", "🏳️"),
                    "level": body.get("level", "Boshlang'ich"),
                    "description": body.get("description", ""),
                    "youtubeId": body.get("youtubeId", ""),
                    "thumbnailUrl": body.get("thumbnailUrl", ""),
                    "durationMin": int(body.get("durationMin", 0)),
                    "teacherName": body.get("teacherName", ""),
                    "teacherAvatar": body.get("teacherAvatar", ""),
                    "viewCount": int(body.get("viewCount", 0)),
                    "rating": float(body.get("rating", 0)),
                    "topics": list(body.get("topics", [])),
                    "isFree": bool(body.get("isFree", True)),
                    "category": body.get("category", "Suhbat"),
                }
                STATE["lessons"].append(lesson)
                save_state(STATE)
                return json_response(self, 201, lesson)

            if len(parts) == 4 and parts[1] == "clubs" and parts[3] == "messages":
                club_id = parts[2]
                club = find_item(STATE["clubs"], club_id)
                user_id = body.get("userId")
                user = find_item(STATE["users"], user_id)
                if not club or not user:
                    return json_response(self, 404, {"error": "Club or user not found"})
                message = {
                    "id": body.get("id") or f"msg_{len(STATE['messages']) + 1}",
                    "clubId": club_id,
                    "userId": user_id,
                    "userName": body.get("userName", user["name"]),
                    "userAvatar": body.get("userAvatar", user["avatar"]),
                    "text": body.get("text", ""),
                    "sentAt": body.get("sentAt") or "2024-01-01T00:00:00",
                }
                STATE["messages"].append(message)
                save_state(STATE)
                return json_response(self, 201, message)

            if len(parts) == 4 and parts[1] == "users" and parts[3] == "xp":
                user_id = parts[2]
                user = find_item(STATE["users"], user_id)
                if not user:
                    return json_response(self, 404, {"error": "User not found"})
                add_xp = int(body.get("xp", 0))
                user["xp"] = int(user.get("xp", 0)) + add_xp
                user["level"] = xp_to_level(user["xp"])
                user["badge"] = level_to_badge(user["level"])
                save_state(STATE)
                return json_response(self, 200, {"ok": True, "user": user})

        return json_response(self, 404, {"error": "Not found"})

    def do_PUT(self):
        path = urlparse(self.path).path
        parts = [p for p in path.strip("/").split("/") if p]
        if not parts or parts[0] != "v1":
            return json_response(self, 404, {"error": "Not found"})

        body = parse_json(self)

        with STATE_LOCK:
            if len(parts) == 3 and parts[1] == "clubs":
                club = find_item(STATE["clubs"], parts[2])
                if not club:
                    return json_response(self, 404, {"error": "Club not found"})
                club.update(body)
                save_state(STATE)
                return json_response(self, 200, club)

            if len(parts) == 3 and parts[1] == "lessons":
                lesson = find_item(STATE["lessons"], parts[2])
                if not lesson:
                    return json_response(self, 404, {"error": "Lesson not found"})
                lesson.update(body)
                save_state(STATE)
                return json_response(self, 200, lesson)

            if len(parts) == 3 and parts[1] == "users":
                user = find_item(STATE["users"], parts[2])
                if not user:
                    return json_response(self, 404, {"error": "User not found"})
                user.update(body)
                save_state(STATE)
                return json_response(self, 200, user)

        return json_response(self, 404, {"error": "Not found"})

    def do_DELETE(self):
        path = urlparse(self.path).path
        parts = [p for p in path.strip("/").split("/") if p]
        if not parts or parts[0] != "v1":
            return json_response(self, 404, {"error": "Not found"})

        with STATE_LOCK:
            if len(parts) == 3 and parts[1] == "clubs":
                before = len(STATE["clubs"])
                STATE["clubs"] = [c for c in STATE["clubs"] if c.get("id") != parts[2]]
                if len(STATE["clubs"]) == before:
                    return json_response(self, 404, {"error": "Club not found"})
                save_state(STATE)
                return json_response(self, 204, {})

            if len(parts) == 3 and parts[1] == "lessons":
                before = len(STATE["lessons"])
                STATE["lessons"] = [l for l in STATE["lessons"] if l.get("id") != parts[2]]
                if len(STATE["lessons"]) == before:
                    return json_response(self, 404, {"error": "Lesson not found"})
                save_state(STATE)
                return json_response(self, 204, {})

        return json_response(self, 404, {"error": "Not found"})


def main():
    server = ThreadingHTTPServer((HOST, PORT), ApiHandler)
    print(f"API server running on http://127.0.0.1:{PORT}/v1")
    print(f"Data file: {DATA_FILE}")
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        pass
    finally:
        server.server_close()


if __name__ == "__main__":
    main()
