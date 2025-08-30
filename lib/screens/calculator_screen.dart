import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/calculator_model.dart';
import '../widgets/calculator_button.dart';
import '../widgets/display.dart';
import '../services/preferences_service.dart';

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  final _prefs = PreferencesService();

  @override
  void dispose() {
    final calc = context.read<CalculatorModel>();
    _prefs.saveHistory(calc.history);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final calc = context.watch<CalculatorModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Calcit'),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () async {
              final history = await _prefs.loadHistory();
              if (!mounted) return;
              showModalBottomSheet(
                context: context,
                showDragHandle: true,
                builder: (_) => ListView(
                  padding: const EdgeInsets.all(16),
                  children: history.isEmpty
                    ? const [Text('No history yet.')]
                    : history.map((e) => ListTile(title: Text(e))).toList(),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.of(context).pushNamed('/settings'),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            Display(expression: calc.expression, value: calc.display),
            const SizedBox(height: 8),
            Expanded(
              child: GridView.count(
                crossAxisCount: 5,
                children: [
                  CalculatorButton(label: 'MC', onTap: () => calc.memoryClear()),
                  CalculatorButton(label: 'MR', onTap: () => calc.memoryRecall()),
                  CalculatorButton(label: 'M+', onTap: () => calc.memoryAdd()),
                  CalculatorButton(label: 'M-', onTap: () => calc.memorySubtract()),
                  CalculatorButton(label: '⌫', onTap: () => calc.backspace()),

                  CalculatorButton(label: 'sin', onTap: () => calc.input('sin(')),
                  CalculatorButton(label: 'cos', onTap: () => calc.input('cos(')),
                  CalculatorButton(label: 'tan', onTap: () => calc.input('tan(')),
                  CalculatorButton(label: 'log', onTap: () => calc.input('log(')),
                  CalculatorButton(label: 'ln', onTap: () => calc.input('ln(')),

                  CalculatorButton(label: '(', onTap: () => calc.input('(')),
                  CalculatorButton(label: ')', onTap: () => calc.input(')')),
                  CalculatorButton(label: '^', onTap: () => calc.input('^')),
                  CalculatorButton(label: '√', onTap: () => calc.input('√')),
                  CalculatorButton(label: '%', onTap: () => calc.input('%')),

                  CalculatorButton(label: '7', onTap: () => calc.input('7')),
                  CalculatorButton(label: '8', onTap: () => calc.input('8')),
                  CalculatorButton(label: '9', onTap: () => calc.input('9')),
                  CalculatorButton(label: '÷', onTap: () => calc.input('÷')),
                  CalculatorButton(label: 'C', onTap: () => calc.clearAll()),

                  CalculatorButton(label: '4', onTap: () => calc.input('4')),
                  CalculatorButton(label: '5', onTap: () => calc.input('5')),
                  CalculatorButton(label: '6', onTap: () => calc.input('6')),
                  CalculatorButton(label: '×', onTap: () => calc.input('×')),
                  CalculatorButton(label: '±', onTap: () => calc.toggleSign()),

                  CalculatorButton(label: '1', onTap: () => calc.input('1')),
                  CalculatorButton(label: '2', onTap: () => calc.input('2')),
                  CalculatorButton(label: '3', onTap: () => calc.input('3')),
                  CalculatorButton(label: '-', onTap: () => calc.input('-')),
                  CalculatorButton(label: '=', onTap: () => calc.equals(), isPrimary: true),

                  CalculatorButton(label: '0', onTap: () => calc.input('0')),
                  CalculatorButton(label: '.', onTap: () => calc.input('.')),
                  CalculatorButton(label: 'π', onTap: () => calc.input('π')),
                  CalculatorButton(label: '+', onTap: () => calc.input('+')),
                  CalculatorButton(label: 'e', onTap: () => calc.input('e')),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
