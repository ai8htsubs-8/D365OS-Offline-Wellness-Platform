import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Semantic materials for the debug Spatial Glass Home prototype.
/// Foreground colors are paired with each surface so fallback materials stay
/// readable when blur is unavailable.
@immutable
final class SpatialGlassTokens {
  const SpatialGlassTokens({
    required this.ambientBackground,
    required this.commandGlassBackground,
    required this.commandGlassBorder,
    required this.commandGlassPrimaryText,
    required this.commandGlassSecondaryText,
    required this.commandGlassAccent,
    required this.commandGlassIcon,
    required this.actionGlassBackground,
    required this.actionGlassBorder,
    required this.actionGlassPrimaryText,
    required this.actionGlassSecondaryText,
    required this.actionGlassAccent,
    required this.actionGlassIcon,
    required this.informationGlassBackground,
    required this.informationGlassBorder,
    required this.informationGlassPrimaryText,
    required this.informationGlassSecondaryText,
    required this.informationGlassAccent,
    required this.informationGlassIcon,
    required this.navigationGlassBackground,
    required this.navigationGlassBorder,
    required this.navigationGlassSelected,
    required this.navigationGlassUnselected,
    required this.navigationGlassPrimaryText,
    required this.attentionGlassBackground,
    required this.attentionGlassBorder,
    required this.attentionGlassForeground,
    required this.attentionGlassAccent,
    required this.shadow,
    required this.blurCommand,
    required this.blurAction,
    required this.blurShared,
    this.reducedTransparency = false,
  });

  final Color ambientBackground;
  final Color commandGlassBackground;
  final Color commandGlassBorder;
  final Color commandGlassPrimaryText;
  final Color commandGlassSecondaryText;
  final Color commandGlassAccent;
  final Color commandGlassIcon;
  final Color actionGlassBackground;
  final Color actionGlassBorder;
  final Color actionGlassPrimaryText;
  final Color actionGlassSecondaryText;
  final Color actionGlassAccent;
  final Color actionGlassIcon;
  final Color informationGlassBackground;
  final Color informationGlassBorder;
  final Color informationGlassPrimaryText;
  final Color informationGlassSecondaryText;
  final Color informationGlassAccent;
  final Color informationGlassIcon;
  final Color navigationGlassBackground;
  final Color navigationGlassBorder;
  final Color navigationGlassSelected;
  final Color navigationGlassUnselected;
  final Color navigationGlassPrimaryText;
  final Color attentionGlassBackground;
  final Color attentionGlassBorder;
  final Color attentionGlassForeground;
  final Color attentionGlassAccent;
  final Color shadow;
  final double blurCommand;
  final double blurAction;
  final double blurShared;
  final bool reducedTransparency;

  static const light = SpatialGlassTokens(
    ambientBackground: Color(0xFF102E29),
    commandGlassBackground: Color(0xE6143C34),
    commandGlassBorder: Color(0x80E8F4EE),
    commandGlassPrimaryText: Color(0xFFF9F6F1),
    commandGlassSecondaryText: Color(0xFFD4E3DC),
    commandGlassAccent: Color(0xFFF0B96D),
    commandGlassIcon: Color(0xFFF9F6F1),
    actionGlassBackground: Color(0xF2FFF9F0),
    actionGlassBorder: Color(0xB5D6C7B4),
    actionGlassPrimaryText: Color(0xFF171A18),
    actionGlassSecondaryText: Color(0xFF58615B),
    actionGlassAccent: Color(0xFF0F594A),
    actionGlassIcon: Color(0xFF0F594A),
    informationGlassBackground: Color(0xF0FFF9F0),
    informationGlassBorder: Color(0xB5D6C7B4),
    informationGlassPrimaryText: Color(0xFF171A18),
    informationGlassSecondaryText: Color(0xFF58615B),
    informationGlassAccent: Color(0xFF9A6C2F),
    informationGlassIcon: Color(0xFF0F594A),
    navigationGlassBackground: Color(0xF20B2924),
    navigationGlassBorder: Color(0x80DDEBE4),
    navigationGlassSelected: Color(0xFFC29A61),
    navigationGlassUnselected: Color(0xFFDCE7E2),
    navigationGlassPrimaryText: Color(0xFFF9F6F1),
    attentionGlassBackground: Color(0xF5F3E4D1),
    attentionGlassBorder: Color(0xFFC77A28),
    attentionGlassForeground: Color(0xFF25251F),
    attentionGlassAccent: Color(0xFF9A5A1A),
    shadow: Color(0x55051613),
    blurCommand: 7,
    blurAction: 11,
    blurShared: 9,
  );

  static const dark = SpatialGlassTokens(
    ambientBackground: Color(0xFF071612),
    commandGlassBackground: Color(0xE6112922),
    commandGlassBorder: Color(0x806B8D80),
    commandGlassPrimaryText: Color(0xFFF9F6F1),
    commandGlassSecondaryText: Color(0xFFB8CCC2),
    commandGlassAccent: Color(0xFFE0B878),
    commandGlassIcon: Color(0xFFF9F6F1),
    actionGlassBackground: Color(0xF21A3930),
    actionGlassBorder: Color(0x806B8D80),
    actionGlassPrimaryText: Color(0xFFF9F6F1),
    actionGlassSecondaryText: Color(0xFFB8CCC2),
    actionGlassAccent: Color(0xFF74B9A4),
    actionGlassIcon: Color(0xFFBFE8D8),
    informationGlassBackground: Color(0xF2163029),
    informationGlassBorder: Color(0x806B8D80),
    informationGlassPrimaryText: Color(0xFFF9F6F1),
    informationGlassSecondaryText: Color(0xFFB8CCC2),
    informationGlassAccent: Color(0xFFE0B878),
    informationGlassIcon: Color(0xFFBFE8D8),
    navigationGlassBackground: Color(0xF2071D18),
    navigationGlassBorder: Color(0x805A776B),
    navigationGlassSelected: Color(0xFFE0B878),
    navigationGlassUnselected: Color(0xFFB8CCC2),
    navigationGlassPrimaryText: Color(0xFFF9F6F1),
    attentionGlassBackground: Color(0xF53A2B1B),
    attentionGlassBorder: Color(0xFFE0A15A),
    attentionGlassForeground: Color(0xFFFFF3DE),
    attentionGlassAccent: Color(0xFFFFC77E),
    shadow: Color(0x99000000),
    blurCommand: 7,
    blurAction: 11,
    blurShared: 9,
  );

  // Compatibility aliases for depth-only callers.
  Color get ambient => ambientBackground;
  Color get informational => informationGlassBackground;
  Color get interactive => navigationGlassBackground;
  Color get priority => actionGlassBackground;
  Color get modal => commandGlassBackground;
  Color get edgeHighlight => commandGlassBorder;
  double get blurDepth1 => blurCommand;
  double get blurDepth2 => blurShared;
  double get blurDepth3 => blurAction;

  SpatialGlassTokens copyWith({bool? reducedTransparency}) =>
      SpatialGlassTokens(
        ambientBackground: ambientBackground,
        commandGlassBackground: commandGlassBackground,
        commandGlassBorder: commandGlassBorder,
        commandGlassPrimaryText: commandGlassPrimaryText,
        commandGlassSecondaryText: commandGlassSecondaryText,
        commandGlassAccent: commandGlassAccent,
        commandGlassIcon: commandGlassIcon,
        actionGlassBackground: actionGlassBackground,
        actionGlassBorder: actionGlassBorder,
        actionGlassPrimaryText: actionGlassPrimaryText,
        actionGlassSecondaryText: actionGlassSecondaryText,
        actionGlassAccent: actionGlassAccent,
        actionGlassIcon: actionGlassIcon,
        informationGlassBackground: informationGlassBackground,
        informationGlassBorder: informationGlassBorder,
        informationGlassPrimaryText: informationGlassPrimaryText,
        informationGlassSecondaryText: informationGlassSecondaryText,
        informationGlassAccent: informationGlassAccent,
        informationGlassIcon: informationGlassIcon,
        navigationGlassBackground: navigationGlassBackground,
        navigationGlassBorder: navigationGlassBorder,
        navigationGlassSelected: navigationGlassSelected,
        navigationGlassUnselected: navigationGlassUnselected,
        navigationGlassPrimaryText: navigationGlassPrimaryText,
        attentionGlassBackground: attentionGlassBackground,
        attentionGlassBorder: attentionGlassBorder,
        attentionGlassForeground: attentionGlassForeground,
        attentionGlassAccent: attentionGlassAccent,
        shadow: shadow,
        blurCommand: blurCommand,
        blurAction: blurAction,
        blurShared: blurShared,
        reducedTransparency: reducedTransparency ?? this.reducedTransparency,
      );
}

@immutable
final class SpatialGlassThemeExtension
    extends ThemeExtension<SpatialGlassThemeExtension> {
  const SpatialGlassThemeExtension(this.tokens);

  final SpatialGlassTokens tokens;

  static const light = SpatialGlassThemeExtension(SpatialGlassTokens.light);
  static const dark = SpatialGlassThemeExtension(SpatialGlassTokens.dark);

  @override
  SpatialGlassThemeExtension copyWith({SpatialGlassTokens? tokens}) =>
      SpatialGlassThemeExtension(tokens ?? this.tokens);

  @override
  SpatialGlassThemeExtension lerp(
    covariant ThemeExtension<SpatialGlassThemeExtension>? other,
    double t,
  ) {
    if (other is! SpatialGlassThemeExtension) return this;
    return t < 0.5 ? this : other;
  }
}

double _linearChannel(double value) {
  final normalized = value;
  return normalized <= 0.03928
      ? normalized / 12.92
      : math.pow((normalized + 0.055) / 1.055, 2.4).toDouble();
}

/// WCAG relative luminance contrast ratio for semantic token tests.
double spatialGlassContrastRatio(Color foreground, Color background) {
  final foregroundLuminance =
      0.2126 * _linearChannel(foreground.r) +
      0.7152 * _linearChannel(foreground.g) +
      0.0722 * _linearChannel(foreground.b);
  final backgroundLuminance =
      0.2126 * _linearChannel(background.r) +
      0.7152 * _linearChannel(background.g) +
      0.0722 * _linearChannel(background.b);
  final lighter = foregroundLuminance > backgroundLuminance
      ? foregroundLuminance
      : backgroundLuminance;
  final darker = foregroundLuminance > backgroundLuminance
      ? backgroundLuminance
      : foregroundLuminance;
  return (lighter + 0.05) / (darker + 0.05);
}

final class SpatialGlassInstrumentation {
  SpatialGlassInstrumentation._();

  static const int maxBlurLayers = 3;
  static int buildCount = 0;
  static int providerRebuildCount = 0;
  static int blurLayerCount = 0;

  static void reset() {
    buildCount = 0;
    blurLayerCount = 0;
  }

  static void markBuild() => buildCount++;
  static void markProviderRebuild() => providerRebuildCount++;

  static bool markBlurLayer() {
    if (blurLayerCount >= maxBlurLayers) return false;
    blurLayerCount++;
    return true;
  }
}
