import 'dart:async';

import 'package:flutter/material.dart';

import '../sdui_action.dart';
import '../sdui_animation.dart';
import '../sdui_renderer.dart' show sduiIsWide;
import '../sdui_scope.dart';
import '../sdui_strings.dart';
import '../sdui_style.dart';

/// Makes a component tappable when the payload gives it an action.
class SduiTappable extends StatelessWidget {
  const SduiTappable({super.key, required this.action, required this.child, this.borderRadius = 0});

  final Object? action;
  final Widget child;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final a = SduiAction.fromJson(action);
    if (a == null) return child;
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        borderRadius: BorderRadius.circular(borderRadius),
        onTap: () => SduiScope.of(context).onAction(a),
        child: child,
      ),
    );
  }
}

class SduiText extends StatelessWidget {
  const SduiText(this.spec, {super.key});

  final Map<String, dynamic> spec;

  @override
  Widget build(BuildContext context) {
    final palette = SduiPalette.of(context);
    final value = spec['value']?.toString() ?? '';
    return switch (spec['style']) {
      'title' => Text(
        value,
        style: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.6,
          height: 1.15,
          color: palette.text,
        ),
      ),
      'caption' => Text(value, style: TextStyle(fontSize: 13, color: palette.muted)),
      _ => Text(value, style: TextStyle(fontSize: 15, height: 1.45, color: palette.text)),
    };
  }
}

class SduiHero extends StatelessWidget {
  const SduiHero(this.spec, {super.key});

  final Map<String, dynamic> spec;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) => _build(context, constraints.maxWidth < 260));
  }

  /// [compact]: a narrow column gets smaller type so the title still reads.
  Widget _build(BuildContext context, bool compact) {
    final emoji = spec['emoji']?.toString();
    final subtitle = spec['subtitle']?.toString();
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(color: Color(0x40000000), blurRadius: 24, offset: Offset(0, 12), spreadRadius: -12),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: DecoratedBox(
          decoration: BoxDecoration(gradient: sduiGradient(spec['colors'], const Color(0xFF6D28D9))),
          child: SduiTappable(
            action: spec['action'],
            borderRadius: 24,
            child: Stack(
              children: [
                // Two soft orbs, like light on the card
                const Positioned(top: -40, right: -30, child: _Orb(size: 140, opacity: 0.18)),
                const Positioned(top: 70, right: 80, child: _Orb(size: 90, opacity: 0.1)),
                ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 150),
                  child: Padding(
                    padding: EdgeInsets.all(compact ? 14 : 18),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                spec['title']?.toString() ?? '',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: compact ? 16 : 19,
                                  height: 1.2,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: -0.2,
                                ),
                              ),
                              if (subtitle != null) ...[
                                const SizedBox(height: 6),
                                Text(subtitle, style: const TextStyle(color: Color(0xE0FFFFFF), fontSize: 12)),
                              ],
                            ],
                          ),
                        ),
                        if (emoji != null)
                          _Bob(child: Text(emoji, style: TextStyle(fontSize: compact ? 38 : 52, height: 1))),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Orb extends StatelessWidget {
  const _Orb({required this.size, required this.opacity});

  final double size;
  final double opacity;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: opacity)),
  );
}

/// The hero emoji drifts up and down slowly.
class _Bob extends StatefulWidget {
  const _Bob({required this.child});

  final Widget child;

  @override
  State<_Bob> createState() => _BobState();
}

class _BobState extends State<_Bob> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 3600));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!MediaQuery.of(context).disableAnimations && !_c.isAnimating) _c.repeat(reverse: true);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      child: widget.child,
      builder:
          (context, child) =>
              Transform.translate(offset: Offset(0, -6 * Curves.easeInOut.transform(_c.value)), child: child),
    );
  }
}

class SduiBanner extends StatelessWidget {
  const SduiBanner(this.spec, {super.key});

  final Map<String, dynamic> spec;

  @override
  Widget build(BuildContext context) {
    final color = parseHex(spec['color']) ?? const Color(0xFF6D28D9);
    final emoji = spec['emoji']?.toString();
    final subtitle = spec['subtitle']?.toString();
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        color: spec['color2'] == null ? color : null,
        gradient: spec['color2'] == null ? null : sduiGradient([spec['color'], spec['color2']], color),
      ),
      child: SduiTappable(
        action: spec['action'],
        borderRadius: 18,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      spec['title']?.toString() ?? '',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        height: 1.25,
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 4),
                      Text(subtitle, style: const TextStyle(color: Color(0xD9FFFFFF), fontSize: 12)),
                    ],
                  ],
                ),
              ),
              if (emoji != null) Text(emoji, style: const TextStyle(fontSize: 30)),
            ],
          ),
        ),
      ),
    );
  }
}

class SduiSection extends StatelessWidget {
  const SduiSection(this.spec, {super.key});

  final Map<String, dynamic> spec;

  @override
  Widget build(BuildContext context) {
    final palette = SduiPalette.of(context);
    final label = spec['actionLabel']?.toString();
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Text(
              spec['title']?.toString() ?? '',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, letterSpacing: -0.2, color: palette.text),
            ),
          ),
          if (label != null)
            SduiTappable(
              action: spec['action'],
              borderRadius: 8,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                child: Text(label, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: palette.link)),
              ),
            ),
        ],
      ),
    );
  }
}

class SduiGrid extends StatelessWidget {
  const SduiGrid(this.spec, {super.key});

  final Map<String, dynamic> spec;

  @override
  Widget build(BuildContext context) {
    final palette = SduiPalette.of(context);
    final columns = ((spec['columns'] is num) ? (spec['columns'] as num).toInt() : 4).clamp(2, 5);
    final items = (spec['items'] is List ? spec['items'] as List : const []).whereType<Map>().toList();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
      decoration: BoxDecoration(color: palette.card, borderRadius: BorderRadius.circular(20)),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // The payload asks for a column count; a narrow column (half of an
          // unfolded Duo) fits fewer, so tiles never get squeezed below 64 pt
          final fit = (constraints.maxWidth / 64).floor().clamp(2, columns);
          final width = constraints.maxWidth / fit;
          return Wrap(
            runSpacing: 10,
            children: [
              for (var i = 0; i < items.length; i++)
                SizedBox(
                  width: width,
                  child: SduiAnimated(
                    // Tiles pop in one after another
                    spec: const SduiAnimationSpec(name: 'bounce', duration: Duration(milliseconds: 420)),
                    baseDelay: Duration(milliseconds: i * 45),
                    child: SduiTappable(
                      action: items[i]['action'],
                      borderRadius: 14,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Column(
                          children: [
                            Container(
                              width: 46,
                              height: 46,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(14),
                                color: palette.tile,
                                boxShadow: const [
                                  BoxShadow(
                                    color: Color(0x26000000),
                                    blurRadius: 10,
                                    offset: Offset(0, 4),
                                    spreadRadius: -4,
                                  ),
                                ],
                              ),
                              child: Text(items[i]['emoji']?.toString() ?? '', style: const TextStyle(fontSize: 22)),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              items[i]['label']?.toString() ?? '',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: palette.label),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class SduiCarousel extends StatelessWidget {
  const SduiCarousel(this.spec, {super.key});

  final Map<String, dynamic> spec;

  @override
  Widget build(BuildContext context) {
    // The carousel bleeds to the screen edges and starts at the content inset;
    // wide screens have more room, so the cards grow too
    final wide = sduiIsWide(context);
    final horizontalInset = (wide ? 28.0 : 16.0) + MediaQuery.paddingOf(context).left;
    final cardWidth = wide ? 190.0 : 150.0;
    final items = (spec['items'] is List ? spec['items'] as List : const []).whereType<Map>().toList();
    return SizedBox(
      height: 180,
      child: Transform.translate(
        offset: Offset(-horizontalInset, 0),
        child: OverflowBox(
          alignment: Alignment.centerLeft,
          maxWidth: MediaQuery.sizeOf(context).width,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.fromLTRB(horizontalInset, 0, horizontalInset, 10),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (context, i) {
              final item = items[i];
              final badge = item['badge']?.toString();
              final subtitle = item['subtitle']?.toString();
              return SduiAnimated(
                spec: const SduiAnimationSpec(name: 'slideLeft'),
                baseDelay: Duration(milliseconds: i * 90),
                child: Container(
                  width: cardWidth,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    gradient: sduiGradient(item['colors'], const Color(0xFF6366F1)),
                    boxShadow: const [
                      BoxShadow(color: Color(0x40000000), blurRadius: 20, offset: Offset(0, 10), spreadRadius: -12),
                    ],
                  ),
                  child: SduiTappable(
                    action: item['action'] ?? {'type': 'navigate', 'to': '/item/$i'},
                    borderRadius: 20,
                    child: Stack(
                      children: [
                        Positioned(
                          top: 14,
                          left: 14,
                          child: Text(item['emoji']?.toString() ?? '', style: const TextStyle(fontSize: 34)),
                        ),
                        if (badge != null)
                          Positioned(
                            top: 12,
                            right: 12,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: const Color(0x40FFFFFF),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                badge,
                                style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w600),
                              ),
                            ),
                          ),
                        Positioned(
                          left: 14,
                          right: 14,
                          bottom: 14,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item['title']?.toString() ?? '',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  height: 1.2,
                                ),
                              ),
                              if (subtitle != null) ...[
                                const SizedBox(height: 3),
                                Text(
                                  subtitle,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(color: Color(0xE0FFFFFF), fontSize: 11),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class SduiProgress extends StatelessWidget {
  const SduiProgress(this.spec, {super.key});

  final Map<String, dynamic> spec;

  @override
  Widget build(BuildContext context) {
    final palette = SduiPalette.of(context);
    final value = (spec['value'] is num ? (spec['value'] as num).toDouble() : 0.0).clamp(0.0, 1.0);
    final caption = spec['caption']?.toString();
    final still = MediaQuery.of(context).disableAnimations;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: palette.card, borderRadius: BorderRadius.circular(18)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  spec['label']?.toString() ?? '',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: palette.text),
                ),
              ),
              Text(
                '${(value * 100).round()}%',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'monospace',
                  color: palette.positive,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: TweenAnimationBuilder<double>(
              // The bar grows from empty when it appears
              tween: Tween(begin: still ? value : 0, end: value),
              duration: const Duration(milliseconds: 1100),
              curve: const Cubic(0.22, 1, 0.36, 1),
              builder:
                  (context, v, _) => LinearProgressIndicator(
                    value: v,
                    minHeight: 8,
                    color: palette.positive,
                    backgroundColor: palette.divider,
                  ),
            ),
          ),
          if (caption != null) ...[
            const SizedBox(height: 8),
            Text(caption, style: TextStyle(fontSize: 11, color: palette.muted)),
          ],
        ],
      ),
    );
  }
}

class SduiList extends StatelessWidget {
  const SduiList(this.spec, {super.key});

  final Map<String, dynamic> spec;

  @override
  Widget build(BuildContext context) {
    final palette = SduiPalette.of(context);
    final title = spec['title']?.toString();
    final items = (spec['items'] is List ? spec['items'] as List : const []).whereType<Map>().toList();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      decoration: BoxDecoration(color: palette.card, borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (title != null)
            Padding(
              padding: const EdgeInsets.only(top: 8, bottom: 2),
              child: Text(title, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: palette.muted)),
            ),
          for (var i = 0; i < items.length; i++)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(border: i == 0 ? null : Border(top: BorderSide(color: palette.divider))),
              child: _ListRow(item: items[i], palette: palette),
            ),
        ],
      ),
    );
  }
}

/// One list row: title and subtitle on the left, the trailing value on the
/// right. In a narrow column (half of an unfolded Duo) the value moves under
/// the subtitle, so words don't break to make room for it.
class _ListRow extends StatelessWidget {
  const _ListRow({required this.item, required this.palette});

  final Map item;
  final SduiPalette palette;

  @override
  Widget build(BuildContext context) {
    final trailing = item['trailing']?.toString();
    final value =
        trailing == null
            ? null
            : Text(
              trailing,
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, fontFamily: 'monospace', color: palette.text),
            );
    final text = [
      Text(
        item['title']?.toString() ?? '',
        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: palette.text),
      ),
      if (item['subtitle'] != null)
        Text(item['subtitle'].toString(), style: TextStyle(fontSize: 11, color: palette.muted)),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 240) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [...text, if (value != null) Padding(padding: const EdgeInsets.only(top: 4), child: value)],
          );
        }
        return Row(
          children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: text)),
            if (value != null) value,
          ],
        );
      },
    );
  }
}

class SduiButton extends StatelessWidget {
  const SduiButton(this.spec, {super.key});

  final Map<String, dynamic> spec;

  @override
  Widget build(BuildContext context) {
    final palette = SduiPalette.of(context);
    final action = SduiAction.fromJson(spec['action']);
    final onPressed = action == null ? null : () => SduiScope.of(context).onAction(action);
    final label = Text(spec['label']?.toString() ?? '');
    final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(14));
    const size = Size.fromHeight(48);
    const text = TextStyle(fontSize: 14, fontWeight: FontWeight.w600);
    if (spec['style'] == 'secondary') {
      return OutlinedButton(
        style: OutlinedButton.styleFrom(
          minimumSize: size,
          shape: shape,
          foregroundColor: palette.text,
          side: BorderSide(color: palette.text, width: 1.5),
          textStyle: text,
        ),
        onPressed: onPressed,
        child: label,
      );
    }
    return FilledButton(
      style: FilledButton.styleFrom(
        minimumSize: size,
        shape: shape,
        backgroundColor: palette.ink,
        foregroundColor: palette.onInk,
        textStyle: text,
      ),
      onPressed: onPressed,
      child: label,
    );
  }
}

class SduiChip extends StatelessWidget {
  const SduiChip(this.spec, {super.key});

  final Map<String, dynamic> spec;

  @override
  Widget build(BuildContext context) {
    final palette = SduiPalette.of(context);
    return Container(
      decoration: BoxDecoration(color: palette.chip, borderRadius: BorderRadius.circular(999)),
      child: SduiTappable(
        action: spec['action'],
        borderRadius: 999,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Text(
            spec['label']?.toString() ?? '',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: palette.text),
          ),
        ),
      ),
    );
  }
}

class SduiCountdown extends StatefulWidget {
  const SduiCountdown(this.spec, {super.key});

  final Map<String, dynamic> spec;

  @override
  State<SduiCountdown> createState() => _SduiCountdownState();
}

class _SduiCountdownState extends State<SduiCountdown> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = SduiPalette.of(context);
    final until = DateTime.tryParse(widget.spec['until']?.toString() ?? '');
    final left = until == null ? Duration.zero : until.difference(DateTime.now());
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(color: palette.ink, borderRadius: BorderRadius.circular(14)),
      child: Row(
        children: [
          Expanded(
            child: Text(widget.spec['label']?.toString() ?? '', style: TextStyle(color: palette.onInk, fontSize: 12)),
          ),
          Text(
            formatCountdown(left, SduiStrings.of(context)),
            style: TextStyle(
              color: palette.onInk,
              fontSize: 13,
              fontWeight: FontWeight.w600,
              fontFamily: 'monospace',
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

/// "12d 04:05:06", or the "ended" copy once the time has passed.
String formatCountdown(Duration left, SduiStrings strings) {
  if (left <= Duration.zero) return strings.ended;
  final s = left.inSeconds;
  String two(int v) => v.toString().padLeft(2, '0');
  return '${s ~/ 86400}d ${two(s % 86400 ~/ 3600)}:${two(s % 3600 ~/ 60)}:${two(s % 60)}';
}

/// Where a component the app can't draw would have been (only while
/// [SduiScope.showSkipped] is on).
class SduiSkipped extends StatelessWidget {
  const SduiSkipped({super.key, required this.type, required this.appVersion});

  final String type;
  final int appVersion;

  @override
  Widget build(BuildContext context) {
    final id = SduiStrings.of(context).languageCode == 'id';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0x0FDC2626),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFDC2626), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            id ? 'v$appVersion melewati "$type"' : 'v$appVersion skips "$type"',
            style: const TextStyle(
              fontFamily: 'monospace',
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: Color(0xFFB91C1C),
            ),
          ),
          Text(
            id ? 'Versi aplikasi ini belum punya widget untuknya.' : 'This app version has no widget for it.',
            style: const TextStyle(fontSize: 11, color: Color(0xFFB91C1C)),
          ),
        ],
      ),
    );
  }
}
