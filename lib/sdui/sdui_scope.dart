import 'package:flutter/widgets.dart';

import 'sdui_action.dart';

/// What every component needs from the app around it: which components this
/// build can draw, what to do on a tap, and where form input is kept.
class SduiScope extends InheritedWidget {
  const SduiScope({
    super.key,
    required this.appVersion,
    required this.onAction,
    required this.showMessage,
    required this.formValues,
    required this.formTouched,
    this.showSkipped = false,
    required super.child,
  });

  /// v1 can't draw "countdown"; v2 can. Older apps skip what they don't know.
  final int appVersion;
  final SduiActionHandler onAction;
  final void Function(String message) showMessage;

  /// Form values and touched fields by form id, kept outside the widgets so
  /// they survive a re-render.
  final Map<String, Map<String, Object?>> formValues;
  final Map<String, Set<String>> formTouched;

  /// Draw a dashed placeholder where an unknown component would have been
  /// (handy while building payloads); a release build hides it.
  final bool showSkipped;

  static const baseComponents = {
    'text',
    'banner',
    'hero',
    'section',
    'grid',
    'carousel',
    'progress',
    'row',
    'chip',
    'list',
    'button',
    'spacer',
    'tabbar',
    'form',
  };
  static const supported = {
    1: baseComponents,
    2: {...baseComponents, 'countdown'},
  };

  bool canDraw(String type) => (supported[appVersion] ?? supported[2]!).contains(type);

  static SduiScope of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<SduiScope>();
    assert(scope != null, 'No SduiScope above this widget');
    return scope!;
  }

  @override
  bool updateShouldNotify(SduiScope oldWidget) =>
      appVersion != oldWidget.appVersion || showSkipped != oldWidget.showSkipped || onAction != oldWidget.onAction;
}
