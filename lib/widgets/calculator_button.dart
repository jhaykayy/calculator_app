import 'package:flutter/material.dart';

class CalculatorButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final bool isPrimary;
  final bool isWide;

  const CalculatorButton({
    super.key,
    required this.label,
    this.onTap,
    this.isPrimary = false,
    this.isWide = false,
  });

  @override
  Widget build(BuildContext context) {
    final textStyle = Theme.of(context).textTheme.titleLarge;
    return SizedBox(
      width: isWide ? double.infinity : null,
      child: Padding(
        padding: const EdgeInsets.all(6.0),
        child: ElevatedButton(
          onPressed: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Text(label, style: textStyle),
          ),
        ),
      ),
    );
  }
}
