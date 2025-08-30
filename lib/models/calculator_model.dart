import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:math_expressions/math_expressions.dart';

class CalculatorModel extends ChangeNotifier {
  String _expression = '';
  String _display = '0';
  double _memory = 0.0;
  int decimalPlaces;

  final List<String> _history = [];

  CalculatorModel({this.decimalPlaces = 6});

  String get display => _display;
  String get expression => _expression;
  List<String> get history => List.unmodifiable(_history);
  double get memory => _memory;

  void clearAll() {
    _expression = '';
    _display = '0';
    notifyListeners();
  }

  void backspace() {
    if (_expression.isNotEmpty) {
      _expression = _expression.substring(0, _expression.length - 1);
      _evaluatePreview();
      notifyListeners();
    }
  }

  void input(String token) {
    if (token == '×') token = '*';
    if (token == '÷') token = '/';
    if (token == 'π') token = math.pi.toString();
    if (token == 'e') token = math.e.toString();
    if (token == '√') token = 'sqrt(';
    if (token == '%') token = '/100';
    _expression += token;
    _evaluatePreview();
    notifyListeners();
  }

  void toggleSign() {
    if (_expression.isEmpty) return;
    _expression = '(-1)*($_expression)';
    _evaluatePreview();
    notifyListeners();
  }

  void setDecimalPlaces(int places) {
    decimalPlaces = places;
    _evaluatePreview();
    notifyListeners();
  }

  void equals() {
    try {
      final res = _safeEvaluate(_expression);
      final rounded = _round(res, decimalPlaces);
      final resultStr = _formatNumber(rounded);
      _display = resultStr;
      _history.insert(0, '$_expression = $resultStr');
      _expression = rounded.toString();
    } catch (_) {
      _display = 'Error';
    }
    notifyListeners();
  }

  void memoryClear() { _memory = 0.0; notifyListeners(); }
  void memoryRecall() { _expression += _memory.toString(); _evaluatePreview(); notifyListeners(); }
  void memoryAdd() { final v = _currentValue(); if (v != null) _memory += v; notifyListeners(); }
  void memorySubtract() { final v = _currentValue(); if (v != null) _memory -= v; notifyListeners(); }

  double? _currentValue() {
    try {
      if (_display == 'Error') return null;
      return double.parse(_display);
    } catch (_) {
      try { return _safeEvaluate(_expression); } catch (_) { return null; }
    }
  }

  void _evaluatePreview() {
    if (_expression.isEmpty) { _display = '0'; return; }
    try {
      final res = _safeEvaluate(_expression);
      final rounded = _round(res, decimalPlaces);
      _display = _formatNumber(rounded);
    } catch (_) {}
  }

  double _safeEvaluate(String expr) {
    String e = expr;
    Parser p = Parser();
    ContextModel cm = ContextModel();
    final Expression parsed = p.parse(e);
    final val = parsed.evaluate(EvaluationType.REAL, cm);
    return (val as num).toDouble();
  }

  double _round(double value, int places) {
    final mod = math.pow(10.0, places);
    return (value * mod).round() / mod;
  }

  String _formatNumber(double n) {
    String s = n.toStringAsFixed(decimalPlaces);
    if (s.contains('.')) {
      s = s.replaceFirst(RegExp(r'0+$'), '');
      s = s.replaceFirst(RegExp(r'\.$'), '');
    }
    return s;
  }
}
