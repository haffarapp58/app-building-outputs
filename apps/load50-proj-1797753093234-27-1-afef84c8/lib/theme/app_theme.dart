import 'package:flutter/material.dart';

@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.success,
    required this.successContainer,
    required this.onSuccessContainer,
    required this.streak,
    required this.streakContainer,
    required this.onStreakContainer,
  });

  final Color success;
  final Color successContainer;
  final Color onSuccessContainer;
  final Color streak;
  final Color streakContainer;
  final Color onStreakContainer;

  static const light = AppColors(
    success: Color(0xFF2E6B3C),
    successContainer: Color(0xFFD7F2DC),
    onSuccessContainer: Color(0xFF0D3A18),
    streak: Color(0xFF8A5300),
    streakContainer: Color(0xFFFFE0A6),
    onStreakContainer: Color(0xFF2D1B00),
  );

  static const dark = AppColors(
    success: Color(0xFF8BD99A),
    successContainer: Color(0xFF1B4226),
    onSuccessContainer: Color(0xFFC7F2CE),
    streak: Color(0xFFFFC65C),
    streakContainer: Color(0xFF4B3500),
    onStreakContainer: Color(0xFFFFE9B8),
  );

  @override
  AppColors copyWith({
    Color? success,
    Color? successContainer,
    Color? onSuccessContainer,
    Color? streak,
    Color? streakContainer,
    Color? onStreakContainer,
  }) {
    return AppColors(
      success: success ?? this.success,
      successContainer: successContainer ?? this.successContainer,
      onSuccessContainer: onSuccessContainer ?? this.onSuccessContainer,
      streak: streak ?? this.streak,
      streakContainer: streakContainer ?? this.streakContainer,
      onStreakContainer: onStreakContainer ?? this.onStreakContainer,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) {
      return this;
    }
    return AppColors(
      success: Color.lerp(success, other.success, t)!,
      successContainer:
          Color.lerp(successContainer, other.successContainer, t)!,
      onSuccessContainer:
          Color.lerp(onSuccessContainer, other.onSuccessContainer, t)!,
      streak: Color.lerp(streak, other.streak, t)!,
      streakContainer: Color.lerp(streakContainer, other.streakContainer, t)!,
      onStreakContainer:
          Color.lerp(onStreakContainer, other.onStreakContainer, t)!,
    );
  }
}

const Color _seed = Color(0xFF2F6F63);

ThemeData buildLightTheme() {
  final scheme =
      ColorScheme.fromSeed(seedColor: _seed, brightness: Brightness.light);
  return _baseTheme(scheme, AppColors.light);
}

ThemeData buildDarkTheme() {
  final scheme =
      ColorScheme.fromSeed(seedColor: _seed, brightness: Brightness.dark);
  return _baseTheme(scheme, AppColors.dark);
}

ThemeData _baseTheme(ColorScheme scheme, AppColors colors) {
  final base = ThemeData(useMaterial3: true, colorScheme: scheme);

  return base.copyWith(
    scaffoldBackgroundColor: scheme.surface,
    extensions: [colors],
    appBarTheme: AppBarTheme(
      backgroundColor: scheme.surface,
      foregroundColor: scheme.onSurface,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      centerTitle: false,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: scheme.surfaceContainer,
      indicatorColor: scheme.secondaryContainer,
      surfaceTintColor: Colors.transparent,
      height: 76,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle:
            base.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: scheme.surfaceContainerHighest,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: scheme.primary, width: 2),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    dividerTheme: DividerThemeData(color: scheme.outlineVariant, space: 1),
  );
}
