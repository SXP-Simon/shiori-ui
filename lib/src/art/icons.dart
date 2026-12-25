import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../theme/theme.dart';

/// Crisp 24×24 editorial stroke icons crafted for `shiori_ui`.
enum ShioriIcons {
  sun,
  moon,
  bookmark,
  sparkle,
  planet,
  search,
  terminal,
  quote,
  check,
  copy,
  warning,
  info,
  flame,
  bulb,
  shieldAlert,
  play,
  pause,
  music,
  arrowUpRight,
  arrowRight,
  chevronDown,
  chevronRight,
  sliders,
  palette,
  layers,
  chart,
  command,
  close,
  refresh,
  user,
  plus,
  minus,
  eye,
  fileText,
  clock,
  code,
  hash,
  menu,
  grid,
}

/// Renders a geometric [ShioriIcons] glyph on a crisp 24×24 vector coordinate
/// grid with rounded stroke caps and joins.
class ShioriIcon extends StatelessWidget {
  const ShioriIcon(
    this.icon, {
    super.key,
    this.size = 18,
    this.color,
    this.strokeWidth = 1.7,
    this.filled = false,
  });

  final ShioriIcons icon;
  final double size;
  final Color? color;
  final double strokeWidth;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final resolvedColor =
        color ??
        IconTheme.of(context).color ??
        DefaultTextStyle.of(context).style.color ??
        context.colors.foreground;

    return SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: _ShioriIconPainter(
          icon: icon,
          color: resolvedColor,
          strokeWidth: strokeWidth,
          filled: filled,
        ),
      ),
    );
  }
}

class _ShioriIconPainter extends CustomPainter {
  const _ShioriIconPainter({
    required this.icon,
    required this.color,
    required this.strokeWidth,
    required this.filled,
  });

  final ShioriIcons icon;
  final Color color;
  final double strokeWidth;
  final bool filled;

  @override
  void paint(Canvas canvas, Size size) {
    final scaleX = size.width / 24.0;
    final scaleY = size.height / 24.0;
    final scale = math.min(scaleX, scaleY);
    final dx = (size.width - 24.0 * scale) * 0.5;
    final dy = (size.height - 24.0 * scale) * 0.5;

    canvas
      ..save()
      ..translate(dx, dy)
      ..scale(scale, scale);

    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;

    final fill = Paint()
      ..color = color
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    final softFill = Paint()
      ..color = color.withValues(alpha: 0.16)
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    switch (icon) {
      case ShioriIcons.sun:
        _drawSun(canvas, stroke, fill);
      case ShioriIcons.moon:
        _drawMoon(canvas, stroke, fill);
      case ShioriIcons.bookmark:
        _drawBookmark(canvas, stroke, fill);
      case ShioriIcons.sparkle:
        _drawSparkle(canvas, stroke, fill);
      case ShioriIcons.planet:
        _drawPlanet(canvas, stroke, softFill);
      case ShioriIcons.search:
        _drawSearch(canvas, stroke);
      case ShioriIcons.terminal:
        _drawTerminal(canvas, stroke, softFill);
      case ShioriIcons.quote:
        _drawQuote(canvas, stroke, fill);
      case ShioriIcons.check:
        _drawCheck(canvas, stroke);
      case ShioriIcons.copy:
        _drawCopy(canvas, stroke, softFill);
      case ShioriIcons.warning:
        _drawWarning(canvas, stroke, fill, softFill);
      case ShioriIcons.info:
        _drawInfo(canvas, stroke, fill, softFill);
      case ShioriIcons.flame:
        _drawFlame(canvas, stroke, fill);
      case ShioriIcons.bulb:
        _drawBulb(canvas, stroke, softFill);
      case ShioriIcons.shieldAlert:
        _drawShieldAlert(canvas, stroke, fill, softFill);
      case ShioriIcons.play:
        _drawPlay(canvas, stroke, fill);
      case ShioriIcons.pause:
        _drawPause(canvas, stroke, fill);
      case ShioriIcons.music:
        _drawMusic(canvas, stroke, fill);
      case ShioriIcons.arrowUpRight:
        _drawArrowUpRight(canvas, stroke);
      case ShioriIcons.arrowRight:
        _drawArrowRight(canvas, stroke);
      case ShioriIcons.chevronDown:
        _drawChevronDown(canvas, stroke);
      case ShioriIcons.chevronRight:
        _drawChevronRight(canvas, stroke);
      case ShioriIcons.sliders:
        _drawSliders(canvas, stroke);
      case ShioriIcons.palette:
        _drawPalette(canvas, stroke, fill, softFill);
      case ShioriIcons.layers:
        _drawLayers(canvas, stroke, softFill);
      case ShioriIcons.chart:
        _drawChart(canvas, stroke, fill);
      case ShioriIcons.command:
        _drawCommand(canvas, stroke);
      case ShioriIcons.close:
        _drawClose(canvas, stroke);
      case ShioriIcons.refresh:
        _drawRefresh(canvas, stroke);
      case ShioriIcons.user:
        _drawUser(canvas, stroke, softFill);
      case ShioriIcons.plus:
        _drawPlus(canvas, stroke);
      case ShioriIcons.minus:
        _drawMinus(canvas, stroke);
      case ShioriIcons.eye:
        _drawEye(canvas, stroke, fill);
      case ShioriIcons.fileText:
        _drawFileText(canvas, stroke, softFill);
      case ShioriIcons.clock:
        _drawClock(canvas, stroke, softFill);
      case ShioriIcons.code:
        _drawCode(canvas, stroke);
      case ShioriIcons.hash:
        _drawHash(canvas, stroke);
      case ShioriIcons.menu:
        _drawMenu(canvas, stroke);
      case ShioriIcons.grid:
        _drawGrid(canvas, stroke, fill);
    }

    canvas.restore();
  }

  void _drawSun(Canvas canvas, Paint stroke, Paint fill) {
    const center = Offset(12, 12);
    if (filled) {
      canvas.drawCircle(center, 4.3, fill);
    } else {
      canvas.drawCircle(center, 4.2, stroke);
    }
    for (var i = 0; i < 8; i++) {
      final angle = i * math.pi / 4;
      final cos = math.cos(angle);
      final sin = math.sin(angle);
      canvas.drawLine(
        Offset(12 + cos * 7.5, 12 + sin * 7.5),
        Offset(12 + cos * 9.8, 12 + sin * 9.8),
        stroke,
      );
    }
  }

  void _drawMoon(Canvas canvas, Paint stroke, Paint fill) {
    final path = Path()
      ..moveTo(12.2, 3.6)
      ..arcToPoint(
        const Offset(20.4, 14.3),
        radius: const Radius.circular(6.6),
        clockwise: false,
      )
      ..arcToPoint(
        const Offset(12.2, 3.6),
        radius: const Radius.circular(8.8),
      )
      ..close();
    if (filled) {
      canvas.drawPath(path, fill);
    }
    canvas.drawPath(path, stroke);
  }

  void _drawBookmark(Canvas canvas, Paint stroke, Paint fill) {
    final path = Path()
      ..moveTo(6.4, 6.2)
      ..quadraticBezierTo(6.4, 4.0, 8.6, 4.0)
      ..lineTo(15.4, 4.0)
      ..quadraticBezierTo(17.6, 4.0, 17.6, 6.2)
      ..lineTo(17.6, 20.0)
      ..lineTo(12.0, 16.4)
      ..lineTo(6.4, 20.0)
      ..close();
    if (filled) {
      canvas.drawPath(path, fill);
    }
    canvas.drawPath(path, stroke);
  }

  void _drawSparkle(Canvas canvas, Paint stroke, Paint fill) {
    final mainStar = _fourPointStarPath(const Offset(10.6, 12.8), 7.6, 2.05);
    if (filled) {
      canvas.drawPath(mainStar, fill);
    }
    canvas.drawPath(mainStar, stroke);

    final smallStar = _fourPointStarPath(const Offset(18.2, 6.0), 3.1, 0.9);
    if (filled) {
      canvas.drawPath(smallStar, fill);
    } else {
      final thin = Paint()
        ..color = stroke.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1.2, stroke.strokeWidth * 0.85)
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..isAntiAlias = true;
      canvas.drawPath(smallStar, thin);
    }
  }

  Path _fourPointStarPath(Offset center, double outer, double inner) {
    return Path()
      ..moveTo(center.dx, center.dy - outer)
      ..quadraticBezierTo(
        center.dx + inner * 0.45,
        center.dy - inner * 0.45,
        center.dx + outer,
        center.dy,
      )
      ..quadraticBezierTo(
        center.dx + inner * 0.45,
        center.dy + inner * 0.45,
        center.dx,
        center.dy + outer,
      )
      ..quadraticBezierTo(
        center.dx - inner * 0.45,
        center.dy + inner * 0.45,
        center.dx - outer,
        center.dy,
      )
      ..quadraticBezierTo(
        center.dx - inner * 0.45,
        center.dy - inner * 0.45,
        center.dx,
        center.dy - outer,
      )
      ..close();
  }

  void _drawPlanet(Canvas canvas, Paint stroke, Paint softFill) {
    const ringRect = Rect.fromLTWH(-10.0, -3.1, 20.0, 6.2);

    canvas
      ..save()
      ..translate(12, 12)
      ..rotate(-0.42);
    // Back half of the ring sits behind the globe.
    canvas.drawArc(ringRect, math.pi, math.pi, false, stroke);
    canvas.restore();

    if (filled) {
      canvas.drawCircle(
        const Offset(12, 12),
        5.4,
        Paint()
          ..color = stroke.color
          ..style = PaintingStyle.fill
          ..isAntiAlias = true,
      );
    } else {
      canvas.drawCircle(const Offset(12, 12), 5.4, softFill);
    }
    canvas.drawCircle(const Offset(12, 12), 5.4, stroke);

    canvas
      ..save()
      ..translate(12, 12)
      ..rotate(-0.42);
    // Front half wraps smoothly across the planet equator.
    canvas.drawArc(ringRect, 0, math.pi, false, stroke);
    canvas.restore();
  }

  void _drawSearch(Canvas canvas, Paint stroke) {
    canvas.drawCircle(const Offset(10.6, 10.6), 6.2, stroke);
    canvas.drawLine(const Offset(15.2, 15.2), const Offset(19.8, 19.8), stroke);
  }

  void _drawTerminal(Canvas canvas, Paint stroke, Paint softFill) {
    final frame = RRect.fromRectAndRadius(
      const Rect.fromLTWH(3.5, 4.8, 17.0, 14.4),
      const Radius.circular(3.0),
    );
    if (filled) {
      canvas.drawRRect(frame, softFill);
    }
    canvas.drawRRect(frame, stroke);
    final prompt = Path()
      ..moveTo(7.4, 9.6)
      ..lineTo(10.4, 12.1)
      ..lineTo(7.4, 14.6);
    canvas.drawPath(prompt, stroke);
    canvas.drawLine(const Offset(12.6, 14.6), const Offset(16.6, 14.6), stroke);
  }

  void _drawQuote(Canvas canvas, Paint stroke, Paint fill) {
    void glyph(double left) {
      final path = Path()
        ..moveTo(left + 4.8, 10.2)
        ..cubicTo(left + 4.8, 14.0, left + 3.2, 16.4, left + 0.8, 17.6)
        ..lineTo(left + 0.2, 16.2)
        ..cubicTo(left + 1.8, 15.2, left + 2.6, 13.8, left + 2.7, 12.2)
        ..lineTo(left + 1.6, 12.2)
        ..cubicTo(left + 0.4, 12.2, left - 0.3, 11.4, left - 0.3, 10.1)
        ..cubicTo(left - 0.3, 8.2, left + 0.9, 6.8, left + 2.5, 6.8)
        ..cubicTo(left + 4.0, 6.8, left + 4.8, 8.1, left + 4.8, 10.2)
        ..close();
      if (filled) {
        canvas.drawPath(path, fill);
      }
      canvas.drawPath(path, stroke);
    }

    glyph(5.3);
    glyph(13.6);
  }

  void _drawCheck(Canvas canvas, Paint stroke) {
    final path = Path()
      ..moveTo(5.0, 12.6)
      ..lineTo(9.8, 17.4)
      ..lineTo(19.2, 7.2);
    canvas.drawPath(path, stroke);
  }

  void _drawCopy(Canvas canvas, Paint stroke, Paint softFill) {
    final front = RRect.fromRectAndRadius(
      const Rect.fromLTWH(8.6, 8.6, 10.9, 10.9),
      const Radius.circular(2.4),
    );
    if (filled) {
      canvas.drawRRect(front, softFill);
    }
    canvas.drawRRect(front, stroke);
    final back = Path()
      ..moveTo(5.8, 15.4)
      ..quadraticBezierTo(4.5, 15.4, 4.5, 14.0)
      ..lineTo(4.5, 6.6)
      ..quadraticBezierTo(4.5, 4.5, 6.6, 4.5)
      ..lineTo(14.0, 4.5)
      ..quadraticBezierTo(15.4, 4.5, 15.4, 5.8);
    canvas.drawPath(back, stroke);
  }

  void _drawWarning(Canvas canvas, Paint stroke, Paint fill, Paint softFill) {
    final tri = Path()
      ..moveTo(10.6, 4.9)
      ..quadraticBezierTo(12.0, 2.7, 13.4, 4.9)
      ..lineTo(20.1, 16.9)
      ..quadraticBezierTo(21.2, 19.0, 18.7, 19.0)
      ..lineTo(5.3, 19.0)
      ..quadraticBezierTo(2.8, 19.0, 3.9, 16.9)
      ..close();
    if (filled) {
      canvas.drawPath(tri, softFill);
    }
    canvas.drawPath(tri, stroke);
    canvas.drawLine(const Offset(12, 9.2), const Offset(12, 13.2), stroke);
    canvas.drawCircle(const Offset(12, 16.0), 0.9, fill);
  }

  void _drawInfo(Canvas canvas, Paint stroke, Paint fill, Paint softFill) {
    if (filled) {
      canvas.drawCircle(const Offset(12, 12), 8.6, softFill);
    }
    canvas.drawCircle(const Offset(12, 12), 8.6, stroke);
    canvas.drawCircle(const Offset(12, 8.2), 0.9, fill);
    canvas.drawLine(const Offset(12, 11.4), const Offset(12, 15.8), stroke);
    canvas.drawLine(const Offset(10.6, 15.8), const Offset(13.4, 15.8), stroke);
  }

  void _drawFlame(Canvas canvas, Paint stroke, Paint fill) {
    final outer = Path()
      ..moveTo(12.2, 3.6)
      ..cubicTo(15.2, 6.8, 18.2, 9.5, 18.2, 13.8)
      ..cubicTo(18.2, 17.6, 15.4, 20.4, 12.0, 20.4)
      ..cubicTo(8.4, 20.4, 5.8, 17.6, 5.8, 13.9)
      ..cubicTo(5.8, 11.4, 7.1, 9.4, 8.8, 7.8)
      ..cubicTo(8.8, 9.8, 9.8, 10.6, 10.5, 10.6)
      ..cubicTo(11.3, 8.6, 11.6, 6.2, 12.2, 3.6)
      ..close();
    if (filled) {
      canvas.drawPath(outer, fill);
    }
    canvas.drawPath(outer, stroke);
    if (!filled) {
      final core = Path()
        ..moveTo(12.1, 13.1)
        ..cubicTo(13.6, 14.3, 14.4, 15.6, 14.4, 17.1)
        ..cubicTo(14.4, 18.9, 13.3, 20.2, 12.0, 20.2)
        ..cubicTo(10.6, 20.2, 9.6, 18.9, 9.6, 17.2)
        ..cubicTo(9.6, 15.6, 10.5, 14.2, 12.1, 13.1);
      canvas.drawPath(core, stroke);
    }
  }

  void _drawBulb(Canvas canvas, Paint stroke, Paint softFill) {
    final glass = Path()
      ..moveTo(9.4, 15.6)
      ..cubicTo(7.4, 14.3, 6.2, 12.2, 6.2, 9.7)
      ..arcToPoint(
        const Offset(17.8, 9.7),
        radius: const Radius.circular(5.8),
      )
      ..cubicTo(17.8, 12.2, 16.6, 14.3, 14.6, 15.6)
      ..lineTo(14.4, 17.0)
      ..lineTo(9.6, 17.0)
      ..close();
    if (filled) {
      canvas.drawPath(glass, softFill);
    }
    canvas.drawPath(glass, stroke);
    canvas.drawLine(const Offset(9.7, 19.2), const Offset(14.3, 19.2), stroke);
    canvas.drawLine(const Offset(10.7, 21.0), const Offset(13.3, 21.0), stroke);
  }

  void _drawShieldAlert(Canvas canvas, Paint stroke, Paint fill, Paint softFill) {
    final shield = Path()
      ..moveTo(12.0, 3.2)
      ..cubicTo(14.8, 5.2, 17.5, 5.7, 19.4, 5.9)
      ..lineTo(19.4, 11.4)
      ..cubicTo(19.4, 15.9, 16.3, 19.0, 12.0, 20.8)
      ..cubicTo(7.7, 19.0, 4.6, 15.9, 4.6, 11.4)
      ..lineTo(4.6, 5.9)
      ..cubicTo(6.5, 5.7, 9.2, 5.2, 12.0, 3.2)
      ..close();
    if (filled) {
      canvas.drawPath(shield, softFill);
    }
    canvas.drawPath(shield, stroke);
    canvas.drawLine(const Offset(12, 8.6), const Offset(12, 12.8), stroke);
    canvas.drawCircle(const Offset(12, 15.7), 0.9, fill);
  }

  void _drawPlay(Canvas canvas, Paint stroke, Paint fill) {
    final path = Path()
      ..moveTo(7.2, 6.7)
      ..quadraticBezierTo(7.2, 4.8, 8.9, 5.7)
      ..lineTo(18.0, 11.0)
      ..quadraticBezierTo(19.6, 12.0, 18.0, 13.0)
      ..lineTo(8.9, 18.3)
      ..quadraticBezierTo(7.2, 19.2, 7.2, 17.3)
      ..close();
    if (filled) {
      canvas.drawPath(path, fill);
    }
    canvas.drawPath(path, stroke);
  }

  void _drawPause(Canvas canvas, Paint stroke, Paint fill) {
    final left = RRect.fromRectAndRadius(
      const Rect.fromLTWH(6.4, 5.2, 4.1, 13.6),
      const Radius.circular(1.4),
    );
    final right = RRect.fromRectAndRadius(
      const Rect.fromLTWH(13.5, 5.2, 4.1, 13.6),
      const Radius.circular(1.4),
    );
    if (filled) {
      canvas.drawRRect(left, fill);
      canvas.drawRRect(right, fill);
    }
    canvas.drawRRect(left, stroke);
    canvas.drawRRect(right, stroke);
  }

  void _drawMusic(Canvas canvas, Paint stroke, Paint fill) {
    if (filled) {
      canvas.drawCircle(const Offset(7.2, 17.4), 2.5, fill);
      canvas.drawCircle(const Offset(16.8, 15.6), 2.5, fill);
    }
    canvas.drawCircle(const Offset(7.2, 17.4), 2.5, stroke);
    canvas.drawCircle(const Offset(16.8, 15.6), 2.5, stroke);
    final stems = Path()
      ..moveTo(9.7, 17.4)
      ..lineTo(9.7, 6.2)
      ..lineTo(19.3, 4.4)
      ..lineTo(19.3, 15.6);
    canvas.drawPath(stems, stroke);
    canvas.drawLine(const Offset(9.7, 9.8), const Offset(19.3, 8.0), stroke);
  }

  void _drawArrowUpRight(Canvas canvas, Paint stroke) {
    canvas.drawLine(const Offset(6.6, 17.4), const Offset(17.4, 6.6), stroke);
    final head = Path()
      ..moveTo(9.6, 6.6)
      ..lineTo(17.4, 6.6)
      ..lineTo(17.4, 14.4);
    canvas.drawPath(head, stroke);
  }

  void _drawArrowRight(Canvas canvas, Paint stroke) {
    canvas.drawLine(const Offset(5.0, 12.0), const Offset(19.0, 12.0), stroke);
    final head = Path()
      ..moveTo(13.2, 6.2)
      ..lineTo(19.0, 12.0)
      ..lineTo(13.2, 17.8);
    canvas.drawPath(head, stroke);
  }

  void _drawChevronDown(Canvas canvas, Paint stroke) {
    final path = Path()
      ..moveTo(6.2, 9.2)
      ..lineTo(12.0, 15.0)
      ..lineTo(17.8, 9.2);
    canvas.drawPath(path, stroke);
  }

  void _drawChevronRight(Canvas canvas, Paint stroke) {
    final path = Path()
      ..moveTo(9.2, 6.2)
      ..lineTo(15.0, 12.0)
      ..lineTo(9.2, 17.8);
    canvas.drawPath(path, stroke);
  }

  void _drawSliders(Canvas canvas, Paint stroke) {
    // Row 1 (knob at x=9.0)
    canvas.drawLine(const Offset(4.2, 6.6), const Offset(6.8, 6.6), stroke);
    canvas.drawCircle(const Offset(9.0, 6.6), 2.1, stroke);
    canvas.drawLine(const Offset(11.2, 6.6), const Offset(19.8, 6.6), stroke);
    // Row 2 (knob at x=15.2)
    canvas.drawLine(const Offset(4.2, 12.0), const Offset(13.0, 12.0), stroke);
    canvas.drawCircle(const Offset(15.2, 12.0), 2.1, stroke);
    canvas.drawLine(const Offset(17.4, 12.0), const Offset(19.8, 12.0), stroke);
    // Row 3 (knob at x=10.6)
    canvas.drawLine(const Offset(4.2, 17.4), const Offset(8.4, 17.4), stroke);
    canvas.drawCircle(const Offset(10.6, 17.4), 2.1, stroke);
    canvas.drawLine(const Offset(12.8, 17.4), const Offset(19.8, 17.4), stroke);
  }

  void _drawPalette(Canvas canvas, Paint stroke, Paint fill, Paint softFill) {
    final body = Path()
      ..moveTo(12.0, 3.8)
      ..cubicTo(7.4, 3.8, 3.8, 7.5, 3.8, 12.0)
      ..cubicTo(3.8, 16.5, 7.4, 20.2, 11.8, 20.2)
      ..cubicTo(13.2, 20.2, 14.1, 19.3, 14.1, 18.2)
      ..cubicTo(14.1, 17.2, 13.4, 16.5, 13.4, 15.6)
      ..cubicTo(13.4, 14.6, 14.2, 13.8, 15.4, 13.8)
      ..lineTo(17.1, 13.8)
      ..cubicTo(19.0, 13.8, 20.2, 12.5, 20.2, 10.7)
      ..cubicTo(20.2, 6.8, 16.6, 3.8, 12.0, 3.8)
      ..close();
    if (filled) {
      canvas.drawPath(body, softFill);
    }
    canvas.drawPath(body, stroke);
    canvas.drawCircle(const Offset(8.4, 12.2), 1.0, fill);
    canvas.drawCircle(const Offset(9.8, 8.6), 1.0, fill);
    canvas.drawCircle(const Offset(13.8, 7.9), 1.0, fill);
    canvas.drawCircle(const Offset(16.5, 10.2), 1.0, fill);
  }

  void _drawLayers(Canvas canvas, Paint stroke, Paint softFill) {
    final top = Path()
      ..moveTo(12.0, 4.2)
      ..lineTo(19.8, 8.4)
      ..lineTo(12.0, 12.6)
      ..lineTo(4.2, 8.4)
      ..close();
    if (filled) {
      canvas.drawPath(top, softFill);
    }
    canvas.drawPath(top, stroke);

    final mid = Path()
      ..moveTo(4.2, 12.2)
      ..lineTo(12.0, 16.4)
      ..lineTo(19.8, 12.2);
    canvas.drawPath(mid, stroke);

    final bottom = Path()
      ..moveTo(4.2, 15.8)
      ..lineTo(12.0, 20.0)
      ..lineTo(19.8, 15.8);
    canvas.drawPath(bottom, stroke);
  }

  void _drawChart(Canvas canvas, Paint stroke, Paint fill) {
    canvas.drawLine(const Offset(4.4, 19.2), const Offset(19.6, 19.2), stroke);
    final b1 = RRect.fromRectAndRadius(
      const Rect.fromLTWH(5.6, 12.6, 3.0, 6.6),
      const Radius.circular(0.9),
    );
    final b2 = RRect.fromRectAndRadius(
      const Rect.fromLTWH(10.5, 8.8, 3.0, 10.4),
      const Radius.circular(0.9),
    );
    final b3 = RRect.fromRectAndRadius(
      const Rect.fromLTWH(15.4, 5.2, 3.0, 14.0),
      const Radius.circular(0.9),
    );
    if (filled) {
      canvas.drawRRect(b1, fill);
      canvas.drawRRect(b2, fill);
      canvas.drawRRect(b3, fill);
    } else {
      canvas.drawRRect(b1, stroke);
      canvas.drawRRect(b2, stroke);
      canvas.drawRRect(b3, stroke);
    }
  }

  void _drawCommand(Canvas canvas, Paint stroke) {
    final path = Path()
      ..moveTo(9.0, 9.0)
      ..lineTo(15.0, 9.0)
      ..lineTo(15.0, 15.0)
      ..lineTo(9.0, 15.0)
      ..close();
    canvas.drawPath(path, stroke);
    canvas.drawCircle(const Offset(6.7, 6.7), 2.3, stroke);
    canvas.drawCircle(const Offset(17.3, 6.7), 2.3, stroke);
    canvas.drawCircle(const Offset(6.7, 17.3), 2.3, stroke);
    canvas.drawCircle(const Offset(17.3, 17.3), 2.3, stroke);
  }

  void _drawClose(Canvas canvas, Paint stroke) {
    canvas.drawLine(const Offset(6.4, 6.4), const Offset(17.6, 17.6), stroke);
    canvas.drawLine(const Offset(17.6, 6.4), const Offset(6.4, 17.6), stroke);
  }

  void _drawRefresh(Canvas canvas, Paint stroke) {
    const rect = Rect.fromLTWH(4.4, 4.4, 15.2, 15.2);
    canvas.drawArc(rect, -2.6, 2.25, false, stroke);
    canvas.drawArc(rect, 0.55, 2.25, false, stroke);
    final topHead = Path()
      ..moveTo(15.6, 4.9)
      ..lineTo(18.9, 6.6)
      ..lineTo(17.6, 9.9);
    final bottomHead = Path()
      ..moveTo(8.4, 19.1)
      ..lineTo(5.1, 17.4)
      ..lineTo(6.4, 14.1);
    canvas.drawPath(topHead, stroke);
    canvas.drawPath(bottomHead, stroke);
  }

  void _drawUser(Canvas canvas, Paint stroke, Paint softFill) {
    if (filled) {
      canvas.drawCircle(const Offset(12, 8.2), 3.6, softFill);
    }
    canvas.drawCircle(const Offset(12, 8.2), 3.6, stroke);
    final shoulders = Path()
      ..moveTo(5.0, 19.6)
      ..cubicTo(5.0, 15.8, 8.1, 13.8, 12.0, 13.8)
      ..cubicTo(15.9, 13.8, 19.0, 15.8, 19.0, 19.6);
    if (filled) {
      final fillShoulders = Path.from(shoulders)..close();
      canvas.drawPath(fillShoulders, softFill);
    }
    canvas.drawPath(shoulders, stroke);
  }

  void _drawPlus(Canvas canvas, Paint stroke) {
    canvas.drawLine(const Offset(12.0, 5.4), const Offset(12.0, 18.6), stroke);
    canvas.drawLine(const Offset(5.4, 12.0), const Offset(18.6, 12.0), stroke);
  }

  void _drawMinus(Canvas canvas, Paint stroke) {
    canvas.drawLine(const Offset(5.4, 12.0), const Offset(18.6, 12.0), stroke);
  }

  void _drawEye(Canvas canvas, Paint stroke, Paint fill) {
    final lid = Path()
      ..moveTo(2.8, 12.0)
      ..cubicTo(5.4, 7.6, 8.5, 5.8, 12.0, 5.8)
      ..cubicTo(15.5, 5.8, 18.6, 7.6, 21.2, 12.0)
      ..cubicTo(18.6, 16.4, 15.5, 18.2, 12.0, 18.2)
      ..cubicTo(8.5, 18.2, 5.4, 16.4, 2.8, 12.0)
      ..close();
    canvas.drawPath(lid, stroke);
    if (filled) {
      canvas.drawCircle(const Offset(12, 12), 2.8, fill);
    } else {
      canvas.drawCircle(const Offset(12, 12), 2.8, stroke);
    }
  }

  void _drawFileText(Canvas canvas, Paint stroke, Paint softFill) {
    final sheet = Path()
      ..moveTo(7.4, 3.8)
      ..lineTo(13.8, 3.8)
      ..lineTo(18.4, 8.4)
      ..lineTo(18.4, 18.2)
      ..quadraticBezierTo(18.4, 20.2, 16.4, 20.2)
      ..lineTo(7.4, 20.2)
      ..quadraticBezierTo(5.4, 20.2, 5.4, 18.2)
      ..lineTo(5.4, 5.8)
      ..quadraticBezierTo(5.4, 3.8, 7.4, 3.8)
      ..close();
    if (filled) {
      canvas.drawPath(sheet, softFill);
    }
    canvas.drawPath(sheet, stroke);
    final fold = Path()
      ..moveTo(13.6, 3.8)
      ..lineTo(13.6, 8.5)
      ..lineTo(18.4, 8.5);
    canvas.drawPath(fold, stroke);
    canvas.drawLine(const Offset(8.6, 11.4), const Offset(13.0, 11.4), stroke);
    canvas.drawLine(const Offset(8.6, 14.3), const Offset(15.2, 14.3), stroke);
    canvas.drawLine(const Offset(8.6, 17.2), const Offset(14.0, 17.2), stroke);
  }

  void _drawClock(Canvas canvas, Paint stroke, Paint softFill) {
    if (filled) {
      canvas.drawCircle(const Offset(12, 12), 8.6, softFill);
    }
    canvas.drawCircle(const Offset(12, 12), 8.6, stroke);
    final hands = Path()
      ..moveTo(12.0, 7.2)
      ..lineTo(12.0, 12.1)
      ..lineTo(15.5, 14.2);
    canvas.drawPath(hands, stroke);
  }

  void _drawCode(Canvas canvas, Paint stroke) {
    final left = Path()
      ..moveTo(8.2, 7.6)
      ..lineTo(3.8, 12.0)
      ..lineTo(8.2, 16.4);
    final right = Path()
      ..moveTo(15.8, 7.6)
      ..lineTo(20.2, 12.0)
      ..lineTo(15.8, 16.4);
    canvas.drawPath(left, stroke);
    canvas.drawLine(const Offset(13.5, 6.0), const Offset(10.5, 18.0), stroke);
    canvas.drawPath(right, stroke);
  }

  void _drawHash(Canvas canvas, Paint stroke) {
    canvas.drawLine(const Offset(5.2, 9.0), const Offset(19.2, 9.0), stroke);
    canvas.drawLine(const Offset(4.8, 15.0), const Offset(18.8, 15.0), stroke);
    canvas.drawLine(const Offset(10.2, 4.4), const Offset(8.4, 19.6), stroke);
    canvas.drawLine(const Offset(15.6, 4.4), const Offset(13.8, 19.6), stroke);
  }

  void _drawMenu(Canvas canvas, Paint stroke) {
    canvas.drawLine(const Offset(4.8, 6.8), const Offset(19.2, 6.8), stroke);
    canvas.drawLine(const Offset(4.8, 12.0), const Offset(16.6, 12.0), stroke);
    canvas.drawLine(const Offset(4.8, 17.2), const Offset(19.2, 17.2), stroke);
  }

  void _drawGrid(Canvas canvas, Paint stroke, Paint fill) {
    const rects = <Rect>[
      Rect.fromLTWH(4.5, 4.5, 6.2, 6.2),
      Rect.fromLTWH(13.3, 4.5, 6.2, 6.2),
      Rect.fromLTWH(4.5, 13.3, 6.2, 6.2),
      Rect.fromLTWH(13.3, 13.3, 6.2, 6.2),
    ];
    for (final rect in rects) {
      final cell = RRect.fromRectAndRadius(rect, const Radius.circular(1.8));
      if (filled) {
        canvas.drawRRect(cell, fill);
      }
      canvas.drawRRect(cell, stroke);
    }
  }

  @override
  bool shouldRepaint(_ShioriIconPainter oldDelegate) =>
      icon != oldDelegate.icon ||
      color != oldDelegate.color ||
      strokeWidth != oldDelegate.strokeWidth ||
      filled != oldDelegate.filled;
}
