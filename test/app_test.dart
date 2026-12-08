import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdui_flutter/data/payload_repository.dart';
import 'package:sdui_flutter/main.dart';
import 'package:sdui_flutter/sdui/components/sdui_components.dart';
import 'package:sdui_flutter/sdui/sdui_strings.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<void> pumpApp(WidgetTester tester, {Size size = const Size(390, 844)}) async {
    tester.view.physicalSize = size * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    // A fresh bundle per test: rootBundle caches futures across tests
    await tester.pumpWidget(SduiApp(repository: PayloadRepository(bundle: PlatformAssetBundle())));
    // Assets and preferences load asynchronously, then the entry animations run
    for (var i = 0; i < 60 && find.text('Your business, one tap away').evaluate().isEmpty; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pump();
    }
    await tester.pump(const Duration(seconds: 2));
  }

  testWidgets('draws the home preset and switches tabs from the payload', (tester) async {
    await pumpApp(tester);
    expect(find.text('Your business, one tap away'), findsOneWidget);
    expect(find.text('Business loan up to Rp 10 juta'), findsOneWidget);
    expect(find.text('Credit'), findsOneWidget);

    await tester.tap(find.text('📄'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('My loans'), findsOneWidget);
    expect(find.text('Your business, one tap away'), findsNothing);
  });

  testWidgets('a tap on a component reports its action', (tester) async {
    await pumpApp(tester);
    expect(find.text('Business loan up to Rp 10 juta'), findsOneWidget);
    await tester.tap(find.text('Business loan up to Rp 10 juta'));
    await tester.pump();
    expect(find.text('Action: navigate → /loan/apply'), findsOneWidget);
  });

  testWidgets('a wide screen puts cards side by side and the tabs on a rail', (tester) async {
    // An unfolded iPhone Duo is wider than the 600 pt breakpoint
    await pumpApp(tester, size: const Size(760, 620));
    final hero = tester.getRect(find.text('Business loan up to Rp 10 juta'));
    final grid = tester.getRect(find.text('Credit'));
    expect(grid.left, greaterThan(hero.right), reason: 'the grid sits in the second column');
    expect(grid.top, lessThan(hero.bottom), reason: 'on the same row as the hero');
    // The rail shows icons only; the bottom bar's "Home" label is gone
    expect(find.text('Home'), findsNothing);
    expect(find.byTooltip('Home'), findsOneWidget);
    await tester.tap(find.byTooltip('Loans'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('My loans'), findsOneWidget);
  });

  testWidgets('an unfolded iPhone Duo (466 x 678): full-width hero, cards in two columns', (tester) async {
    await pumpApp(tester, size: const Size(466, 678));
    final hero = tester.getRect(find.text('Business loan up to Rp 10 juta'));
    final grid = tester.getRect(find.text('Credit'));
    // The hero keeps the whole width; the grid, without a partner, follows below
    expect(grid.top, greaterThan(hero.bottom));
    expect(find.byTooltip('Home'), findsOneWidget);
    // Further down, progress and list share a row
    await tester.drag(find.byType(ListView).first, const Offset(0, -700));
    await tester.pump(const Duration(seconds: 1));
    final progress = tester.getRect(find.text('Loan repaid'));
    final list = tester.getRect(find.text('Coming up'));
    expect(list.left, greaterThan(progress.right));
  });

  testWidgets('an iPhone Pro Max in portrait (440 x 956) stays one column', (tester) async {
    await pumpApp(tester, size: const Size(440, 956));
    final hero = tester.getRect(find.text('Business loan up to Rp 10 juta'));
    final grid = tester.getRect(find.text('Credit'));
    expect(grid.top, greaterThan(hero.bottom));
  });

  testWidgets('a phone keeps one column with the bottom bar', (tester) async {
    await pumpApp(tester);
    final hero = tester.getRect(find.text('Business loan up to Rp 10 juta'));
    final grid = tester.getRect(find.text('Credit'));
    expect(grid.top, greaterThan(hero.bottom));
    expect(find.text('Home'), findsOneWidget);
  });

  for (final close in ['Cancel', 'Load', 'outside']) {
    testWidgets('the load dialog closes cleanly with $close', (tester) async {
      await pumpApp(tester);
      await tester.tap(find.byTooltip('Load from URL or share link'));
      // The hero emoji bobs forever, so pump a fixed time instead of settling
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Load a payload'), findsOneWidget);
      if (close == 'outside') {
        await tester.tapAt(const Offset(10, 10));
      } else {
        await tester.tap(find.text(close));
      }
      // Let the dialog's closing animation run to the end
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull);
      expect(find.text('Load a payload'), findsNothing);
    });
  }

  test('countdown format', () {
    const s = SduiStrings.english;
    expect(formatCountdown(const Duration(days: 3, hours: 4, minutes: 5, seconds: 6), s), '3d 04:05:06');
    expect(formatCountdown(Duration.zero, s), 'Ended');
  });
}
