import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'data/models/habit.dart';
import 'data/models/habit_hive_adapters.dart';
import 'presentation/providers/theme_provider.dart';
import 'presentation/screens/home/home_screen.dart';
import 'services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // intl Türkçe tarih sembollerini yükle
  await initializeDateFormatting('tr_TR');

  // Hive
  await Hive.initFlutter();
  Hive.registerAdapter(PeriodTypeAdapter()); // typeId: 1
  Hive.registerAdapter(HabitAdapter());      // typeId: 0 (build_runner üretir)
  await Future.wait([
    Hive.openBox<Habit>(AppConstants.habitsBoxName),
    Hive.openBox<dynamic>(AppConstants.settingsBoxName),
  ]);

  // Bildirim servisi + izinler (bildirim & tam zamanlı alarm)
  await NotificationService.instance.initialize();
  await NotificationService.instance.requestPermissions();

  runApp(
    const ProviderScope(
      child: IlmekApp(),
    ),
  );
}

/// Riverpod'u ve temayı dinleyen kök widget.
class IlmekApp extends ConsumerWidget {
  const IlmekApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp(
      title: 'İlmek',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,

      // ── Türkçe yerelleştirme ──────────────────────────────────────────────
      locale: const Locale('tr', 'TR'),
      supportedLocales: const [
        Locale('tr', 'TR'),
        Locale('en', 'US'),
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],

      home: const HomeScreen(),
    );
  }
}
