import 'package:flutter/material.dart';

/// Colours from the payload are only trusted when they are plain hex.
Color? parseHex(Object? value) {
  if (value is! String) return null;
  final match = RegExp(r'^#([0-9a-fA-F]{3}|[0-9a-fA-F]{6}|[0-9a-fA-F]{8})$').firstMatch(value);
  if (match == null) return null;
  var hex = match.group(1)!;
  if (hex.length == 3) hex = hex.split('').map((c) => '$c$c').join();
  if (hex.length == 6) hex = 'ff$hex';
  // #rrggbbaa from CSS becomes aarrggbb for Flutter
  if (hex.length == 8 && value.length == 9) hex = hex.substring(6) + hex.substring(0, 6);
  return Color(int.parse(hex, radix: 16));
}

/// `"colors": ["#6d28d9", "#c026d3"]` as a 135° gradient, like the playground.
LinearGradient sduiGradient(Object? colors, Color fallback) {
  final list = colors is List ? colors : [colors];
  final a = parseHex(list.isNotEmpty ? list[0] : null) ?? fallback;
  final b = parseHex(list.length > 1 ? list[1] : null) ?? a;
  return LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [a, b]);
}

/// The light background from the payload, pulled towards near-black in dark
/// mode so each app theme keeps a hint of its colour.
Color screenBackground(String? hex, Brightness brightness) {
  final light = parseHex(hex) ?? Colors.white;
  if (brightness == Brightness.light) return light;
  const base = Color(0xFF111114);
  return Color.lerp(base, light, 0.1)!;
}

/// Surface colours for cards and text, in light and dark (iOS-like greys).
class SduiPalette {
  const SduiPalette._({
    required this.card,
    required this.tile,
    required this.text,
    required this.muted,
    required this.label,
    required this.divider,
    required this.link,
    required this.positive,
    required this.ink,
    required this.onInk,
    required this.chip,
  });

  final Color card;
  final Color tile;
  final Color text;
  final Color muted;
  final Color label;
  final Color divider;
  final Color link;
  final Color positive;

  /// The solid button and countdown background, and the text on it.
  final Color ink;
  final Color onInk;
  final Color chip;

  static const light = SduiPalette._(
    card: Color(0xCCFFFFFF),
    tile: Color(0xFFF4F5F8),
    text: Color(0xFF1C1B19),
    muted: Color(0xFF8A8A8E),
    label: Color(0xFF3A3A3C),
    divider: Color(0x0F000000),
    link: Color(0xFF007AFF),
    positive: Color(0xFF34C759),
    ink: Color(0xFF1C1B19),
    onInk: Colors.white,
    chip: Color(0x0F000000),
  );

  static const dark = SduiPalette._(
    card: Color(0xD12C2C2E),
    tile: Color(0xFF3A3A3C),
    text: Color(0xFFF2F2F7),
    muted: Color(0xFF8E8E93),
    label: Color(0xFFD1D1D6),
    divider: Color(0x14FFFFFF),
    link: Color(0xFF0A84FF),
    positive: Color(0xFF30D158),
    ink: Color(0xFFF2F2F7),
    onInk: Colors.black,
    chip: Color(0x1AFFFFFF),
  );

  static SduiPalette of(BuildContext context) => Theme.of(context).brightness == Brightness.dark ? dark : light;
}
