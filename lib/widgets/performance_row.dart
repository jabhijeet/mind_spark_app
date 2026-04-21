import 'package:flutter/material.dart';

class PerformanceRow extends StatelessWidget {
  final String label;
  final String value;
  final double progress;
  final Color color;

  const PerformanceRow({
    super.key,
    required this.label,
    required this.value,
    required this.progress,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: const TextStyle(fontSize: 14)),
              Text(value, style: TextStyle(fontWeight: FontWeight.bold, color: color)),
            ],
          ),
          const SizedBox(height: 4),
          LinearProgressIndicator(
            value: progress,
            backgroundColor: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.1),
            color: color,
            minHeight: 4,
          ),
        ],
      ),
    );
  }
}
