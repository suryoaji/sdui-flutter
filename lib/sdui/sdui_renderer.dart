import 'package:flutter/material.dart';

import 'components/sdui_components.dart';
import 'components/sdui_form.dart';
import 'components/sdui_tabbar.dart';
import 'sdui_animation.dart';
import 'sdui_payload.dart';
import 'sdui_scope.dart';

/// Maps each component `type` to a native widget that ships in the app. The
/// server can arrange and fill them, but it cannot add new code: a type this
/// build doesn't know is skipped instead of crashing.
class SduiRenderer {
  const SduiRenderer._();

  static Widget? component(BuildContext context, Map<String, dynamic> c) {
    final scope = SduiScope.of(context);
    final type = c['type'];
    if (type is! String) return null;
    if (!scope.canDraw(type)) return scope.showSkipped ? SduiSkipped(type: type, appVersion: scope.appVersion) : null;
    return switch (type) {
      'text' => SduiText(c),
      'banner' => SduiBanner(c),
      'hero' => SduiHero(c),
      'section' => SduiSection(c),
      'grid' => SduiGrid(c),
      'carousel' => SduiCarousel(c),
      'progress' => SduiProgress(c),
      'row' => Wrap(
        spacing: 6,
        runSpacing: 6,
        children: [
          ...(c['children'] is List ? c['children'] as List : const [])
              .whereType<Map<String, dynamic>>()
              .map((child) => component(context, child))
              .whereType<Widget>(),
        ],
      ),
      'chip' => SduiChip(c),
      'list' => SduiList(c),
      // On a wide screen the button doesn't stretch across both columns
      'button' =>
        sduiIsWide(context)
            ? Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 320), child: SduiButton(c)))
            : SduiButton(c),
      'spacer' => SizedBox(height: (c['height'] is num ? (c['height'] as num).toDouble() : 12.0).clamp(0.0, 64.0)),
      'form' => SduiForm(spec: c, key: ValueKey('form-${c['id'] ?? 'form'}')),
      'countdown' => SduiCountdown(c),
      // The tab bar is drawn over the bottom of the screen, not in the list
      'tabbar' => null,
      _ => null,
    };
  }
}

/// Screens at least this wide (a tablet, a phone in landscape) lay the
/// payload out in two columns.
const sduiWideBreakpoint = 600.0;

/// An unfolded iPhone Duo is only 466 pt wide but nearly square, so a screen
/// wider than any phone in portrait (the Pro Max is 440 pt) that isn't tall
/// and narrow counts as wide too.
bool sduiIsWide(BuildContext context) {
  final size = MediaQuery.sizeOf(context);
  return size.width >= sduiWideBreakpoint || (size.width >= 450 && size.width / size.height >= 0.6);
}

/// One screen of a payload: its components in a scrolling column, each with
/// its entry animation, staggered by the screen's `stagger`.
///
/// On a wide screen the same payload becomes two columns, the way the
/// playground draws the unfolded Duo: the app decides the layout, not the
/// server. Cards (hero, grid, progress, list) sit side by side; headings,
/// carousels, banners, buttons and forms span both columns.
class SduiScreenView extends StatelessWidget {
  const SduiScreenView({
    super.key,
    required this.screen,
    this.animate = true,
    this.bottomInset = 0,
    this.endInset = 0,
    this.controller,
  });

  final SduiScreen screen;

  /// Tab switches only fade the content in; a new payload plays every entry.
  final bool animate;
  final double bottomInset;

  /// Room on the trailing edge, for the side tab bar on wide screens.
  final double endInset;
  final ScrollController? controller;

  static const spanning = {'text', 'section', 'carousel', 'countdown', 'banner', 'row', 'button', 'form'};

  @override
  Widget build(BuildContext context) {
    final wide = sduiIsWide(context);
    // In landscape the notch and home indicator sit on the sides; on the
    // unfolded Duo the status bar is a column on the right
    final safe = MediaQuery.paddingOf(context);
    // Roomy screens get the playground's wide spacing; the Duo's tighter
    final roomy = MediaQuery.sizeOf(context).width - safe.horizontal - endInset >= 560;
    // Half of a Duo is too narrow for the hero's headline, so there it keeps
    // the full width and the cards below pair up
    final spans = roomy ? spanning : {...spanning, 'hero'};
    final items = <({Widget widget, bool span})>[];
    var index = 0;
    for (final c in screen.children) {
      final widget = SduiRenderer.component(context, c);
      if (widget == null) continue;
      final child =
          animate
              ? SduiAnimated(
                spec: SduiAnimationSpec.parse(c['animation']),
                baseDelay: Duration(milliseconds: index * screen.stagger),
                child: widget,
              )
              : widget;
      index++;
      // A component this build can't draw shows as a placeholder that spans
      final type = c['type'];
      final span = spans.contains(type) || (type is String && !SduiScope.of(context).canDraw(type));
      items.add((widget: child, span: span));
    }

    final rows = wide ? _pair(items, roomy ? 22 : 14) : [for (final i in items) i.widget];
    final side = wide && roomy ? 28.0 : 16.0;
    return ListView(
      controller: controller,
      padding: EdgeInsets.fromLTRB(side + safe.left, 12, side + endInset + safe.right, 24 + bottomInset),
      children: [
        for (var i = 0; i < rows.length; i++) Padding(padding: EdgeInsets.only(top: i == 0 ? 0 : 14), child: rows[i]),
      ],
    );
  }

  /// Fills two columns in order, like CSS grid auto-flow: a half-width item
  /// waits for the next one to share its row; a spanning item closes the row.
  /// A card left without a partner takes the whole row rather than half of it.
  static List<Widget> _pair(List<({Widget widget, bool span})> items, double gap) {
    final rows = <Widget>[];
    Widget? waiting;
    void flush() {
      if (waiting == null) return;
      rows.add(waiting!);
      waiting = null;
    }

    for (final item in items) {
      if (item.span) {
        flush();
        rows.add(item.widget);
      } else if (waiting == null) {
        waiting = item.widget;
      } else {
        rows.add(
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [Expanded(child: waiting!), SizedBox(width: gap), Expanded(child: item.widget)],
          ),
        );
        waiting = null;
      }
    }
    flush();
    return rows;
  }
}

/// The floating tab bar from the home screen; tapping a tab opens the screen
/// with that id from the same payload. [vertical] is the side rail used on
/// wide screens.
class SduiTabbarView extends StatelessWidget {
  const SduiTabbarView({
    super.key,
    required this.spec,
    required this.current,
    required this.onScreen,
    this.vertical = false,
  });

  final Map<String, dynamic> spec;
  final String current;
  final ValueChanged<String> onScreen;
  final bool vertical;

  @override
  Widget build(BuildContext context) =>
      vertical
          ? SduiTabRail(spec: spec, current: current, onScreen: onScreen)
          : SduiTabbar(spec: spec, current: current, onScreen: onScreen);
}
