import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'spatial_glass_theme.dart';

final class IvoryColors {
  const IvoryColors._();

  static const Color canvas = Color(0xFFF2EEE6);
  static const Color raisedSurface = Color(0xFFFFFCF7);
  static const Color deepForest = Color(0xFF102E29);
  static const Color primaryText = Color(0xFF171A18);
  static const Color graphite = Color(0xFF686E69);
  static const Color emerald = Color(0xFF0F594A);
  static const Color champagneBronze = Color(0xFFC29A61);
  static const Color mineralMist = Color(0xFFDCE7E2);
  static const Color amber = Color(0xFFC77A28);
  static const Color crimson = Color(0xFFA6403B);
  static const Color warmDivider = Color(0xFFD8D1C5);
  static const Color ivory = Color(0xFFF9F6F1);
  static const Color darkCanvas = Color(0xFF0B201C);
  static const Color darkRaised = Color(0xFF14302A);
}

final class AppColors {
  const AppColors._();

  static const Color brand = IvoryColors.emerald;
  static const Color ink = IvoryColors.primaryText;
  static const Color surface = IvoryColors.canvas;
  static const Color neutral = IvoryColors.graphite;
  static const Color information = IvoryColors.deepForest;
  static const Color warning = IvoryColors.amber;
  static const Color danger = IvoryColors.crimson;
  static const Color success = IvoryColors.emerald;
}

final class AppSpacing {
  const AppSpacing._();

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;
}

final class IvoryRadius {
  const IvoryRadius._();

  static const double compact = 10;
  static const double major = 16;
}

final class AppRadius {
  const AppRadius._();

  static const double sm = IvoryRadius.compact;
  static const double md = IvoryRadius.major;
  static const double lg = 24;
}

final class AppElevation {
  const AppElevation._();

  static const double none = 0;
  static const double sm = 1;
  static const double md = 2;
  static const double lg = 4;
}

final class AppIconSizes {
  const AppIconSizes._();

  static const double sm = 18;
  static const double md = 24;
  static const double lg = 32;
}

final class AppDurations {
  const AppDurations._();

  static const Duration fast = Duration(milliseconds: 150);
  static const Duration normal = Duration(milliseconds: 250);
  static const Duration slow = Duration(milliseconds: 400);
}

final class AppTypography {
  const AppTypography._();

  static const String displayFamily = 'Sora';
  static const String bodyFamily = 'Inter';
  static const String fontFamily = bodyFamily;

  static TextTheme textTheme(Color color) {
    return TextTheme(
      headlineMedium: TextStyle(
        fontFamily: displayFamily,
        fontSize: 28,
        fontWeight: FontWeight.w600,
        color: color,
        height: 1.12,
      ),
      headlineSmall: TextStyle(
        fontFamily: displayFamily,
        fontSize: 24,
        fontWeight: FontWeight.w600,
        color: color,
        height: 1.16,
      ),
      titleLarge: TextStyle(
        fontFamily: displayFamily,
        fontSize: 22,
        fontWeight: FontWeight.w600,
        color: color,
        height: 1.2,
      ),
      titleMedium: TextStyle(
        fontFamily: bodyFamily,
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: color,
        height: 1.25,
      ),
      titleSmall: TextStyle(
        fontFamily: bodyFamily,
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: color,
        height: 1.25,
      ),
      bodyLarge: TextStyle(
        fontFamily: bodyFamily,
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: color,
        height: 1.4,
      ),
      bodyMedium: TextStyle(
        fontFamily: bodyFamily,
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: color,
        height: 1.35,
      ),
      bodySmall: TextStyle(
        fontFamily: bodyFamily,
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: color,
        height: 1.3,
      ),
      labelLarge: TextStyle(
        fontFamily: bodyFamily,
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: color,
        height: 1.2,
      ),
      labelMedium: TextStyle(
        fontFamily: bodyFamily,
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: color,
        height: 1.2,
      ),
    );
  }
}

final class D365ThemeExtension extends ThemeExtension<D365ThemeExtension> {
  const D365ThemeExtension({
    required this.canvas,
    required this.raisedSurface,
    required this.deepForest,
    required this.primaryText,
    required this.graphite,
    required this.emerald,
    required this.champagneBronze,
    required this.mineralMist,
    required this.attentionAmber,
    required this.criticalCrimson,
    required this.warmDivider,
  });

  final Color canvas;
  final Color raisedSurface;
  final Color deepForest;
  final Color primaryText;
  final Color graphite;
  final Color emerald;
  final Color champagneBronze;
  final Color mineralMist;
  final Color attentionAmber;
  final Color criticalCrimson;
  final Color warmDivider;

  static const D365ThemeExtension light = D365ThemeExtension(
    canvas: IvoryColors.canvas,
    raisedSurface: IvoryColors.raisedSurface,
    deepForest: IvoryColors.deepForest,
    primaryText: IvoryColors.primaryText,
    graphite: IvoryColors.graphite,
    emerald: IvoryColors.emerald,
    champagneBronze: IvoryColors.champagneBronze,
    mineralMist: IvoryColors.mineralMist,
    attentionAmber: IvoryColors.amber,
    criticalCrimson: IvoryColors.crimson,
    warmDivider: IvoryColors.warmDivider,
  );

  static const D365ThemeExtension dark = D365ThemeExtension(
    canvas: IvoryColors.darkCanvas,
    raisedSurface: IvoryColors.darkRaised,
    deepForest: IvoryColors.deepForest,
    primaryText: IvoryColors.ivory,
    graphite: Color(0xFFB8C4BD),
    emerald: Color(0xFF74B9A4),
    champagneBronze: Color(0xFFE0B878),
    mineralMist: Color(0xFFB6CCC3),
    attentionAmber: Color(0xFFE0A15A),
    criticalCrimson: Color(0xFFE18B83),
    warmDivider: Color(0xFF355148),
  );

  @override
  D365ThemeExtension copyWith({
    Color? canvas,
    Color? raisedSurface,
    Color? deepForest,
    Color? primaryText,
    Color? graphite,
    Color? emerald,
    Color? champagneBronze,
    Color? mineralMist,
    Color? attentionAmber,
    Color? criticalCrimson,
    Color? warmDivider,
  }) {
    return D365ThemeExtension(
      canvas: canvas ?? this.canvas,
      raisedSurface: raisedSurface ?? this.raisedSurface,
      deepForest: deepForest ?? this.deepForest,
      primaryText: primaryText ?? this.primaryText,
      graphite: graphite ?? this.graphite,
      emerald: emerald ?? this.emerald,
      champagneBronze: champagneBronze ?? this.champagneBronze,
      mineralMist: mineralMist ?? this.mineralMist,
      attentionAmber: attentionAmber ?? this.attentionAmber,
      criticalCrimson: criticalCrimson ?? this.criticalCrimson,
      warmDivider: warmDivider ?? this.warmDivider,
    );
  }

  @override
  D365ThemeExtension lerp(covariant D365ThemeExtension? other, double t) {
    if (other == null) return this;
    return D365ThemeExtension(
      canvas: Color.lerp(canvas, other.canvas, t)!,
      raisedSurface: Color.lerp(raisedSurface, other.raisedSurface, t)!,
      deepForest: Color.lerp(deepForest, other.deepForest, t)!,
      primaryText: Color.lerp(primaryText, other.primaryText, t)!,
      graphite: Color.lerp(graphite, other.graphite, t)!,
      emerald: Color.lerp(emerald, other.emerald, t)!,
      champagneBronze: Color.lerp(champagneBronze, other.champagneBronze, t)!,
      mineralMist: Color.lerp(mineralMist, other.mineralMist, t)!,
      attentionAmber: Color.lerp(attentionAmber, other.attentionAmber, t)!,
      criticalCrimson: Color.lerp(criticalCrimson, other.criticalCrimson, t)!,
      warmDivider: Color.lerp(warmDivider, other.warmDivider, t)!,
    );
  }
}

final class AppTheme {
  const AppTheme._();

  static ThemeData get light => _build(
    brightness: Brightness.light,
    scheme: const ColorScheme.light(
      primary: IvoryColors.emerald,
      onPrimary: IvoryColors.ivory,
      primaryContainer: IvoryColors.mineralMist,
      onPrimaryContainer: IvoryColors.deepForest,
      secondary: IvoryColors.champagneBronze,
      onSecondary: IvoryColors.deepForest,
      secondaryContainer: Color(0xFFF0E2CC),
      onSecondaryContainer: IvoryColors.deepForest,
      tertiary: IvoryColors.graphite,
      onTertiary: IvoryColors.ivory,
      tertiaryContainer: Color(0xFFE2E7E2),
      onTertiaryContainer: IvoryColors.deepForest,
      error: IvoryColors.crimson,
      onError: IvoryColors.ivory,
      errorContainer: Color(0xFFF1DAD4),
      onErrorContainer: Color(0xFF5D1715),
      surface: IvoryColors.canvas,
      onSurface: IvoryColors.primaryText,
      surfaceContainerLowest: IvoryColors.raisedSurface,
      surfaceContainerLow: Color(0xFFF8F3EC),
      surfaceContainer: Color(0xFFEFE9E0),
      surfaceContainerHigh: Color(0xFFE8E1D7),
      surfaceContainerHighest: Color(0xFFDED6CB),
      onSurfaceVariant: IvoryColors.graphite,
      outline: IvoryColors.warmDivider,
      outlineVariant: IvoryColors.warmDivider,
      inverseSurface: IvoryColors.deepForest,
      onInverseSurface: IvoryColors.ivory,
      inversePrimary: Color(0xFF9AD0BC),
      scrim: Colors.black,
      shadow: Colors.black,
    ),
    extension: D365ThemeExtension.light,
  );

  static ThemeData get dark => _build(
    brightness: Brightness.dark,
    scheme: const ColorScheme.dark(
      primary: Color(0xFF74B9A4),
      onPrimary: IvoryColors.deepForest,
      primaryContainer: Color(0xFF1C4A3E),
      onPrimaryContainer: Color(0xFFB9E5D5),
      secondary: Color(0xFFE0B878),
      onSecondary: IvoryColors.deepForest,
      secondaryContainer: Color(0xFF5C4627),
      onSecondaryContainer: Color(0xFFFFDFA9),
      tertiary: Color(0xFFB8C4BD),
      onTertiary: IvoryColors.deepForest,
      tertiaryContainer: Color(0xFF34443D),
      onTertiaryContainer: Color(0xFFD4E5DC),
      error: Color(0xFFE18B83),
      onError: Color(0xFF4C0B0A),
      errorContainer: Color(0xFF74201D),
      onErrorContainer: Color(0xFFFFDAD5),
      surface: IvoryColors.darkCanvas,
      onSurface: IvoryColors.ivory,
      surfaceContainerLowest: Color(0xFF071612),
      surfaceContainerLow: IvoryColors.darkRaised,
      surfaceContainer: Color(0xFF1A3A32),
      surfaceContainerHigh: Color(0xFF23443A),
      surfaceContainerHighest: Color(0xFF2B4D42),
      onSurfaceVariant: Color(0xFFB8C4BD),
      outline: Color(0xFF567067),
      outlineVariant: Color(0xFF355148),
      inverseSurface: IvoryColors.ivory,
      onInverseSurface: IvoryColors.deepForest,
      inversePrimary: IvoryColors.emerald,
      scrim: Colors.black,
      shadow: Colors.black,
    ),
    extension: D365ThemeExtension.dark,
  );

  static ThemeData _build({
    required Brightness brightness,
    required ColorScheme scheme,
    required D365ThemeExtension extension,
  }) {
    final dark = brightness == Brightness.dark;
    final text = AppTypography.textTheme(scheme.onSurface);
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      fontFamily: AppTypography.bodyFamily,
      scaffoldBackgroundColor: scheme.surface,
      textTheme: text,
      extensions: <ThemeExtension<dynamic>>[
        extension,
        dark
            ? SpatialGlassThemeExtension.dark
            : SpatialGlassThemeExtension.light,
      ],
      appBarTheme: AppBarTheme(
        backgroundColor: dark ? scheme.surface : IvoryColors.canvas,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: text.titleLarge,
        systemOverlayStyle: dark
            ? SystemUiOverlayStyle.light.copyWith(
                statusBarColor: scheme.surface,
                systemNavigationBarColor: scheme.surface,
              )
            : SystemUiOverlayStyle.dark.copyWith(
                statusBarColor: IvoryColors.canvas,
                systemNavigationBarColor: IvoryColors.canvas,
              ),
      ),
      cardTheme: CardThemeData(
        elevation: 1,
        shadowColor: Colors.black.withValues(alpha: 0.05),
        color: scheme.surfaceContainerLow,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(IvoryRadius.major),
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 68,
        elevation: 1,
        backgroundColor: IvoryColors.deepForest,
        indicatorColor: dark
            ? const Color(0xFF2D6957)
            : IvoryColors.champagneBronze.withValues(alpha: 0.24),
        labelTextStyle: WidgetStatePropertyAll(
          text.labelMedium?.copyWith(
            color: dark ? IvoryColors.mineralMist : IvoryColors.ivory,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected
                ? (dark ? IvoryColors.ivory : IvoryColors.champagneBronze)
                : IvoryColors.mineralMist,
            size: AppIconSizes.md,
          );
        }),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: dark
            ? scheme.surfaceContainerLow
            : IvoryColors.raisedSurface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(IvoryRadius.compact),
          borderSide: BorderSide(color: scheme.outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(IvoryRadius.compact),
          borderSide: BorderSide(color: scheme.outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(IvoryRadius.compact),
          borderSide: BorderSide(color: scheme.primary, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.md,
        ),
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant,
        thickness: 1,
        space: AppSpacing.md,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          minimumSize: const Size(48, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(IvoryRadius.compact),
          ),
          textStyle: text.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 48),
          foregroundColor: scheme.primary,
          side: BorderSide(color: scheme.primary),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(IvoryRadius.compact),
          ),
          textStyle: text.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 48),
          foregroundColor: scheme.primary,
          textStyle: text.labelLarge,
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: scheme.surfaceContainer,
        selectedColor: scheme.secondaryContainer,
        side: BorderSide(color: scheme.outlineVariant),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(IvoryRadius.compact),
        ),
        labelStyle: text.labelMedium,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: scheme.primary,
        linearTrackColor: scheme.surfaceContainerHighest,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: IvoryColors.deepForest,
        contentTextStyle: text.bodyMedium?.copyWith(color: IvoryColors.ivory),
        actionTextColor: IvoryColors.champagneBronze,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(IvoryRadius.compact),
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
