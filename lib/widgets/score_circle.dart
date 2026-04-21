import 'package:flutter/material.dart';
import '../core/app_theme.dart';

/// Reusable score circle widget showing progress with value in center.
class ScoreCircle extends StatelessWidget {
  final int score;
  final int total;
  final double size;
  final double strokeWidth;

  const ScoreCircle({
    super.key,
    required this.score,
    required this.total,
    this.size = 200,
    this.strokeWidth = 12,
  });

  @override
  Widget build(BuildContext context) {
    final percentage = total > 0 ? (score / total * 100).round() : 0;
    final colorScheme = Theme.of(context).colorScheme;
    final brightness = Theme.of(context).brightness;

    Color getScoreColor() {
      return AppTheme.getScoreColor(percentage.toDouble(), brightness);
    }

    return Stack(
      alignment: Alignment.center,
      children: [
        SizedBox(
          width: size,
          height: size,
          child: CircularProgressIndicator(
            value: percentage / 100,
            strokeWidth: strokeWidth,
            backgroundColor: colorScheme.onSurface.withValues(alpha: 0.1),
            color: getScoreColor(),
          ),
        ),
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '$score / $total',
              style: TextStyle(
                fontSize: size * 0.18,
                fontWeight: FontWeight.bold,
                color: colorScheme.onSurface,
              ),
            ),
            Text(
              '$percentage%',
              style: TextStyle(
                fontSize: size * 0.12,
                color: getScoreColor(),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
