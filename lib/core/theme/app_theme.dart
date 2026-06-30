import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../constants/app_colors.dart';
import '../constants/app_constants.dart';
import 'app_text_styles.dart';

/// Uygulamanın Light ve Dark [ThemeData]'larını üretir.
///
/// Tüm bileşen teması buradan merkezi olarak yönetilir;
/// ekranlarda sabit renk değerleri kullanılmamalıdır —
/// bunun yerine [Theme.of(context).colorScheme.*] tercih edilmelidir.
abstract final class AppTheme {
  // ── ColorScheme ─────────────────────────────────────────────────────────────

  static const ColorScheme _lightColorScheme = ColorScheme(
    brightness: Brightness.light,

    // Zemin
    surface: AppColors.lightSurface,

    // Aksan (birincil)
    primary: AppColors.green,
    onPrimary: Colors.white,
    primaryContainer: Color(0xFFD4EAD6),   // soft yeşil kap
    onPrimaryContainer: Color(0xFF1E4A22),

    // Aksan (ikincil)
    secondary: AppColors.blue,
    onSecondary: Colors.white,
    secondaryContainer: Color(0xFFD0E8F3),  // soft mavi kap
    onSecondaryContainer: Color(0xFF1A3D4E),

    // Üçüncül — uyarı/kırık zincir
    tertiary: AppColors.warning,
    onTertiary: Colors.white,
    tertiaryContainer: Color(0xFFF5D9CC),
    onTertiaryContainer: Color(0xFF4D2415),

    // Hata
    error: Color(0xFFBA1A1A),
    onError: Colors.white,
    errorContainer: Color(0xFFFFDAD6),
    onErrorContainer: Color(0xFF410002),

    // Arka plan
    onSurface: AppColors.lightTextPrimary,
    surfaceContainerHighest: AppColors.lightSurface2,
    outline: AppColors.lightDivider,
    outlineVariant: Color(0xFFE8E3DA),
    shadow: AppColors.shadowLight,
    scrim: Color(0xFF000000),
    inverseSurface: AppColors.darkSurface,
    onInverseSurface: AppColors.darkTextPrimary,
    inversePrimary: AppColors.darkGreen,
  );

  static const ColorScheme _darkColorScheme = ColorScheme(
    brightness: Brightness.dark,

    surface: AppColors.darkSurface,

    primary: AppColors.darkGreen,
    onPrimary: Colors.white,
    primaryContainer: Color(0xFF2E5C32),
    onPrimaryContainer: Color(0xFFC8E6CA),

    secondary: AppColors.darkBlue,
    onSecondary: Colors.white,
    secondaryContainer: Color(0xFF2B4D5E),
    onSecondaryContainer: Color(0xFFC5DEED),

    tertiary: AppColors.darkWarning,
    onTertiary: Colors.white,
    tertiaryContainer: Color(0xFF5C3220),
    onTertiaryContainer: Color(0xFFEDD5C8),

    error: Color(0xFFFFB4AB),
    onError: Color(0xFF690005),
    errorContainer: Color(0xFF93000A),
    onErrorContainer: Color(0xFFFFDAD6),

    onSurface: AppColors.darkTextPrimary,
    surfaceContainerHighest: AppColors.darkSurface2,
    outline: AppColors.darkDivider,
    outlineVariant: Color(0xFF454555),
    shadow: AppColors.shadowDark,
    scrim: Color(0xFF000000),
    inverseSurface: AppColors.lightSurface,
    onInverseSurface: AppColors.lightTextPrimary,
    inversePrimary: AppColors.green,
  );

  // ── Bileşen Temaları ─────────────────────────────────────────────────────────

  static AppBarTheme _appBarTheme(ColorScheme cs) => AppBarTheme(
        backgroundColor: cs.surface,
        foregroundColor: cs.onSurface,
        elevation: 0,
        scrolledUnderElevation: 1,
        centerTitle: false,
        titleTextStyle: AppTextStyles.titleLarge.copyWith(color: cs.onSurface),
        systemOverlayStyle: cs.brightness == Brightness.light
            ? SystemUiOverlayStyle.dark.copyWith(
                statusBarColor: Colors.transparent,
                systemNavigationBarColor: cs.surface,
              )
            : SystemUiOverlayStyle.light.copyWith(
                statusBarColor: Colors.transparent,
                systemNavigationBarColor: cs.surface,
              ),
      );

  static CardTheme _cardTheme(ColorScheme cs) => CardTheme(
        color: cs.surface,
        elevation: AppConstants.elevationCard,
        shadowColor: cs.shadow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusM),
          side: BorderSide(color: cs.outlineVariant, width: 1),
        ),
        clipBehavior: Clip.antiAlias,
        margin: const EdgeInsets.symmetric(
          horizontal: AppConstants.paddingM,
          vertical: AppConstants.paddingS,
        ),
      );

  static FilledButtonThemeData _filledButtonTheme(ColorScheme cs) =>
      FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: cs.primary,
          foregroundColor: cs.onPrimary,
          minimumSize: const Size(double.infinity, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppConstants.radiusM),
          ),
          textStyle: AppTextStyles.labelLarge,
          elevation: 0,
        ),
      );

  static OutlinedButtonThemeData _outlinedButtonTheme(ColorScheme cs) =>
      OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: cs.primary,
          side: BorderSide(color: cs.primary, width: 1.5),
          minimumSize: const Size(double.infinity, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppConstants.radiusM),
          ),
          textStyle: AppTextStyles.labelLarge,
        ),
      );

  static IconButtonThemeData _iconButtonTheme(ColorScheme cs) =>
      IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: cs.onSurface,
          highlightColor: cs.primary.withAlpha(30),
        ),
      );

  static InputDecorationTheme _inputTheme(ColorScheme cs) =>
      InputDecorationTheme(
        filled: true,
        fillColor: cs.surfaceContainerHighest,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppConstants.paddingM,
          vertical: AppConstants.paddingM,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusM),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusM),
          borderSide: BorderSide(color: cs.outline, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusM),
          borderSide: BorderSide(color: cs.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusM),
          borderSide: BorderSide(color: cs.error, width: 1.5),
        ),
        hintStyle: AppTextStyles.bodyMedium.copyWith(
          color: cs.brightness == Brightness.light
              ? AppColors.lightTextHint
              : AppColors.darkTextHint,
        ),
        labelStyle: AppTextStyles.bodyMedium.copyWith(color: cs.primary),
        floatingLabelStyle: AppTextStyles.labelLarge.copyWith(color: cs.primary),
      );

  static BottomNavigationBarThemeData _bottomNavTheme(ColorScheme cs) =>
      BottomNavigationBarThemeData(
        backgroundColor: cs.surface,
        selectedItemColor: cs.primary,
        unselectedItemColor: cs.brightness == Brightness.light
            ? AppColors.lightTextSecondary
            : AppColors.darkTextSecondary,
        elevation: 8,
        type: BottomNavigationBarType.fixed,
        selectedLabelStyle: AppTextStyles.labelSmall,
        unselectedLabelStyle: AppTextStyles.labelSmall,
      );

  static SnackBarThemeData _snackBarTheme(ColorScheme cs) => SnackBarThemeData(
        backgroundColor: cs.inverseSurface,
        contentTextStyle:
            AppTextStyles.bodyMedium.copyWith(color: cs.onInverseSurface),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusM),
        ),
      );

  static DialogTheme _dialogTheme(ColorScheme cs) => DialogTheme(
        backgroundColor: cs.surface,
        elevation: AppConstants.elevationModal,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusL),
        ),
        titleTextStyle:
            AppTextStyles.titleLarge.copyWith(color: cs.onSurface),
        contentTextStyle:
            AppTextStyles.bodyLarge.copyWith(color: cs.onSurface),
      );

  static ChipThemeData _chipTheme(ColorScheme cs) => ChipThemeData(
        backgroundColor: cs.surfaceContainerHighest,
        selectedColor: cs.primaryContainer,
        labelStyle: AppTextStyles.labelLarge.copyWith(color: cs.onSurface),
        secondaryLabelStyle:
            AppTextStyles.labelLarge.copyWith(color: cs.onPrimaryContainer),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusCircle),
          side: BorderSide(color: cs.outline),
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: AppConstants.paddingM,
          vertical: AppConstants.paddingXS,
        ),
      );

  static DividerThemeData _dividerTheme(ColorScheme cs) => DividerThemeData(
        color: cs.outline,
        thickness: 1,
        space: 0,
      );

  // ── ThemeData Fabrikası ──────────────────────────────────────────────────────

  static ThemeData _build(ColorScheme cs) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: cs,
      scaffoldBackgroundColor: cs.brightness == Brightness.light
          ? AppColors.lightBackground
          : AppColors.darkBackground,
      fontFamily: AppTextStyles.labelLarge.fontFamily,
      textTheme: TextTheme(
        displayLarge: AppTextStyles.displayLarge,
        headlineMedium: AppTextStyles.headlineMedium,
        titleLarge: AppTextStyles.titleLarge,
        titleMedium: AppTextStyles.titleMedium,
        bodyLarge: AppTextStyles.bodyLarge,
        bodyMedium: AppTextStyles.bodyMedium,
        labelLarge: AppTextStyles.labelLarge,
        labelSmall: AppTextStyles.labelSmall,
      ).apply(
        bodyColor: cs.onSurface,
        displayColor: cs.onSurface,
      ),
      appBarTheme: _appBarTheme(cs),
      cardTheme: _cardTheme(cs),
      filledButtonTheme: _filledButtonTheme(cs),
      outlinedButtonTheme: _outlinedButtonTheme(cs),
      iconButtonTheme: _iconButtonTheme(cs),
      inputDecorationTheme: _inputTheme(cs),
      bottomNavigationBarTheme: _bottomNavTheme(cs),
      snackBarTheme: _snackBarTheme(cs),
      dialogTheme: _dialogTheme(cs),
      chipTheme: _chipTheme(cs),
      dividerTheme: _dividerTheme(cs),
      splashFactory: InkRipple.splashFactory,
      visualDensity: VisualDensity.comfortable,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: CupertinoPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        },
      ),
    );
  }

  /// Light mod teması.
  static ThemeData get light => _build(_lightColorScheme);

  /// Dark mod teması.
  static ThemeData get dark => _build(_darkColorScheme);
}
