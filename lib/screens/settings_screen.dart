import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/calculator_model.dart';
import '../services/preferences_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _prefs = PreferencesService();
  String _themeMode = 'system';
  double _fontScale = 1.0;
  int _decimalPlaces = 6;
  late Future<List<String>> _historyFuture;

  @override
  void initState() {
    super.initState();
    _load();
    _historyFuture = _prefs.loadHistory();
  }

  Future<void> _load() async {
    final theme = await _prefs.loadThemeMode();
    final scale = await _prefs.loadFontScale();
    final places = await _prefs.loadDecimalPlaces();
    setState(() {
      _themeMode = theme;
      _fontScale = scale;
      _decimalPlaces = places;
    });
  }

  Future<void> _saveTheme(String theme) async {
    await _prefs.saveThemeMode(theme);
    setState(() => _themeMode = theme);
    // Note: main.dart currently reads prefs at startup. If you want live theme switching,
    // you'll need to wire a ThemeNotifier in the app root.
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Theme saved. App restart may be required to apply.')),
      );
    }
  }

  Future<void> _clearStoredHistory() async {
    await _prefs.saveHistory([]);
    setState(() {
      _historyFuture = Future.value([]);
    });
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Stored history cleared')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final calc = context.watch<CalculatorModel>();

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Theme', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'light', label: Text('Light')),
              ButtonSegment(value: 'dark', label: Text('Dark')),
              ButtonSegment(value: 'system', label: Text('System')),
            ],
            selected: <String>{_themeMode},
            onSelectionChanged: (set) {
              // SegmentedButton gives a Set; take the first (only) value
              final val = set.first;
              _saveTheme(val);
            },
          ),

          const SizedBox(height: 24),
          Text('Font size: ${_fontScale.toStringAsFixed(2)}x'),
          Slider(
            value: _fontScale,
            min: 0.8,
            max: 1.6,
            divisions: 8,
            onChanged: (v) => setState(() => _fontScale = v),
            onChangeEnd: (v) async {
              await _prefs.saveFontScale(v);
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Font size saved')),
                );
              }
            },
          ),

          const SizedBox(height: 24),
          Text('Decimal places: $_decimalPlaces'),
          Slider(
            value: _decimalPlaces.toDouble(),
            min: 0,
            max: 10,
            divisions: 10,
            label: '$_decimalPlaces',
            onChanged: (v) {
              final r = v.round();
              setState(() => _decimalPlaces = r);
              // Update the calculator model live so the preview/result reflects the change
              calc.setDecimalPlaces(r);
            },
            onChangeEnd: (v) async {
              await _prefs.saveDecimalPlaces(v.round());
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Decimal places saved')),
                );
              }
            },
          ),

          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Stored history', style: TextStyle(fontWeight: FontWeight.bold)),
              TextButton.icon(
                onPressed: _clearStoredHistory,
                icon: const Icon(Icons.delete_outline),
                label: const Text('Clear'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          FutureBuilder<List<String>>(
            future: _historyFuture,
            builder: (context, snap) {
              if (snap.connectionState == ConnectionState.waiting) {
                return const SizedBox(height: 80, child: Center(child: CircularProgressIndicator()));
              }
              final items = snap.data ?? [];
              if (items.isEmpty) return const Text('No stored history.');
              return Column(
                children: items.take(50).map((e) => ListTile(title: Text(e))).toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}
