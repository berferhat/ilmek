# İlmek — Kurulum ve Çalıştırma Rehberi

## Ön Koşullar

- Flutter SDK ≥ 3.3.0 kurulu ve PATH'e ekli
- Android Studio veya Xcode (hedef platforma göre)
- Bağlı fiziksel cihaz veya emülatör

---

## Adım 1 — Flutter projesi iskeleti oluştur

Bu komut mevcut `lib/` ve `pubspec.yaml` dosyalarını koruyarak eksik
platform dosyalarını (`android/`, `ios/`, `test/`) üretir:

```powershell
cd "$env:USERPROFILE\Desktop\ilmek"
flutter create --project-name ilmek --org com.example .
```

> Üzerine yazılmasını istediğin dosyalarda "overwrite?" sorulursa **n** (hayır) yaz.
> `main.dart` için **n** seçmeyi unutma — bizim versiyonumuz korunmalı.

---

## Adım 2 — Bağımlılıkları kur

```powershell
flutter pub get
```

---

## Adım 3 — Hive kod üreteci çalıştır

`habit.g.dart` dosyasını (HabitAdapter) otomatik üretir:

```powershell
dart run build_runner build --delete-conflicting-outputs
```

Geliştirme sırasında dosyaları izleyerek otomatik yeniden üretmek için:

```powershell
dart run build_runner watch --delete-conflicting-outputs
```

---

## Adım 4 — Platform izinlerini ekle

`PLATFORM_SETUP.md` dosyasındaki adımları uygula:
- `android/app/src/main/AndroidManifest.xml` güncelle
- `ios/Runner/Info.plist` güncelle (iOS hedefliyorsan)

---

## Adım 5 — Uygulamayı çalıştır

```powershell
# Bağlı cihazları listele
flutter devices

# Belirli bir cihazda çalıştır
flutter run -d <device_id>

# Release modunda APK üret
flutter build apk --release

# iOS için (macOS'ta)
flutter build ios --release
```

---

## Sorun Giderme

### `habit.g.dart` bulunamıyor
```
lib/data/models/habit.dart: Error: 'HabitAdapter' isn't defined.
```
→ `dart run build_runner build --delete-conflicting-outputs` komutunu çalıştır.

### `MissingPluginException` (bildirimler)
→ Uygulamayı tamamen kapat, `flutter clean && flutter run` ile yeniden başlat.

### `flutter_localizations` bulunamıyor
→ `pubspec.yaml`'da `flutter_localizations: sdk: flutter` satırını kontrol et,
   ardından `flutter pub get` çalıştır.

### DateFormat Türkçe çalışmıyor
→ `main()` içinde `await initializeDateFormatting('tr_TR')` çağrısının
   `runApp` öncesinde olduğunu kontrol et.

---

## Proje Dosya Ağacı (Tamamlanmış)

```
ilmek/
├── pubspec.yaml
├── PLATFORM_SETUP.md
├── BUILD_AND_RUN.md
└── lib/
    ├── main.dart
    ├── core/
    │   ├── constants/
    │   │   ├── app_colors.dart
    │   │   └── app_constants.dart
    │   ├── theme/
    │   │   ├── app_text_styles.dart
    │   │   └── app_theme.dart
    │   └── utils/
    │       ├── date_formatter.dart
    │       └── streak_calculator.dart
    ├── data/
    │   ├── models/
    │   │   ├── habit.dart
    │   │   ├── habit.g.dart          ← build_runner üretir
    │   │   ├── habit_hive_adapters.dart
    │   │   └── period_type.dart
    │   └── repositories/
    │       └── habit_repository.dart
    ├── presentation/
    │   ├── providers/
    │   │   ├── habit_provider.dart
    │   │   ├── notification_provider.dart
    │   │   └── theme_provider.dart
    │   ├── screens/
    │   │   ├── add_habit/
    │   │   │   └── add_habit_screen.dart
    │   │   ├── detail/
    │   │   │   ├── detail_screen.dart
    │   │   │   └── edit_habit_screen.dart
    │   │   └── home/
    │   │       └── home_screen.dart
    │   └── widgets/
    │       ├── activity_grid.dart
    │       ├── empty_state_widget.dart
    │       ├── form_section.dart
    │       ├── habit_card.dart
    │       ├── period_chip.dart
    │       ├── period_selector.dart
    │       ├── streak_badge.dart
    │       ├── summary_card.dart
    │       └── weekday_selector.dart
    └── services/
        └── notification_service.dart
```
