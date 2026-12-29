import 'package:flutter/material.dart';

/// Compact monochrome GitHub mark paired with a repository link label for
/// shareable cards and posters.
class NouveauRepoAttribution extends StatelessWidget {
  const NouveauRepoAttribution({
    super.key,
    required this.label,
    required this.color,
    this.iconSize = 11.5,
    this.fontSize = 10.0,
    this.gap = 4.5,
  });

  final String label;
  final Color color;
  final double iconSize;
  final double fontSize;
  final double gap;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.labelSmall?.copyWith(
      color: color,
      fontSize: fontSize,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.1,
      height: 1.2,
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox.square(
          dimension: iconSize,
          child: CustomPaint(painter: _GitHubMarkPainter(color)),
        ),
        SizedBox(width: gap),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: style,
          ),
        ),
      ],
    );
  }
}

class _GitHubMarkPainter extends CustomPainter {
  const _GitHubMarkPainter(this.color);

  final Color color;

  // Standard 24×24 GitHub octocat silhouette scaled cleanly to any icon size.
  static final Path _path = Path()
    ..moveTo(12, 1.5)
    ..cubicTo(6.2, 1.5, 1.5, 6.2, 1.5, 12)
    ..cubicTo(1.5, 16.65, 4.5, 20.58, 8.68, 21.97)
    ..cubicTo(9.2, 22.07, 9.4, 21.74, 9.4, 21.46)
    ..lineTo(9.4, 19.65)
    ..cubicTo(6.48, 20.28, 5.86, 18.24, 5.86, 18.24)
    ..cubicTo(5.38, 17.03, 4.69, 16.71, 4.69, 16.71)
    ..cubicTo(3.74, 16.06, 4.76, 16.07, 4.76, 16.07)
    ..cubicTo(5.81, 16.15, 6.37, 17.15, 6.37, 17.15)
    ..cubicTo(7.3, 18.75, 8.82, 18.29, 9.42, 18.02)
    ..cubicTo(9.51, 17.34, 9.79, 16.88, 10.09, 16.62)
    ..cubicTo(7.76, 16.36, 5.31, 15.46, 5.31, 11.43)
    ..cubicTo(5.31, 10.28, 5.72, 9.35, 6.39, 8.61)
    ..cubicTo(6.28, 8.34, 5.92, 7.28, 6.49, 5.83)
    ..cubicTo(6.49, 5.83, 7.37, 5.55, 9.38, 6.91)
    ..cubicTo(10.22, 6.68, 11.11, 6.56, 12, 6.56)
    ..cubicTo(12.89, 6.56, 13.78, 6.68, 14.62, 6.91)
    ..cubicTo(16.63, 5.55, 17.51, 5.83, 17.51, 5.83)
    ..cubicTo(18.08, 7.28, 17.72, 8.34, 17.61, 8.61)
    ..cubicTo(18.28, 9.35, 18.69, 10.28, 18.69, 11.43)
    ..cubicTo(18.69, 15.47, 16.24, 16.35, 13.9, 16.61)
    ..cubicTo(14.28, 16.93, 14.61, 17.56, 14.61, 18.53)
    ..lineTo(14.61, 21.46)
    ..cubicTo(14.61, 21.74, 14.8, 22.08, 15.33, 21.97)
    ..cubicTo(19.51, 20.58, 22.5, 16.65, 22.5, 12)
    ..cubicTo(22.5, 6.2, 17.8, 1.5, 12, 1.5)
    ..close();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 24.0, size.height / 24.0);
    canvas.drawPath(_path, Paint()..color = color);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_GitHubMarkPainter oldDelegate) =>
      oldDelegate.color != color;
}
