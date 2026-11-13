import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

/// `"animation": "pulse"` or `{ "name": "pulse", "delay": 200, "duration": 1200 }`.
/// Entry animations play once; loop ones play the default entry first, then
/// keep going. Unknown names fall back to fadeUp, the same way unknown
/// components fall back instead of failing.
class SduiAnimationSpec {
  const SduiAnimationSpec({this.name = 'fadeUp', this.delay = Duration.zero, this.duration});

  static const entries = {'fadeUp', 'fadeIn', 'slideLeft', 'scaleIn', 'bounce'};
  static const loops = {'pulse', 'shimmer', 'float', 'wiggle'};

  final String name;
  final Duration delay;
  final Duration? duration;

  bool get isLoop => loops.contains(name);
  String get entry => entries.contains(name) ? name : 'fadeUp';

  Duration get entryDuration =>
      entries.contains(name) ? (duration ?? const Duration(milliseconds: 520)) : const Duration(milliseconds: 450);

  Duration get loopDuration => duration ?? Duration(milliseconds: name == 'shimmer' ? 2200 : 1800);

  static SduiAnimationSpec parse(Object? spec) {
    if (spec is String) return SduiAnimationSpec(name: spec);
    if (spec is Map) {
      final name = spec['name'];
      return SduiAnimationSpec(
        name: name is String ? name : 'fadeUp',
        delay: Duration(milliseconds: _ms(spec['delay'], 0, 3000)),
        duration:
            spec['duration'] == null
                ? null
                : Duration(
                  milliseconds: _ms(spec['duration'], 520, name is String && loops.contains(name) ? 8000 : 3000),
                ),
      );
    }
    return const SduiAnimationSpec();
  }

  static int _ms(Object? value, int fallback, int max) =>
      value is num && value >= 0 ? math.min(value.toInt(), max) : fallback;
}

class SduiAnimated extends StatefulWidget {
  const SduiAnimated({super.key, required this.spec, required this.child, this.baseDelay = Duration.zero});

  final SduiAnimationSpec spec;
  final Duration baseDelay;
  final Widget child;

  @override
  State<SduiAnimated> createState() => _SduiAnimatedState();
}

class _SduiAnimatedState extends State<SduiAnimated> with TickerProviderStateMixin {
  late final AnimationController _entry = AnimationController(vsync: this, duration: widget.spec.entryDuration);
  AnimationController? _loop;
  Timer? _start;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_start != null || _entry.isCompleted) return;
    if (MediaQuery.of(context).disableAnimations) {
      _entry.value = 1;
      return;
    }
    _start = Timer(widget.baseDelay + widget.spec.delay, () {
      if (!mounted) return;
      _entry.forward().whenComplete(() {
        if (!mounted || !widget.spec.isLoop) return;
        setState(() => _loop = AnimationController(vsync: this, duration: widget.spec.loopDuration)..repeat());
      });
    });
  }

  @override
  void dispose() {
    _start?.cancel();
    _entry.dispose();
    _loop?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Widget child = widget.child;
    final loop = _loop;
    if (loop != null) child = _Loop(name: widget.spec.name, animation: loop, child: child);
    return AnimatedBuilder(
      animation: _entry,
      child: child,
      builder: (context, child) => _entryTransform(widget.spec.entry, _entry.value, child!),
    );
  }
}

/// One entry frame at progress [t] (0..1), eased like the playground's
/// cubic-bezier(0.22, 1, 0.36, 1).
Widget _entryTransform(String name, double t, Widget child) {
  const ease = Cubic(0.22, 1, 0.36, 1);
  final e = ease.transform(t);
  final opacity = Curves.easeOut.transform(t);
  switch (name) {
    case 'fadeIn':
      return Opacity(opacity: opacity, child: child);
    case 'slideLeft':
      return Opacity(opacity: opacity, child: Transform.translate(offset: Offset(28 * (1 - e), 0), child: child));
    case 'scaleIn':
      return Opacity(opacity: opacity, child: Transform.scale(scale: 0.92 + 0.08 * e, child: child));
    case 'bounce':
      final b = Curves.elasticOut.transform(t);
      return Opacity(opacity: opacity, child: Transform.scale(scale: 0.6 + 0.4 * b, child: child));
    default:
      return Opacity(opacity: opacity, child: Transform.translate(offset: Offset(0, 14 * (1 - e)), child: child));
  }
}

class _Loop extends StatelessWidget {
  const _Loop({required this.name, required this.animation, required this.child});

  final String name;
  final Animation<double> animation;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (name == 'shimmer') return _Shimmer(animation: animation, child: child);
    return AnimatedBuilder(
      animation: animation,
      child: child,
      builder: (context, child) {
        final wave = math.sin(animation.value * 2 * math.pi);
        switch (name) {
          case 'pulse':
            return Transform.scale(scale: 1 + 0.025 * (wave + 1), child: child);
          case 'float':
            return Transform.translate(offset: Offset(0, -5 * (wave + 1) / 2), child: child);
          case 'wiggle':
            return Transform.rotate(angle: 0.035 * wave, child: child);
          default:
            return child!;
        }
      },
    );
  }
}

/// A band of light sweeping across, clipped to the component's rounded shape.
class _Shimmer extends StatelessWidget {
  const _Shimmer({required this.animation, required this.child});

  final Animation<double> animation;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        Positioned.fill(
          child: IgnorePointer(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: AnimatedBuilder(
                animation: animation,
                builder: (context, _) {
                  // Sweep during the first 60% of each cycle, then rest
                  final t = (animation.value / 0.6).clamp(0.0, 1.0);
                  return FractionallySizedBox(
                    widthFactor: 0.45,
                    alignment: Alignment(-2.2 + 4.4 * Curves.easeInOut.transform(t), 0),
                    child: const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: [Color(0x00FFFFFF), Color(0x73FFFFFF), Color(0x00FFFFFF)]),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ],
    );
  }
}
