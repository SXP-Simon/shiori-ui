import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:shiori_ui/shiori_ui.dart';

/// Sample showcase record used exclusively by the example app.
class SampleShow {
  const SampleShow({
    required this.id,
    required this.enTitle,
    required this.jpTitle,
    required this.year,
    required this.score,
    required this.status,
    required this.type,
    required this.subCount,
    required this.dubCount,
    required this.genres,
    required this.synopsis,
    required this.paletteStart,
    required this.paletteEnd,
    required this.accent,
    this.badgeText,
  });

  final String id;
  final String enTitle;
  final String jpTitle;
  final String year;
  final String score;
  final String status;
  final String type;
  final int subCount;
  final int dubCount;
  final List<String> genres;
  final String synopsis;
  final Color paletteStart;
  final Color paletteEnd;
  final Color accent;
  final String? badgeText;

  String titleFor(bool useJapanese) => useJapanese ? jpTitle : enTitle;
}

const List<SampleShow> kSampleShows = <SampleShow>[
  SampleShow(
    id: 'frieren',
    enTitle: "Frieren: Beyond Journey's End",
    jpTitle: 'Sousou no Frieren',
    year: '2023',
    score: '9.1',
    status: 'Complete',
    type: 'Series',
    subCount: 28,
    dubCount: 28,
    genres: ['Adventure', 'Drama', 'Fantasy'],
    synopsis:
        'An immortal elf mage journeys northward along old memories to understand the fleeting friendships she once shared with her fallen party of heroes. Along quiet roads lined with blue-moon weeds, every town preserves a gentle echo of the past.',
    paletteStart: Color(0xFF1F3832),
    paletteEnd: Color(0xFF476F64),
    accent: Color(0xFFE7CE8A),
    badgeText: '精选推荐 · SUB 28 / DUB 28',
  ),
  SampleShow(
    id: 'apothecary',
    enTitle: 'The Apothecary Diaries',
    jpTitle: 'Kusuriya no Hitorigoto',
    year: '2023',
    score: '8.9',
    status: 'Complete',
    type: 'Series',
    subCount: 24,
    dubCount: 24,
    genres: ['Drama', 'Mystery'],
    synopsis:
        'Raised in the red-light district by an eccentric apothecary, Maomao finds herself solving quiet conspiracies behind the lacquered walls of the imperial rear palace using keen botanical observation and calm deduction.',
    paletteStart: Color(0xFF4E2334),
    paletteEnd: Color(0xFF9C4D63),
    accent: Color(0xFFF3C6A5),
    badgeText: '精选推荐 · SUB 24 / DUB 24',
  ),
  SampleShow(
    id: 'violet',
    enTitle: 'Violet Evergarden',
    jpTitle: 'Violet Evergarden',
    year: '2018',
    score: '8.8',
    status: 'Complete',
    type: 'Series',
    subCount: 13,
    dubCount: 13,
    genres: ['Drama', 'Slice of Life'],
    synopsis:
        'A former soldier begins writing letters for strangers at a coastal post office, learning to translate unspoken grief, devotion, and hope into ink as she searches for the meaning of one final promise.',
    paletteStart: Color(0xFF1E3252),
    paletteEnd: Color(0xFF4B74A5),
    accent: Color(0xFFAED3F8),
    badgeText: '精选推荐 · SUB 13 / DUB 13',
  ),
  SampleShow(
    id: 'mushishi',
    enTitle: 'Mushishi',
    jpTitle: 'Mushishi',
    year: '2005',
    score: '8.7',
    status: 'Complete',
    type: 'Series',
    subCount: 26,
    dubCount: 0,
    genres: ['Fantasy', 'Mystery', 'Slice of Life'],
    synopsis:
        'Wandering through mist-veiled cedar valleys, Ginko studies ethereal lifeforms known as Mushi and gently mediates between the unseen natural world and the villages beside it.',
    paletteStart: Color(0xFF283A27),
    paletteEnd: Color(0xFF5A7A4C),
    accent: Color(0xFFDDE7BD),
  ),
  SampleShow(
    id: 'natsume',
    enTitle: "Natsume's Book of Friends",
    jpTitle: 'Natsume Yuujinchou',
    year: '2008',
    score: '8.6',
    status: 'Airing',
    type: 'Series',
    subCount: 12,
    dubCount: 0,
    genres: ['Drama', 'Fantasy', 'Slice of Life'],
    synopsis:
        'Inheriting his grandmother’s calligraphy notebook filled with bound spirit names, Takashi Natsume returns each name one by one across quiet rural summers.',
    paletteStart: Color(0xFF3E3156),
    paletteEnd: Color(0xFF7B65A3),
    accent: Color(0xFFE7DDF7),
  ),
  SampleShow(
    id: 'aria',
    enTitle: 'Aria the Animation',
    jpTitle: 'Aria the Animation',
    year: '2005',
    score: '8.4',
    status: 'Complete',
    type: 'Series',
    subCount: 13,
    dubCount: 13,
    genres: ['Slice of Life', 'Fantasy'],
    synopsis:
        'On the sunlit canals of Neo-Venezia, apprentice gondoliers row beneath arched bridges, discovering small seasonal miracles inside ordinary afternoons.',
    paletteStart: Color(0xFF234D6B),
    paletteEnd: Color(0xFF5698BE),
    accent: Color(0xFFD8EFFB),
  ),
];

/// Offline Art Nouveau painted placeholder illustration for showcase cards.
class BotanicalPosterArt extends StatelessWidget {
  const BotanicalPosterArt({
    super.key,
    required this.show,
    this.landscape = false,
  });

  final SampleShow show;
  final bool landscape;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _BotanicalArtPainter(
        start: show.paletteStart,
        end: show.paletteEnd,
        accent: show.accent,
        landscape: landscape,
      ),
    );
  }
}

class _BotanicalArtPainter extends CustomPainter {
  const _BotanicalArtPainter({
    required this.start,
    required this.end,
    required this.accent,
    required this.landscape,
  });

  final Color start;
  final Color end;
  final Color accent;
  final bool landscape;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [start, end],
        ).createShader(rect),
    );

    final haloCenter = landscape
        ? Offset(size.width * 0.72, size.height * 0.38)
        : Offset(size.width * 0.5, size.height * 0.34);
    final haloRadius =
        math.min(size.width, size.height) * (landscape ? 0.36 : 0.38);

    // Soft Mucha-inspired sun halo
    canvas.drawCircle(
      haloCenter,
      haloRadius,
      Paint()..color = accent.withValues(alpha: 0.16),
    );
    canvas.drawCircle(
      haloCenter,
      haloRadius * 0.72,
      Paint()
        ..color = accent.withValues(alpha: 0.32)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    // Decorative outer arc line
    canvas.drawCircle(
      haloCenter,
      haloRadius * 1.18,
      Paint()
        ..color = accent.withValues(alpha: 0.14)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.9,
    );

    // Botanical stem & leaves motif
    final stemPaint = Paint()
      ..color = accent.withValues(alpha: 0.42)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round;

    final stem = Path()
      ..moveTo(size.width * 0.14, size.height * 0.95)
      ..cubicTo(
        size.width * 0.22,
        size.height * 0.65,
        size.width * 0.38,
        size.height * 0.52,
        haloCenter.dx,
        haloCenter.dy + haloRadius * 0.35,
      );
    canvas.drawPath(stem, stemPaint);

    // Subtle iris blossom inside halo
    final petalPaint = Paint()
      ..color = accent.withValues(alpha: 0.22)
      ..style = PaintingStyle.fill;
    for (var i = 0; i < 6; i++) {
      final angle = i * math.pi / 3;
      canvas.save();
      canvas.translate(haloCenter.dx, haloCenter.dy);
      canvas.rotate(angle);
      final petal = Path()
        ..moveTo(0, 0)
        ..cubicTo(
          -haloRadius * 0.14,
          -haloRadius * 0.22,
          -haloRadius * 0.12,
          -haloRadius * 0.46,
          0,
          -haloRadius * 0.52,
        )
        ..cubicTo(
          haloRadius * 0.12,
          -haloRadius * 0.46,
          haloRadius * 0.14,
          -haloRadius * 0.22,
          0,
          0,
        );
      canvas.drawPath(petal, petalPaint);
      canvas.restore();
    }

    canvas.drawCircle(
      haloCenter,
      math.max(2.5, haloRadius * 0.08),
      Paint()..color = NouveauColors.gold.withValues(alpha: 0.72),
    );
  }

  @override
  bool shouldRepaint(covariant _BotanicalArtPainter oldDelegate) =>
      oldDelegate.start != start ||
      oldDelegate.end != end ||
      oldDelegate.accent != accent ||
      oldDelegate.landscape != landscape;
}
