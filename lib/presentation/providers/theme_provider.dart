import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';

import '../../core/constants/app_constants.dart';

// ── Hive ayar anahtarları ────────────────────────────────────────────────────
const _kThemeModeKey = 'themeMode';

// ── Provider ─────────────────────────────────────────────────────────────────

/// Uygulamanın aktif [ThemeMode]'unu yönetir ve Hive'a kalıcı olarak yazar.
final themeModeProvider =
    NotifierProvider<ThemeModeNotifier, ThemeMode>(ThemeModeNotifier.new);

// ── Notifier ─────────────────────────────────────────────────────────────────

class ThemeModeNotifier extends Notifier<ThemeMode> {
  late Box<dynamic> _settings;

  @override
  ThemeMode build() {
    _settings = Hive.box<dynamic>(AppConstants.settingsBoxName);
    final saved = _settings.get(_kThemeModeKey, defaultValue: 0) as int;
    return ThemeMode.values[saved];
  }

  /// Sistem / Light / Dark arasında döngüsel geçiş yapar.
  void toggle() {
    final next = switch (state) {
      ThemeMode.system => ThemeMode.light,
      ThemeMode.light  => ThemeMode.dark,
      ThemeMode.dark   => ThemeMode.system,
    };
    _set(next);
  }

  /// Doğrudan belirli bir moda geçiş.
  void setMode(ThemeMode mode) => _set(mode);

  void _set(ThemeMode mode) {
    _settings.put(_kThemeModeKey, mode.index);
    state = mode;
  }

  /// Kullanıcıya gösterilecek kısa etiket.
  String get modeLabel => switch (state) {
        ThemeMode.system => 'Sistem',
        ThemeMode.light  => 'Açık',
        ThemeMode.dark   => 'Koyu',
      };

  /// Mevcut moda karşılık gelen ikon verisi.
  IconData get modeIcon => switch (state) {
        ThemeMode.system => Icons.brightness_auto_rounded,
        ThemeMode.light  => Icons.light_mode_rounded,
        ThemeMode.dark   => Icons.dark_mode_rounded,
      };
}
