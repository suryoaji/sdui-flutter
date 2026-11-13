import 'dart:convert';
import 'dart:io';

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdui_flutter/data/payload_repository.dart';
import 'package:sdui_flutter/sdui/sdui_payload.dart';
import 'package:sdui_flutter/sdui/sdui_style.dart';

void main() {
  group('SduiPayload', () {
    test('parses every bundled playground preset', () {
      final index = jsonDecode(File('assets/payloads/index.json').readAsStringSync()) as List;
      expect(index, hasLength(20));
      for (final entry in index.cast<Map<String, dynamic>>()) {
        final payload = SduiPayload.parse(File('assets/payloads/${entry['file']}').readAsStringSync());
        expect(payload.screen.children, isNotEmpty, reason: entry['file'] as String);
      }
    });

    test('resolves the home screen, the other tabs and the tab bar', () {
      final payload = SduiPayload.parse(File('assets/payloads/lending_home.json').readAsStringSync());
      expect(payload.screenById('home'), same(payload.screen));
      expect(payload.screens.keys, containsAll(['loans', 'inbox', 'profile']));
      expect(payload.screenById('loans')!.children.first['value'], 'My loans');
      expect(payload.screenById('missing'), isNull);
      expect(payload.tabbar!['items'], hasLength(4));
      expect(payload.screen.stagger, 70);
    });

    test('rejects JSON without a screen and reports bad JSON', () {
      expect(() => SduiPayload.parse('{"version": 1}'), throwsA(isA<SduiFormatException>()));
      expect(() => SduiPayload.parse('{"screen": {"children": 3}}'), throwsA(isA<SduiFormatException>()));
      expect(
        () => SduiPayload.parse('{nope'),
        throwsA(isA<SduiFormatException>().having((e) => e.message, 'message', startsWith('Invalid JSON'))),
      );
    });

    test('ignores children that are not objects and clamps the stagger', () {
      final payload = SduiPayload.parse('{"screen": {"stagger": 9000, "children": [1, "x", {"type": "text"}]}}');
      expect(payload.screen.children, hasLength(1));
      expect(payload.screen.stagger, 400);
    });
  });

  group('colours', () {
    test('only trusts hex', () {
      expect(parseHex('#6d28d9'), const Color(0xFF6D28D9));
      expect(parseHex('#fff'), const Color(0xFFFFFFFF));
      expect(parseHex('#11223380'), const Color(0x80112233));
      expect(parseHex('red'), isNull);
      expect(parseHex('javascript:alert(1)'), isNull);
    });
  });

  group('share links', () {
    test('decodes a real compressed playground link', () {
      final link = File('test/fixtures/share_link.txt').readAsStringSync().trim();
      final json = PayloadRepository.decodeShareLink(link)!;
      final payload = SduiPayload.parse(json);
      expect(payload.screen.children.any((c) => c['type'] == 'form'), isTrue);
    });

    test('decodes an uncompressed link and ignores plain URLs', () {
      final data = base64Url.encode(utf8.encode('{"screen":{"children":[]}}')).replaceAll('=', '');
      expect(PayloadRepository.decodeShareLink('https://x.dev/playground.html#p=u$data'), '{"screen":{"children":[]}}');
      expect(PayloadRepository.decodeShareLink('https://x.dev/payload.json'), isNull);
    });
  });
}
