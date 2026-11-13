import 'dart:convert';

/// A parsed SDUI payload, in the same shape the playground edits:
///
/// ```json
/// { "version": 1, "screen": { "background": "#f5f3ff", "stagger": 70, "children": [ ... ] },
///   "screens": { "loans": { "children": [ ... ] } } }
/// ```
///
/// Components stay as JSON maps: the renderer reads them, so a field the app
/// doesn't know about is simply ignored instead of failing the whole payload.
class SduiPayload {
  SduiPayload({required this.version, required this.screen, this.screens = const {}, this.raw = const {}});

  final int version;
  final SduiScreen screen;
  final Map<String, SduiScreen> screens;
  final Map<String, dynamic> raw;

  /// "home" is [screen]; the other tabs live in [screens] by id.
  SduiScreen? screenById(String id) => id == 'home' ? screen : screens[id];

  /// The tab bar always comes from the home screen and stays put across tabs.
  Map<String, dynamic>? get tabbar {
    for (final c in screen.children) {
      if (c['type'] == 'tabbar') return c;
    }
    return null;
  }

  static SduiPayload parse(String source) {
    final Object? json;
    try {
      json = jsonDecode(source);
    } on FormatException catch (e) {
      throw SduiFormatException('Invalid JSON: ${e.message}');
    }
    return fromJson(json);
  }

  static SduiPayload fromJson(Object? json) {
    if (json is! Map<String, dynamic>) throw const SduiFormatException(SduiFormatException.shape);
    final screen = SduiScreen.fromJson(json['screen']);
    if (screen == null) throw const SduiFormatException(SduiFormatException.shape);
    final screens = <String, SduiScreen>{};
    final others = json['screens'];
    if (others is Map<String, dynamic>) {
      others.forEach((id, value) {
        final s = SduiScreen.fromJson(value);
        if (s != null) screens[id] = s;
      });
    }
    final version = json['version'];
    return SduiPayload(version: version is int ? version : 1, screen: screen, screens: screens, raw: json);
  }
}

class SduiScreen {
  SduiScreen({required this.children, this.background, this.stagger = 0});

  final List<Map<String, dynamic>> children;
  final String? background;

  /// Delay between each component's entry animation, in milliseconds.
  final int stagger;

  static SduiScreen? fromJson(Object? json) {
    if (json is! Map<String, dynamic>) return null;
    final children = json['children'];
    if (children is! List) return null;
    final stagger = json['stagger'];
    return SduiScreen(
      children: children.whereType<Map<String, dynamic>>().toList(),
      background: json['background'] is String ? json['background'] as String : null,
      stagger: stagger is num ? stagger.toInt().clamp(0, 400) : 0,
    );
  }
}

class SduiFormatException implements Exception {
  const SduiFormatException(this.message);

  static const shape = 'Expected { "screen": { "children": [ ... ] } }';

  final String message;

  @override
  String toString() => message;
}
