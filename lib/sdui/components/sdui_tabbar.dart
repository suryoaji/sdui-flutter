import 'dart:ui';

import 'package:flutter/material.dart';

import '../sdui_action.dart';
import '../sdui_scope.dart';

/// A floating capsule navigation bar with Material 3 tonal colours, the same
/// one the playground draws on the iPhone 18 Pro and Pixel 11 Pro: inactive
/// tabs show only the icon, the active tab widens into a pill with its label.
class SduiTabbar extends StatelessWidget {
  const SduiTabbar({super.key, required this.spec, required this.current, required this.onScreen});

  final Map<String, dynamic> spec;
  final String current;
  final ValueChanged<String> onScreen;

  @override
  Widget build(BuildContext context) {
    final items = (spec['items'] is List ? spec['items'] as List : const []).whereType<Map>().take(5).toList();
    if (items.isEmpty) return const SizedBox.shrink();
    var active = (spec['active'] is num ? (spec['active'] as num).toInt() : 0).clamp(0, items.length - 1);
    for (var i = 0; i < items.length; i++) {
      if (items[i]['screen'] == current) active = i;
    }
    final dark = Theme.of(context).brightness == Brightness.dark;
    final surface = dark ? const Color(0xFF2B2930) : const Color(0xFFF3EDF7);
    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: surface.withValues(alpha: 0.88),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: dark ? const Color(0x1AFFFFFF) : const Color(0x99FFFFFF), width: 0.5),
          ),
          // The active tab takes 2.4 shares of the width, the others one each,
          // so switching tabs slides the space from one to the next
          child: LayoutBuilder(
            builder: (context, constraints) {
              final share = constraints.maxWidth / (items.length - 1 + 2.4);
              return Row(
                children: [
                  for (var i = 0; i < items.length; i++)
                    _Tab(
                      width: share * (i == active ? 2.4 : 1),
                      emoji: items[i]['emoji']?.toString() ?? '',
                      label: items[i]['label']?.toString() ?? '',
                      active: i == active,
                      onTap: () {
                        final screen = items[i]['screen'];
                        if (screen is String && screen.isNotEmpty) {
                          onScreen(screen);
                        } else {
                          final action = SduiAction.fromJson(items[i]['action']);
                          if (action != null) SduiScope.of(context).onAction(action);
                        }
                      },
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.width,
    required this.emoji,
    required this.label,
    required this.active,
    required this.onTap,
  });

  final double width;
  final String emoji;
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final indicator = dark ? const Color(0xFF4A4458) : const Color(0xFFE8DEF8);
    final on = dark ? const Color(0xFFE6E0E9) : const Color(0xFF1D1B20);
    const curve = Cubic(0.2, 0, 0, 1);
    const duration = Duration(milliseconds: 500);
    return Semantics(
      button: true,
      selected: active,
      label: label,
      child: AnimatedContainer(
        duration: duration,
        curve: curve,
        width: width,
        height: 44,
        decoration: BoxDecoration(
          color: active ? indicator : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: BorderRadius.circular(999),
            onTap: onTap,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedOpacity(
                  duration: const Duration(milliseconds: 250),
                  opacity: active ? 1 : 0.7,
                  child: AnimatedScale(
                    duration: duration,
                    curve: Curves.elasticOut,
                    scale: active ? 1.06 : 1,
                    child: Text(emoji, style: const TextStyle(fontSize: 19, height: 1)),
                  ),
                ),
                // The label slides out of the pill as it widens
                Flexible(
                  child: AnimatedSize(
                    duration: duration,
                    curve: curve,
                    child:
                        active
                            ? Padding(
                              padding: const EdgeInsets.only(left: 6),
                              child: Text(
                                label,
                                maxLines: 1,
                                overflow: TextOverflow.fade,
                                softWrap: false,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.2,
                                  color: on,
                                ),
                              ),
                            )
                            : const SizedBox.shrink(),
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

/// The same tabs as a floating side rail, for wide screens such as the
/// unfolded iPhone Duo: icons only, the active one on an indicator, the label
/// as a tooltip.
class SduiTabRail extends StatelessWidget {
  const SduiTabRail({super.key, required this.spec, required this.current, required this.onScreen});

  final Map<String, dynamic> spec;
  final String current;
  final ValueChanged<String> onScreen;

  @override
  Widget build(BuildContext context) {
    final items = (spec['items'] is List ? spec['items'] as List : const []).whereType<Map>().take(5).toList();
    if (items.isEmpty) return const SizedBox.shrink();
    var active = (spec['active'] is num ? (spec['active'] as num).toInt() : 0).clamp(0, items.length - 1);
    for (var i = 0; i < items.length; i++) {
      if (items[i]['screen'] == current) active = i;
    }
    final dark = Theme.of(context).brightness == Brightness.dark;
    final surface = dark ? const Color(0xFF2B2930) : const Color(0xFFF3EDF7);
    final indicator = dark ? const Color(0xFF4A4458) : const Color(0xFFE8DEF8);
    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: surface.withValues(alpha: 0.88),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: dark ? const Color(0x1AFFFFFF) : const Color(0x99FFFFFF), width: 0.5),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < items.length; i++)
                Padding(
                  padding: EdgeInsets.only(top: i == 0 ? 0 : 6),
                  child: Tooltip(
                    message: items[i]['label']?.toString() ?? '',
                    child: Semantics(
                      button: true,
                      selected: i == active,
                      label: items[i]['label']?.toString(),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 400),
                        curve: const Cubic(0.2, 0, 0, 1),
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: i == active ? indicator : Colors.transparent,
                          borderRadius: BorderRadius.circular(22),
                        ),
                        child: Material(
                          type: MaterialType.transparency,
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: () {
                              final screen = items[i]['screen'];
                              if (screen is String && screen.isNotEmpty) {
                                onScreen(screen);
                              } else {
                                final action = SduiAction.fromJson(items[i]['action']);
                                if (action != null) SduiScope.of(context).onAction(action);
                              }
                            },
                            child: Center(
                              child: AnimatedOpacity(
                                duration: const Duration(milliseconds: 250),
                                opacity: i == active ? 1 : 0.6,
                                child: Text(
                                  items[i]['emoji']?.toString() ?? '',
                                  style: const TextStyle(fontSize: 19, height: 1),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
