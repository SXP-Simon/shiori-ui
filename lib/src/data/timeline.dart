import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../glyphs/glyphs_barrel.dart';
import '../shapes/shapes_barrel.dart';
import '../theme/theme_barrel.dart';

/// Lifecycle status controlling a [ShioriTimeline] node's botanical emblem.
enum ShioriTimelineStatus {
  /// Completed milestone rendered as a filled leaf bud.
  completed,

  /// Current active milestone rendered as a glowing 5-petal blossom.
  active,

  /// Future milestone rendered as a delicate hollow gold ring.
  upcoming,
}

/// Immutable descriptor for one milestone inside a [ShioriTimeline].
@immutable
class ShioriTimelineEntry {
  const ShioriTimelineEntry({
    required this.title,
    this.subtitle,
    this.timestamp,
    this.description,
    this.status = ShioriTimelineStatus.upcoming,
    this.glyph,
    this.trailing,
    this.content,
  });

  /// Milestone heading displayed in serif typography.
  final String title;

  /// Optional italic / Fangsong editorial subtitle.
  final String? subtitle;

  /// Optional chronological rubric label (e.g., date or season).
  final String? timestamp;

  /// Optional descriptive prose displayed below the heading.
  final String? description;

  /// Visual state selecting leaf bud, glowing blossom, or hollow ring node.
  final ShioriTimelineStatus status;

  /// Optional botanical glyph rendered beside the heading.
  final ShioriGlyph? glyph;

  /// Optional widget aligned to the top-right edge of the milestone card.
  final Widget? trailing;

  /// Optional custom content widget appended below [description].
  final Widget? content;
}

/// Botanical timeline uniting milestone cards along a continuous undulating
/// vertical cubic-Bézier vine stem.
class ShioriTimeline extends StatelessWidget {
  const ShioriTimeline({
    super.key,
    required this.entries,
    this.itemSpacing = ShioriSpacing.lg,
    this.stemWidth = 44.0,
    this.showCards = true,
    this.onEntryTap,
  });

  /// Ordered chronological milestones.
  final List<ShioriTimelineEntry> entries;

  /// Vertical breathing room between consecutive milestone cards.
  final double itemSpacing;

  /// Width reserved for the undulating vine stem and botanical node emblems.
  final double stemWidth;

  /// Whether to wrap each milestone in a softly bordered vellum alcove card.
  final bool showCards;

  /// Optional tap callback invoked with the tapped milestone index.
  final ValueChanged<int>? onEntryTap;

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        for (int i = 0; i < entries.length; i++)
          _TimelineRow(
            entry: entries[i],
            index: i,
            isFirst: i == 0,
            isLast: i == entries.length - 1,
            prevCompleted: i > 0 && entries[i - 1].status == ShioriTimelineStatus.completed,
            itemSpacing: itemSpacing,
            stemWidth: stemWidth,
            showCard: showCards,
            onTap: onEntryTap != null ? () => onEntryTap!(i) : null,
          ),
      ],
    );
  }
}

class _TimelineRow extends StatelessWidget {
  const _TimelineRow({
    required this.entry,
    required this.index,
    required this.isFirst,
    required this.isLast,
    required this.prevCompleted,
    required this.itemSpacing,
    required this.stemWidth,
    required this.showCard,
    this.onTap,
  });

  final ShioriTimelineEntry entry;
  final int index;
  final bool isFirst;
  final bool isLast;
  final bool prevCompleted;
  final double itemSpacing;
  final double stemWidth;
  final bool showCard;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ShioriColorScheme colors = context.shioriColors;
    final ShioriTypography text = context.shioriText;
    final ShioriSurfaceLevel nextLevel = ShioriSurfaceScope.of(context).next;
    final Color cardBg = nextLevel.resolveColor(colors);
    final bool isActive = entry.status == ShioriTimelineStatus.active;
    final double nodeY = showCard ? 28.0 : 14.0;
    final Color timestampColor = shioriEnsureContrast(
      colors.primary,
      showCard ? cardBg : colors.background,
      minContrast: 4.5,
      preferLighter: colors.isDark,
    );

    Widget body = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (entry.timestamp != null &&
            entry.timestamp!.trim().isNotEmpty) ...<Widget>[
          Text(
            entry.timestamp!,
            style: text.rubric.copyWith(
              fontSize: 11.0,
              letterSpacing: 1.5,
              color: timestampColor,
            ),
          ),
          const SizedBox(height: 4.0),
        ],
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            if (entry.glyph != null) ...<Widget>[
              Padding(
                padding: const EdgeInsets.only(top: 2.0),
                child: ShioriGlyphIcon(
                  entry.glyph!,
                  size: 18.0,
                  color: isActive ? colors.primary : colors.inkMuted,
                  stamenColor: colors.gold,
                ),
              ),
              const SizedBox(width: ShioriSpacing.sm),
            ],
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    entry.title,
                    style: text.title.copyWith(
                      fontSize: 18.0,
                      color: isActive ? colors.primary : colors.ink,
                    ),
                  ),
                  if (entry.subtitle != null &&
                      entry.subtitle!.trim().isNotEmpty) ...<Widget>[
                    const SizedBox(height: 2.0),
                    Text(entry.subtitle!, style: text.captionItalic),
                  ],
                ],
              ),
            ),
            if (entry.trailing != null) ...<Widget>[
              const SizedBox(width: ShioriSpacing.sm),
              entry.trailing!,
            ],
          ],
        ),
        if (entry.description != null &&
            entry.description!.trim().isNotEmpty) ...<Widget>[
          const SizedBox(height: ShioriSpacing.sm),
          Text(
            entry.description!,
            style: text.bodySm.copyWith(color: colors.inkMuted),
          ),
        ],
        if (entry.content != null) ...<Widget>[
          const SizedBox(height: ShioriSpacing.sm + 4.0),
          entry.content!,
        ],
      ],
    );

    if (showCard) {
      body = DecoratedBox(
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: ShioriRadius.petalBorder,
          border: Border.all(
            color: isActive ? colors.borderGoldHover : colors.borderGold,
            width: isActive ? 1.2 : 1.0,
          ),
          boxShadow: isActive
              ? ShioriShadows.goldBloom(colors, intensity: 0.42)
              : ShioriShadows.softForest(colors),
        ),
        child: Padding(
          padding: const EdgeInsets.all(ShioriSpacing.md + 4.0),
          child: ShioriSurfaceScope(level: nextLevel, child: body),
        ),
      );
    }

    if (onTap != null) {
      body = Semantics(
        button: true,
        container: true,
        onTap: onTap,
        child: FocusableActionDetector(
          mouseCursor: SystemMouseCursors.click,
          actions: <Type, Action<Intent>>{
            ActivateIntent: CallbackAction<ActivateIntent>(
              onInvoke: (ActivateIntent _) {
                onTap?.call();
                return null;
              },
            ),
          },
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: body,
          ),
        ),
      );
    }

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          SizedBox(
            width: stemWidth,
            child: CustomPaint(
              painter: _TimelineStemSegmentPainter(
                index: index,
                isFirst: isFirst,
                isLast: isLast,
                nodeY: nodeY,
                status: entry.status,
                upperCompleted: prevCompleted,
                colors: colors,
                surfaceColor: showCard ? cardBg : colors.background,
              ),
            ),
          ),
          const SizedBox(width: ShioriSpacing.sm),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0.0 : itemSpacing),
              child: body,
            ),
          ),
        ],
      ),
    );
  }
}

class _TimelineStemSegmentPainter extends CustomPainter {
  const _TimelineStemSegmentPainter({
    required this.index,
    required this.isFirst,
    required this.isLast,
    required this.nodeY,
    required this.status,
    required this.upperCompleted,
    required this.colors,
    required this.surfaceColor,
  });

  final int index;
  final bool isFirst;
  final bool isLast;
  final double nodeY;
  final ShioriTimelineStatus status;
  final bool upperCompleted;
  final ShioriColorScheme colors;
  final Color surfaceColor;

  @override
  void paint(Canvas canvas, Size size) {
    final double cx = size.width * 0.5;
    final double amp = math.min(6.5, size.width * 0.16);
    final double sign = index.isEven ? 1.0 : -1.0;

    // Upper undulating cubic-Bézier stem entering vertically at y = 0.
    if (!isFirst) {
      final Path upperPath = Path()
        ..moveTo(cx, 0.0)
        ..cubicTo(
          cx,
          nodeY * 0.34,
          cx + sign * amp * 0.56,
          nodeY * 0.68,
          cx,
          nodeY,
        );
      final Paint upperPaint = Paint()
        ..color = upperCompleted
            ? colors.primary.withValues(alpha: 0.72)
            : colors.borderGold
        ..style = PaintingStyle.stroke
        ..strokeWidth = upperCompleted ? 1.6 : 1.05
        ..strokeCap = StrokeCap.round;
      canvas.drawPath(upperPath, upperPaint);
    }

    // Lower undulating cubic-Bézier stem exiting vertically at y = size.height.
    if (!isLast && size.height > nodeY + 1.0) {
      final double rem = size.height - nodeY;
      final bool lowerCompleted = status == ShioriTimelineStatus.completed;
      final Path lowerPath = Path()
        ..moveTo(cx, nodeY)
        ..cubicTo(
          cx - sign * amp * 0.92,
          nodeY + rem * 0.32,
          cx,
          nodeY + rem * 0.68,
          cx,
          size.height,
        );
      final Paint lowerPaint = Paint()
        ..color = lowerCompleted
            ? colors.primary.withValues(alpha: 0.72)
            : colors.borderGold
        ..style = PaintingStyle.stroke
        ..strokeWidth = lowerCompleted ? 1.6 : 1.05
        ..strokeCap = StrokeCap.round;
      canvas.drawPath(lowerPath, lowerPaint);

      // Tiny sprouting side leaf bud on completed stems.
      if (lowerCompleted && rem > 36.0) {
        final Offset budBase = Offset(cx - sign * amp * 0.42, nodeY + rem * 0.42);
        final Offset budTip =
            budBase + Offset(-sign * 9.5, -4.5);
        final Path bud = buildNouveauLeafPath(
          base: budBase,
          tip: budTip,
          widthFactor: 0.48,
          curveOffset: sign * 0.14,
        );
        canvas.drawPath(
          bud,
          Paint()
            ..color = colors.primary.withValues(alpha: 0.56)
            ..style = PaintingStyle.fill,
        );
      }
    }

    final Offset center = Offset(cx, nodeY);
    switch (status) {
      case ShioriTimelineStatus.completed:
        _paintLeafBud(canvas, center);
      case ShioriTimelineStatus.active:
        _paintActiveBlossom(canvas, center);
      case ShioriTimelineStatus.upcoming:
        _paintUpcomingRing(canvas, center);
    }
  }

  void _paintLeafBud(Canvas canvas, Offset center) {
    canvas.drawCircle(
      center,
      10.5,
      Paint()
        ..color = colors.primaryContainer
        ..style = PaintingStyle.fill,
    );
    canvas.drawCircle(
      center,
      10.5,
      Paint()
        ..color = colors.primary.withValues(alpha: 0.52)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );
    final Path bud = buildNouveauLeafPath(
      base: Offset(center.dx - 1.5, center.dy + 5.5),
      tip: Offset(center.dx + 2.0, center.dy - 6.0),
      widthFactor: 0.68,
      curveOffset: 0.14,
    );
    canvas
      ..drawPath(
        bud,
        Paint()
          ..color = colors.primary
          ..style = PaintingStyle.fill,
      )
      ..drawCircle(
        Offset(center.dx + 0.3, center.dy - 0.5),
        1.3,
        Paint()
          ..color = colors.gold
          ..style = PaintingStyle.fill,
      );
  }

  void _paintActiveBlossom(Canvas canvas, Offset center) {
    // Soft luminous primary & wisteria radial aura halo.
    canvas.drawCircle(
      center,
      18.0,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            colors.primary.withValues(alpha: colors.isDark ? 0.40 : 0.28),
            colors.wisteria.withValues(alpha: 0.20),
            colors.wisteria.withValues(alpha: 0.0),
          ],
          stops: const <double>[0.0, 0.54, 1.0],
        ).createShader(Rect.fromCircle(center: center, radius: 18.0)),
    );

    final Path blossom = buildBlossomPath(
      center: center,
      outerRadius: 10.5,
      petals: 5,
      innerRadiusRatio: 0.34,
      petalWidthRatio: 0.62,
      rotation: -math.pi / 2.0,
    );
    canvas
      ..drawPath(
        blossom,
        Paint()
          ..color = Color.lerp(
            colors.primaryContainer,
            colors.wisteriaContainer,
            0.42,
          )!
          ..style = PaintingStyle.fill,
      )
      ..drawPath(
        blossom,
        Paint()
          ..color = colors.primary
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.1
          ..strokeJoin = StrokeJoin.round,
      )
      ..drawCircle(
        center,
        2.6,
        Paint()
          ..color = colors.gold
          ..style = PaintingStyle.fill,
      );
  }

  void _paintUpcomingRing(Canvas canvas, Offset center) {
    canvas
      ..drawCircle(
        center,
        7.5,
        Paint()
          ..color = surfaceColor
          ..style = PaintingStyle.fill,
      )
      ..drawCircle(
        center,
        7.5,
        Paint()
          ..color = colors.borderGold
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.15,
      )
      ..drawCircle(
        center,
        1.8,
        Paint()
          ..color = colors.primary.withValues(alpha: 0.38)
          ..style = PaintingStyle.fill,
      );
  }

  @override
  bool shouldRepaint(covariant _TimelineStemSegmentPainter oldDelegate) {
    return oldDelegate.index != index ||
        oldDelegate.isFirst != isFirst ||
        oldDelegate.isLast != isLast ||
        oldDelegate.nodeY != nodeY ||
        oldDelegate.status != status ||
        oldDelegate.upperCompleted != upperCompleted ||
        oldDelegate.colors != colors ||
        oldDelegate.surfaceColor != surfaceColor;
  }
}
