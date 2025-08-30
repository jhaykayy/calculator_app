import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'screens/calculator_screen.dart';
import 'screens/settings_screen.dart';
import 'models/calculator_model.dart';
import 'services/preferences_service.dart';
import 'theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const CalcitApp());
}

class CalcitApp extends StatefulWidget {
  const CalcitApp({super.key});

  @override
  State<CalcitApp> createState() => _CalcitAppState();
}

class _CalcitAppState extends State<CalcitApp> {
  final _prefs = PreferencesService();
  String _themeMode = 'system';
  double _fontScale = 1.0;
  int _decimalPlaces = 6;

  @override
  void initState() {
    super.initState();
    _loadPrefs();
  }

  Future<void> _loadPrefs() async {
    final mode = await _prefs.loadThemeMode();
    final scale = await _prefs.loadFontScale();
    final places = await _prefs.loadDecimalPlaces();
    setState(() {
      _themeMode = mode;
      _fontScale = scale;
      _decimalPlaces = places;
    });
  }

  ThemeMode get themeMode {
    switch (_themeMode) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => CalculatorModel(decimalPlaces: _decimalPlaces),
      child: Builder(
        builder: (context) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'Calcit',
            theme: buildLightTheme(_fontScale),
            darkTheme: buildDarkTheme(_fontScale),
            themeMode: themeMode,
            routes: {
              '/': (_) => const CalculatorScreen(),
              '/settings': (_) => const SettingsScreen(),
            },
          );
        },
      ),
    );
  }
}
