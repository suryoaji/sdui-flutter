import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../sdui_action.dart';
import '../sdui_renderer.dart' show sduiIsWide;
import '../sdui_scope.dart';
import '../sdui_strings.dart';
import '../sdui_style.dart';

/// The first problem with a field's value, or null when it's fine. Rules and
/// messages come from the payload (`required`, `minLength`, `maxLength`,
/// `min`, `max`, `pattern`, `error`); the app only knows how to check them.
String? sduiFieldError(Map<String, dynamic> f, Object? value, SduiStrings s) {
  final type = f['type'] ?? 'text';
  final custom = s.localized(f['error']);
  final empty = type == 'checkbox' ? value != true : value == null || value.toString().trim().isEmpty;
  if (empty) return f['required'] == true ? (type == 'checkbox' ? (custom ?? s.required) : s.required) : null;
  if (type == 'checkbox') return null;
  final text = value.toString().trim();
  final minLength = f['minLength'], maxLength = f['maxLength'];
  if (minLength is num && text.length < minLength) return s.minLength(minLength.toInt());
  if (maxLength is num && text.length > maxLength) return s.maxLength(maxLength.toInt());
  if (type == 'number') {
    final n = num.tryParse(text);
    final min = f['min'], max = f['max'];
    if (n != null && min is num && n < min) return s.min(min);
    if (n != null && max is num && n > max) return s.max(max);
  }
  if (type == 'email' && !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(text)) return custom ?? s.email;
  final pattern = f['pattern'];
  if (pattern is String) {
    RegExp? re;
    try {
      re = RegExp(pattern);
    } on FormatException {
      // A bad pattern from the server is ignored
    }
    if (re != null && !re.hasMatch(text)) return custom ?? s.pattern;
  }
  return null;
}

/// Whether a field is shown, from `"showIf": { "field": "plan", "equals": "Pro" }`
/// or `{ "field": "plan", "in": ["Pro", "Team"] }`.
bool sduiFieldShown(Map<String, dynamic> f, Map<String, Object?> values) {
  final rule = f['showIf'];
  if (rule is! Map || rule['field'] is! String) return true;
  final v = values[rule['field']];
  final options = rule['in'];
  return options is List ? options.contains(v) : v == rule['equals'];
}

class SduiForm extends StatefulWidget {
  const SduiForm({super.key, required this.spec});

  final Map<String, dynamic> spec;

  @override
  State<SduiForm> createState() => _SduiFormState();
}

class _SduiFormState extends State<SduiForm> {
  final _focus = <String, FocusNode>{};
  final _controllers = <String, TextEditingController>{};

  List<Map<String, dynamic>> get _fields =>
      (widget.spec['fields'] is List ? widget.spec['fields'] as List : const [])
          .whereType<Map<String, dynamic>>()
          .where((f) => f['name'] is String)
          .toList();

  String get _id => (widget.spec['id'] ?? 'form').toString();

  @override
  void dispose() {
    for (final f in _focus.values) {
      f.dispose();
    }
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scope = SduiScope.of(context);
    // What the user typed survives re-renders (theme, payload edits elsewhere)
    final store = scope.formValues.putIfAbsent(_id, () => {});
    final touched = scope.formTouched.putIfAbsent(_id, () => <String>{});
    final strings = SduiStrings.of(context);
    final palette = SduiPalette.of(context);

    String? errorFor(Map<String, dynamic> f) =>
        touched.contains(f['name']) && sduiFieldShown(f, store) ? sduiFieldError(f, store[f['name']], strings) : null;

    void setValue(Map<String, dynamic> f, Object? value, {bool touch = false}) {
      setState(() {
        store[f['name'] as String] = value;
        if (touch) touched.add(f['name'] as String);
      });
    }

    final children = <Widget>[];
    // Text, number, select and date fields; on a wide screen they pair up
    final halves = <Widget>{};
    for (final f in _fields) {
      if (!sduiFieldShown(f, store)) continue;
      final name = f['name'] as String;
      final type = (f['type'] ?? 'text').toString();
      final error = errorFor(f);
      if (type == 'checkbox') {
        children.add(
          _CheckboxField(
            label: f['label']?.toString() ?? name,
            value: store[name] == true,
            error: error,
            onChanged: (v) => setValue(f, v, touch: true),
          ),
        );
        continue;
      }
      final label = Text.rich(
        TextSpan(
          text: f['label']?.toString() ?? name,
          children: [if (f['required'] == true) const TextSpan(text: ' *', style: TextStyle(color: Color(0xFFE11D48)))],
        ),
      );
      Widget input;
      if (type == 'select') {
        final options =
            (f['options'] is List ? f['options'] as List : const [])
                .map(
                  (o) =>
                      o is Map
                          ? (value: o['value'], label: o['label']?.toString() ?? '')
                          : (value: o, label: o.toString()),
                )
                .toList();
        input = DropdownButtonFormField<Object?>(
          value: options.any((o) => o.value == store[name]) ? store[name] : null,
          isExpanded: true,
          hint: Text(f['placeholder']?.toString() ?? strings.choose),
          decoration: _decoration(context, f, error),
          items: [for (final o in options) DropdownMenuItem(value: o.value, child: Text(o.label))],
          onChanged: (v) => setValue(f, v, touch: true),
        );
      } else if (type == 'date') {
        input = _DateField(
          value: store[name] as String?,
          decoration: _decoration(context, f, error),
          onChanged: (v) => setValue(f, v, touch: true),
        );
      } else {
        final controller = _controllers.putIfAbsent(
          name,
          () => TextEditingController(text: store[name]?.toString() ?? ''),
        );
        final focus = _focus.putIfAbsent(name, () {
          final node = FocusNode();
          // Errors appear once a field is left, then update while typing
          node.addListener(() {
            if (!node.hasFocus && mounted) setState(() => touched.add(name));
          });
          return node;
        });
        input = TextField(
          controller: controller,
          focusNode: focus,
          decoration: _decoration(context, f, error),
          keyboardType: switch (type) {
            'tel' => TextInputType.phone,
            'number' => TextInputType.number,
            'email' => TextInputType.emailAddress,
            _ => TextInputType.text,
          },
          // Phone numbers: digits only
          inputFormatters: type == 'tel' || type == 'number' ? [FilteringTextInputFormatter.digitsOnly] : null,
          autofillHints:
              type == 'tel'
                  ? const [AutofillHints.telephoneNumber]
                  : (type == 'email' ? const [AutofillHints.email] : null),
          onChanged: (v) => setValue(f, v),
        );
      }
      final cell = Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DefaultTextStyle.merge(
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: palette.text),
              child: label,
            ),
            const SizedBox(height: 6),
            input,
          ],
        ),
      );
      children.add(cell);
      halves.add(cell);
    }

    final submit = widget.spec['submit'] is Map ? widget.spec['submit'] as Map : const {};
    children.add(
      FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: palette.ink,
          foregroundColor: palette.onInk,
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
        onPressed: () {
          final bad = <Map<String, dynamic>>[];
          setState(() {
            for (final f in _fields) {
              touched.add(f['name'] as String);
              if (sduiFieldShown(f, store) && sduiFieldError(f, store[f['name']], strings) != null) bad.add(f);
            }
          });
          if (bad.isNotEmpty) {
            scope.showMessage(strings.fixErrors(bad.length));
            _focus[bad.first['name']]?.requestFocus();
            return;
          }
          final shown = _fields.where((f) => sduiFieldShown(f, store)).toList();
          final action = SduiAction.fromJson(submit['action']) ?? const SduiAction(type: 'submit');
          scope.onAction(action.copyWith(data: {for (final f in shown) f['name'] as String: store[f['name']]}));
          scope.showMessage(strings.submitted(action.to.isEmpty ? '?' : action.to, shown.length));
        },
        child: Text(submit['label']?.toString() ?? 'Submit'),
      ),
    );

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: palette.card, borderRadius: BorderRadius.circular(18)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: sduiIsWide(context) ? _twoColumns(children, halves) : children,
      ),
    );
  }

  /// Fields side by side, two per row; checkboxes and the button stay full width.
  static List<Widget> _twoColumns(List<Widget> children, Set<Widget> halves) {
    final rows = <Widget>[];
    Widget? waiting;
    void flush() {
      if (waiting == null) return;
      rows.add(
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [Expanded(child: waiting!), const SizedBox(width: 18), const Spacer()],
        ),
      );
      waiting = null;
    }

    for (final child in children) {
      if (!halves.contains(child)) {
        flush();
        rows.add(child);
      } else if (waiting == null) {
        waiting = child;
      } else {
        rows.add(
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [Expanded(child: waiting!), const SizedBox(width: 18), Expanded(child: child)],
          ),
        );
        waiting = null;
      }
    }
    flush();
    return rows;
  }

  InputDecoration _decoration(BuildContext context, Map<String, dynamic> f, String? error) {
    final palette = SduiPalette.of(context);
    final help = f['help'];
    OutlineInputBorder border(Color c, [double w = 1]) =>
        OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: c, width: w));
    return InputDecoration(
      isDense: true,
      hintText: f['placeholder']?.toString(),
      prefixText: f['prefix'] is String ? '${f['prefix']} ' : null,
      helperText: help is String ? help : null,
      errorText: error,
      filled: true,
      fillColor: palette.tile,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      enabledBorder: border(palette.divider),
      focusedBorder: border(palette.link, 1.5),
      errorBorder: border(const Color(0xFFE11D48)),
      focusedErrorBorder: border(const Color(0xFFE11D48), 1.5),
    );
  }
}

class _CheckboxField extends StatelessWidget {
  const _CheckboxField({required this.label, required this.value, required this.error, required this.onChanged});

  final String label;
  final bool value;
  final String? error;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: () => onChanged(!value),
            child: Row(
              children: [
                Checkbox(value: value, onChanged: (v) => onChanged(v ?? false)),
                Expanded(child: Text(label, style: const TextStyle(fontSize: 13))),
              ],
            ),
          ),
          if (error != null)
            Padding(
              padding: const EdgeInsets.only(left: 12),
              child: Text(error!, style: const TextStyle(color: Color(0xFFE11D48), fontSize: 12)),
            ),
        ],
      ),
    );
  }
}

class _DateField extends StatelessWidget {
  const _DateField({required this.value, required this.decoration, required this.onChanged});

  final String? value;
  final InputDecoration decoration;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () async {
        final now = DateTime.now();
        final picked = await showDatePicker(
          context: context,
          initialDate: DateTime.tryParse(value ?? '') ?? now,
          firstDate: DateTime(now.year - 100),
          lastDate: DateTime(now.year + 10),
        );
        if (picked != null) onChanged(picked.toIso8601String().substring(0, 10));
      },
      child: InputDecorator(
        decoration: decoration.copyWith(suffixIcon: const Icon(Icons.calendar_today_outlined, size: 18)),
        isEmpty: value == null || value!.isEmpty,
        child: Text(value ?? ''),
      ),
    );
  }
}
