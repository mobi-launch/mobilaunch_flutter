import 'package:material_ui/material_ui.dart';

import 'app_config.dart';

abstract final class AppColors {
  static const black = Color(0xFF090C0A);
  static const offWhite = Color(0xFFFAFBFA);

  /// The accent on black.
  static const green = Color(0xFF49D063);

  /// The accent on off-white, where the brighter green is hard to read.
  static const darkGreen = Color(0xFF116A2C);
}

abstract final class AppTheme {
  static final light = _theme(
    ColorScheme.fromSeed(seedColor: AppColors.darkGreen).copyWith(
      primary: AppColors.darkGreen,
      onPrimary: AppColors.offWhite,
      surface: AppColors.offWhite,
      onSurface: AppColors.black,
      onSurfaceVariant: const Color(0xFF4A4E4B),
      surfaceContainerLow: Colors.white,
      surfaceContainer: Colors.white,
      surfaceContainerHigh: const Color(0xFFF0F2F0),
      surfaceContainerHighest: const Color(0xFFF0F2F0),
      outline: const Color(0xFFC5C8C6),
      outlineVariant: const Color(0xFFE0E2E0),
    ),
  );

  static final dark = _theme(
    ColorScheme.fromSeed(
      seedColor: AppColors.green,
      brightness: Brightness.dark,
    ).copyWith(
      primary: AppColors.green,
      onPrimary: AppColors.black,
      surface: AppColors.black,
      onSurface: AppColors.offWhite,
      onSurfaceVariant: const Color(0xFFB2B5B2),
      surfaceContainerLow: const Color(0xFF121512),
      surfaceContainer: const Color(0xFF121512),
      surfaceContainerHigh: const Color(0xFF1D201D),
      surfaceContainerHighest: const Color(0xFF1D201D),
      outline: const Color(0xFF3C413D),
      outlineVariant: const Color(0xFF262A27),
    ),
  );

  static ThemeData _theme(ColorScheme colors) {
    final base = ThemeData(colorScheme: colors, fontFamily: 'Inter');
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppConfig.borderRadius),
    );
    const buttonSize = Size(64, 52);

    TextStyle? heading(TextStyle? style) => style?.copyWith(
      fontFamily: 'Familjen Grotesk',
      fontWeight: FontWeight.w500,
      letterSpacing: -0.5,
    );

    // The sizes come from Material. Its letter spacing is made for another font.
    final text = Typography.material2021().englishLike
        .merge(base.textTheme)
        .apply(letterSpacingFactor: 0);
    return base.copyWith(
      textTheme: text.copyWith(
        displayLarge: heading(text.displayLarge),
        displayMedium: heading(text.displayMedium),
        displaySmall: heading(text.displaySmall),
        headlineLarge: heading(text.headlineLarge),
        headlineMedium: heading(text.headlineMedium),
        headlineSmall: heading(text.headlineSmall),
        titleLarge: heading(text.titleLarge),
      ),
      appBarTheme: AppBarThemeData(
        backgroundColor: colors.surface,
        scrolledUnderElevation: 0,
        titleTextStyle: heading(text.titleLarge),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: shape.copyWith(side: BorderSide(color: colors.outlineVariant)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(minimumSize: buttonSize, shape: shape),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: buttonSize,
          shape: shape,
          foregroundColor: colors.onSurface,
        ),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConfig.borderRadius),
        ),
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
