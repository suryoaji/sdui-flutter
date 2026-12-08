import 'package:flutter/material.dart';

import '../data/payload_repository.dart';
import '../sdui/sdui_action.dart';
import '../sdui/sdui_renderer.dart';
import '../sdui/sdui_scope.dart';
import '../sdui/sdui_strings.dart';
import '../sdui/sdui_style.dart';

/// The app shell around a payload: the current screen, the floating tab bar
/// from the payload, and a small toolbar to switch presets, load a URL or a
/// playground share link, and change the app version or appearance.
class SduiPage extends StatefulWidget {
  const SduiPage({super.key, required this.repository, required this.themeMode, required this.onThemeMode});

  final PayloadRepository repository;
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeMode;

  @override
  State<SduiPage> createState() => _SduiPageState();
}

class _SduiPageState extends State<SduiPage> {
  final _formValues = <String, Map<String, Object?>>{};
  final _formTouched = <String, Set<String>>{};
  final _scroll = ScrollController();

  List<PresetRef> _presets = const [];
  PresetRef? _preset;
  LoadedPayload? _loaded;
  String _screen = 'home';
  int _appVersion = 2;
  bool _showSkipped = false;

  /// Bumped on every new payload so its entry animations play again; a tab
  /// switch keeps it and only fades the content.
  int _generation = 0;
  bool _fromTab = false;

  @override
  void initState() {
    super.initState();
    _start();
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _start() async {
    final presets = await widget.repository.presets();
    setState(() => _presets = presets);
    // The last good payload from the network wins over the bundled default
    final cached = await widget.repository.cached();
    if (cached != null) {
      _show(cached);
    } else {
      await _openPreset(presets.first);
    }
  }

  Future<void> _openPreset(PresetRef ref) async {
    _preset = ref;
    _show(await widget.repository.bundled(ref));
  }

  Future<void> _openUrl(String input) async {
    try {
      final loaded = await widget.repository.fetch(input);
      _preset = null;
      _show(loaded);
      if (loaded.notice != null) _message('Showing the cached copy: ${loaded.notice}');
    } catch (e) {
      _message('Could not load the payload: $e');
    }
  }

  void _show(LoadedPayload loaded) {
    if (!mounted) return;
    setState(() {
      _loaded = loaded;
      _screen = 'home';
      _generation++;
      _fromTab = false;
    });
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  void _openScreen(String id) {
    final payload = _loaded?.payload;
    if (payload == null || payload.screenById(id) == null) return;
    // Tapping the tab you're already on scrolls to the top
    if (id == _screen) {
      if (_scroll.hasClients) {
        _scroll.animateTo(0, duration: const Duration(milliseconds: 400), curve: Curves.easeOutCubic);
      }
      return;
    }
    setState(() {
      _screen = id;
      _fromTab = true;
    });
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  void _message(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(text), behavior: SnackBarBehavior.floating, duration: const Duration(seconds: 2)),
      );
  }

  /// A real app would route here; the demo says what the server asked for.
  void _onAction(SduiAction action) {
    if (action.type == 'navigate' && _loaded?.payload.screenById(action.to.replaceFirst('/', '')) != null) {
      _openScreen(action.to.replaceFirst('/', ''));
      return;
    }
    if (action.type == 'submit') return;
    _message(SduiStrings.of(context).action(action.type, action.to));
  }

  @override
  Widget build(BuildContext context) {
    final loaded = _loaded;
    final brightness = Theme.of(context).brightness;
    if (loaded == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    final payload = loaded.payload;
    final screen = payload.screenById(_screen) ?? payload.screen;
    final tabbar = payload.tabbar;
    final wide = sduiIsWide(context);
    // The rail (56 wide) sits in the right-hand safe area when there is one,
    // like the status column on the unfolded Duo, so it costs no content width
    final safe = MediaQuery.paddingOf(context);
    final railInSafeArea = safe.right >= 56;
    final background = screenBackground(screen.background ?? payload.screen.background, brightness);

    return SduiScope(
      appVersion: _appVersion,
      onAction: _onAction,
      showMessage: _message,
      formValues: _formValues,
      formTouched: _formTouched,
      showSkipped: _showSkipped,
      child: Scaffold(
        backgroundColor: background,
        extendBody: true,
        appBar: AppBar(
          backgroundColor: background,
          surfaceTintColor: Colors.transparent,
          titleSpacing: 16,
          title: _Origin(loaded: loaded, appVersion: _appVersion),
          actions: [
            IconButton(
              tooltip: 'Presets',
              icon: const Icon(Icons.dashboard_customize_outlined),
              onPressed: _pickPreset,
            ),
            IconButton(tooltip: 'Load from URL or share link', icon: const Icon(Icons.link), onPressed: _askUrl),
            PopupMenuButton<String>(
              tooltip: 'Options',
              onSelected: (value) {
                switch (value) {
                  case 'v1':
                  case 'v2':
                    setState(() => _appVersion = value == 'v1' ? 1 : 2);
                  case 'skipped':
                    setState(() => _showSkipped = !_showSkipped);
                  case 'light':
                    widget.onThemeMode(ThemeMode.light);
                  case 'dark':
                    widget.onThemeMode(ThemeMode.dark);
                  case 'system':
                    widget.onThemeMode(ThemeMode.system);
                }
              },
              itemBuilder:
                  (context) => [
                    CheckedPopupMenuItem(
                      value: 'v1',
                      checked: _appVersion == 1,
                      child: const Text('App v1 (no countdown)'),
                    ),
                    CheckedPopupMenuItem(value: 'v2', checked: _appVersion == 2, child: const Text('App v2 (latest)')),
                    CheckedPopupMenuItem(
                      value: 'skipped',
                      checked: _showSkipped,
                      child: const Text('Show skipped components'),
                    ),
                    const PopupMenuDivider(),
                    CheckedPopupMenuItem(
                      value: 'system',
                      checked: widget.themeMode == ThemeMode.system,
                      child: const Text('System appearance'),
                    ),
                    CheckedPopupMenuItem(
                      value: 'light',
                      checked: widget.themeMode == ThemeMode.light,
                      child: const Text('Light'),
                    ),
                    CheckedPopupMenuItem(
                      value: 'dark',
                      checked: widget.themeMode == ThemeMode.dark,
                      child: const Text('Dark'),
                    ),
                  ],
            ),
          ],
        ),
        body: Stack(
          children: [
            Positioned.fill(
              child: AnimatedSwitcher(
                duration: Duration(milliseconds: _fromTab ? 220 : 0),
                child: KeyedSubtree(
                  key: ValueKey('$_generation/$_screen/$_appVersion/$_showSkipped'),
                  child: SduiScreenView(
                    screen: screen,
                    animate: !_fromTab,
                    controller: _scroll,
                    bottomInset: tabbar == null || wide ? 0 : 84,
                    // The rail is 56 wide and floats 12 from the edge
                    endInset: railInSafeArea || tabbar == null || !wide ? 0 : 68,
                  ),
                ),
              ),
            ),
            // Wide screens move the tabs to a rail on the trailing edge
            if (tabbar != null && wide)
              Positioned(
                right: railInSafeArea ? (safe.right - 56) / 2 : 12 + safe.right,
                bottom: 24 + safe.bottom,
                child: SduiTabbarView(spec: tabbar, current: _screen, onScreen: _openScreen, vertical: true),
              ),
          ],
        ),
        bottomNavigationBar:
            tabbar == null || wide
                ? null
                : SafeArea(
                  minimum: const EdgeInsets.fromLTRB(14, 0, 14, 12),
                  child: SduiTabbarView(spec: tabbar, current: _screen, onScreen: _openScreen),
                ),
      ),
    );
  }

  Future<void> _pickPreset() async {
    final picked = await showModalBottomSheet<PresetRef>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        final themes = <String, List<PresetRef>>{};
        for (final p in _presets) {
          themes.putIfAbsent(p.theme, () => []).add(p);
        }
        return SafeArea(
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            children: [
              for (final entry in themes.entries) ...[
                Padding(
                  padding: const EdgeInsets.only(top: 8, bottom: 6),
                  child: Text(_title(entry.key), style: Theme.of(context).textTheme.titleSmall),
                ),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final p in entry.value)
                      ChoiceChip(
                        label: Text(_title(p.preset)),
                        selected: p.file == _preset?.file,
                        onSelected: (_) => Navigator.pop(context, p),
                      ),
                  ],
                ),
              ],
            ],
          ),
        );
      },
    );
    if (picked != null) await _openPreset(picked);
  }

  Future<void> _askUrl() async {
    final input = await showDialog<String>(context: context, builder: (context) => const _LoadPayloadDialog());
    if (input != null && input.trim().isNotEmpty) await _openUrl(input);
  }

  static String _title(String id) => switch (id) {
    'lending' => 'Micro-lending',
    'food' => 'Food delivery',
    'travel' => 'Travel',
    'learning' => 'Online learning',
    'campaign' => 'Seasonal campaign',
    'experiment' => 'Experiment B',
    'countdown' => 'New component',
    _ => id[0].toUpperCase() + id.substring(1),
  };
}

class _Origin extends StatelessWidget {
  const _Origin({required this.loaded, required this.appVersion});

  final LoadedPayload loaded;
  final int appVersion;

  @override
  Widget build(BuildContext context) {
    final palette = SduiPalette.of(context);
    final origin = switch (loaded.origin) {
      PayloadOrigin.bundled => 'bundled',
      PayloadOrigin.network => 'network',
      PayloadOrigin.cache => 'cached',
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('SDUI', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: palette.text)),
        Text(
          '$origin · ${loaded.label} · app v$appVersion',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontSize: 11, color: palette.muted),
        ),
      ],
    );
  }
}

/// Asks for a payload URL or a playground share link. It owns its text
/// controller, so the controller lives until the dialog has finished closing:
/// disposing it as soon as the dialog returned broke the closing animation.
class _LoadPayloadDialog extends StatefulWidget {
  const _LoadPayloadDialog();

  @override
  State<_LoadPayloadDialog> createState() => _LoadPayloadDialogState();
}

class _LoadPayloadDialogState extends State<_LoadPayloadDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Load a payload'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        keyboardType: TextInputType.url,
        decoration: const InputDecoration(
          hintText: 'https://…/payload.json or a playground share link',
          border: OutlineInputBorder(),
        ),
        onSubmitted: (v) => Navigator.pop(context, v),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(onPressed: () => Navigator.pop(context, _controller.text), child: const Text('Load')),
      ],
    );
  }
}
