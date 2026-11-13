import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'data/payload_repository.dart';
import 'screens/sdui_page.dart';

void main() => runApp(SduiApp(repository: PayloadRepository()));

/// Renders the server-driven UI payloads from the suryoaji.github.io
/// playground natively in Flutter.
class SduiApp extends StatefulWidget {
  const SduiApp({super.key, required this.repository});

  final PayloadRepository repository;

  @override
  State<SduiApp> createState() => _SduiAppState();
}

class _SduiAppState extends State<SduiApp> {
  ThemeMode _themeMode = ThemeMode.system;

  @override
  Widget build(BuildContext context) {
    ThemeData theme(Brightness brightness) => ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF6D28D9), brightness: brightness),
    );
    return MaterialApp(
      title: 'SDUI',
      debugShowCheckedModeBanner: false,
      theme: theme(Brightness.light),
      darkTheme: theme(Brightness.dark),
      themeMode: _themeMode,
      supportedLocales: const [Locale('en'), Locale('id')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: SduiPage(
        repository: widget.repository,
        themeMode: _themeMode,
        onThemeMode: (mode) => setState(() => _themeMode = mode),
      ),
    );
  }
}
