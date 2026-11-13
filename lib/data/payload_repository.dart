import 'dart:convert';
import 'dart:io' show ZLibDecoder;

import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../sdui/sdui_payload.dart';

/// One bundled playground preset: an app theme and a scenario.
class PresetRef {
  const PresetRef({required this.theme, required this.preset, required this.file});

  final String theme;
  final String preset;
  final String file;

  factory PresetRef.fromJson(Map<String, dynamic> json) =>
      PresetRef(theme: json['theme'] as String, preset: json['preset'] as String, file: json['file'] as String);
}

/// Where the payload on screen came from.
enum PayloadOrigin { bundled, network, cache }

class LoadedPayload {
  const LoadedPayload(this.payload, this.origin, this.label, {this.notice});

  final SduiPayload payload;
  final PayloadOrigin origin;
  final String label;

  /// Set when the app fell back to a copy it already had.
  final String? notice;
}

/// Loads payloads the way a production app would: from a URL, keeping the
/// last good copy on the device, with the bundled presets as the floor so the
/// screen is never blank.
class PayloadRepository {
  PayloadRepository({http.Client? client, AssetBundle? bundle})
    : _client = client ?? http.Client(),
      _bundle = bundle ?? rootBundle;

  final http.Client _client;
  final AssetBundle _bundle;

  static const _cacheKey = 'sdui.lastPayload';
  static const _cacheLabelKey = 'sdui.lastPayloadLabel';
  static const _assets = 'assets/payloads';

  Future<List<PresetRef>> presets() async {
    final index = jsonDecode(await _bundle.loadString('$_assets/index.json')) as List;
    return index.cast<Map<String, dynamic>>().map(PresetRef.fromJson).toList();
  }

  Future<LoadedPayload> bundled(PresetRef ref) async {
    final source = await _bundle.loadString('$_assets/${ref.file}');
    return LoadedPayload(SduiPayload.parse(source), PayloadOrigin.bundled, '${ref.theme} · ${ref.preset}');
  }

  /// Fetches a payload from [input], which can be a JSON URL or a playground
  /// share link (`…/playground.html#p=…`). A good payload is cached; on any
  /// failure the cached copy comes back instead, with a notice.
  Future<LoadedPayload> fetch(String input) async {
    final label = input.length > 48 ? '${input.substring(0, 45)}…' : input;
    try {
      final shared = decodeShareLink(input);
      final source = shared ?? await _download(Uri.parse(input.trim()));
      final payload = SduiPayload.parse(source);
      await _remember(source, label);
      return LoadedPayload(payload, PayloadOrigin.network, label);
    } catch (e) {
      final cached = await this.cached();
      if (cached != null) return LoadedPayload(cached.payload, PayloadOrigin.cache, cached.label, notice: e.toString());
      rethrow;
    }
  }

  Future<String> _download(Uri uri) async {
    final response = await _client
        .get(uri, headers: {'Accept': 'application/json'})
        .timeout(const Duration(seconds: 10));
    if (response.statusCode != 200) throw http.ClientException('HTTP ${response.statusCode}', uri);
    return utf8.decode(response.bodyBytes);
  }

  Future<LoadedPayload?> cached() async {
    final prefs = await SharedPreferences.getInstance();
    final source = prefs.getString(_cacheKey);
    if (source == null) return null;
    try {
      return LoadedPayload(SduiPayload.parse(source), PayloadOrigin.cache, prefs.getString(_cacheLabelKey) ?? 'cache');
    } on SduiFormatException {
      return null;
    }
  }

  Future<void> _remember(String source, String label) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_cacheKey, source);
    await prefs.setString(_cacheLabelKey, label);
  }

  /// The playground puts the payload in the URL hash: `#p=` then `z` + the
  /// deflate-raw bytes, or `u` + the plain bytes, both base64url without
  /// padding. Returns the JSON text, or null when [input] isn't a share link.
  static String? decodeShareLink(String input) {
    final match = RegExp(r'#p=([A-Za-z0-9_-]+)$').firstMatch(input.trim());
    if (match == null) return null;
    final data = match.group(1)!;
    var b64 = data.substring(1);
    b64 = b64.padRight(b64.length + (4 - b64.length % 4) % 4, '=');
    final bytes = base64Url.decode(b64);
    return switch (data[0]) {
      'z' => utf8.decode(ZLibDecoder(raw: true).convert(bytes)),
      'u' => utf8.decode(bytes),
      _ => throw const FormatException('Unknown share link format'),
    };
  }
}
