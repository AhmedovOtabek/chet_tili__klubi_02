#  Chet Tili Klubi

Qishloq yoshlari uchun **bepul onlayn suhbat klublari** va **videodarslar** Flutter ilovasi.

---

##  Loyiha Tuzilmasi

```
lib/
├── main.dart                    # App kirish nuqtasi + 4 tab navigatsiya
├── theme/
│   └── app_theme.dart           # Ranglar, fontlar, radius, shadows
├── models/
│   ├── language_model.dart      # Til modeli
│   ├── club_model.dart          # Klub modeli
│   ├── lesson_model.dart        # Dars modeli
│   ├── user_model.dart          # Foydalanuvchi + XP sistema
│   └── message_model.dart       # Chat xabari modeli
├── services/
│   ├── app_data.dart            # Fake ma'lumotlar (6 til, 6 klub, 8 dars)
│   └── api_service.dart         # REST API + offline fallback
├── providers/
│   └── app_provider.dart        # Global state (Provider)
├── widgets/
│   └── common_widgets.dart      # Qayta ishlatiladigan widgetlar
└── screens/
    ├── home_screen.dart         # Bosh sahifa
    ├── clubs_screen.dart        # Klublar ro'yxati + qidiruv
    ├── club_detail_screen.dart  # Klub detail + Chat
    ├── lessons_screen.dart      # Darslar ro'yxati
    ├── lesson_detail_screen.dart# Dars detail + YouTube
    ├── profile_screen.dart      # Profil + Leaderboard
    ├── search_screen.dart       # Global qidiruv (SearchDelegate)
    └── admin_screen.dart        # Admin panel (to'liq CRUD)
```

---

##  Ishga tushirish

### 1. Dependencies o'rnatish
```bash
flutter pub get
```

### 2. Ilovani ishga tushirish
```bash
flutter run
```

### 2.1 Admin web saytni ishga tushirish
```bash
cd admin
npm install
npm run dev
```

### 2.2 Backend serverni ishga tushirish
```bash
python backend/server.py
```

Backend sukut bo'yicha `http://127.0.0.1:8080/v1` da ishlaydi.

Android emulator uchun Flutter'ni quyidagicha ishga tushiring:
```bash
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8080/v1
```

### 3. Build (Android APK)
```bash
flutter build apk --release
```

---

##  Xususiyatlar

###  4 ta Asosiy Screen
| Screen | Tavsif |
|--------|--------|
|  Home | XP kartasi, mening klublarim, tavsiya darslar |
|  Clubs | Klublar ro'yxati, qidiruv, filter |
|  Lessons | Videodarslar, qidiruv, filter |
|  Profile | XP, daraja, leaderboard |

###  XP Sistema
| Harakat | XP |
|---------|-----|
| Klubga qo'shilish | +20 XP |
| Dars tugatish | +50 XP |
| Xabar yuborish | +5 XP |

**Darajalar:**
- D1: 0-99 XP — Yangi Boshlovchi 
- D2: 100-299 XP — Izlanuvchi 
- D3: 300-599 XP — O'rganuvchi 
- D4: 600-999 XP — Faol O'quvchi 
- D5: 1000-1499 XP — Til Sevari 
- D6: 1500-2199 XP — Ustoz Shogird 
- D7: 2200-2999 XP — Til Ustasi 
- D8: 3000-3999 XP — Champion 
- D9: 4000-5499 XP — Grand Master 
- D10: 5500+ XP — Til Afsonaviysi 

###  Admin Panel (Ahmedov Otabek)
- Dashboard: statistika ko'rinishi
- Dars CRUD: qo'shish, tahrirlash, o'chirish
- Klub CRUD: qo'shish, tahrirlash, o'chirish
- Foydalanuvchilar: ro'yxat ko'rish

Admin panel alohida web sayt sifatida ishlaydi. Uni `admin/` papkasida `npm run dev` bilan ishga tushiring.

Asosiy ilovadan admin panelga ichki kirish olib tashlangan. Endi faqat alohida admin sayti ishlatiladi.

###  Qidiruv
- Global SearchDelegate
- Klub va darslarni bir joyda qidirish
- Qidiruv so'zini highlight qilish

---
##  AppTheme Konstantalari

```dart
AppTheme.primary        // #2D6BE4
AppTheme.accent         // #F59E0B
AppTheme.success        // #10B981
AppTheme.danger         // #EF4444
AppTheme.purple         // #7C3AED

AppTheme.radiusMD       // 14.0
AppTheme.radiusLG       // 18.0
AppTheme.radiusFull     // 100.0

AppTheme.headingLarge   // 26px, w800
AppTheme.headingMedium  // 20px, w700
AppTheme.bodyMedium     // 14px, secondary
```

---

## 🗄️ Ma'lumotlar

### Fake Ma'lumotlar (`app_data.dart`)
- **6 ta til**: English 🇬🇧, German 🇩🇪, French 🇫🇷, Spanish 🇪🇸, Chinese 🇨🇳, Japanese 🇯🇵
- **6 ta klub**: Har xil til va daraja
- **8 ta dars**: YouTube videolar bilan
- **Admin**: Ahmedov Otabek (XP: 3450, Daraja 7)
- **Oddiy foydalanuvchi**: Nodira Karimova (XP: 560, Daraja 3)

### API (`api_service.dart`)
- Base URL: `http://127.0.0.1:8080/v1`
- Timeout: 10 soniya
- **Offline fallback**: Internet yo'q bo'lsa `app_data.dart` dan o'qiydi

### Backend (`backend/server.py`)
- Built-in Python HTTP server
- Clubs, lessons, users, messages va admin stats endpointlari
- Ma'lumotlar `backend/data.json` da saqlanadi

---

## 📦 Asosiy Dependencies

```yaml
provider: ^6.1.1           # Global state
shared_preferences: ^2.2.2 # Local storage
http: ^1.1.0               # REST API
cached_network_image: ^3.3.1
youtube_player_flutter: ^8.1.2
url_launcher: ^6.2.2
uuid: ^4.2.1
```

---

## 👤 Admin Ma'lumotlari

```
Ism: Ahmedov Otabek
Email: otabek.ahmedov@chettilik.uz
XP: 3450 | Daraja: 7
Badge: Til Ustasi 
Streak: 42 kun
```

---

*Chet Tili Klubi © 2024 — Qishloq yoshlari uchun*
