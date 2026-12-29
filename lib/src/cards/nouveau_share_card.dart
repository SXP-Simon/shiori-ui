import 'package:flutter/material.dart';

import '../theme/nouveau_signature.dart';
import '../theme/nouveau_theme.dart';
import 'nouveau_repo_attribution.dart';

/// Localized, display-ready text shared by a preview and its export.
///
/// Supply only public text. The widgets display these strings verbatim and
/// never parse links, format scores, fetch metadata or start a share.
@immutable
class NouveauShareContent {
  const NouveauShareContent({
    required this.title,
    this.subtitle = '',
    this.metadata = '',
    this.coverMetadata,
    this.coverBadge = '',
    this.credits = '',
    this.summary = '',
    this.linkLabel = '',
  });

  final String title;
  final String subtitle;

  /// The full facts line shown in the preview and on a text-only card.
  final String metadata;

  /// A replacement for [metadata] when the card has a cover. For example,
  /// omit a score repeated in [coverBadge]. An empty string hides the line.
  final String? coverMetadata;

  /// A short label over the illustrated header, such as a formatted rating.
  final String coverBadge;
  final String credits;
  final String summary;

  /// Printed below the signature. A machine-readable code is a separate slot.
  final String linkLabel;
}

/// A fixed-width poster that scales to fit the space available for preview.
///
/// [captureKey] identifies the unscaled [RepaintBoundary]. The canvas keeps
/// the same type sizes and width across devices, while the surrounding app
/// can still show an accessible text preview at the user's preferred scale.
/// Height follows the text without truncating the summary or public link.
///
/// The host supplies decoded art. During loading or after an error, omit
/// [cover] to show the complete text-only design. To reuse a decoded frame,
/// pass the same unkeyed image widget as [cover] and [backdrop].
///
/// ```dart
/// final capture = GlobalKey();
/// const content = NouveauShareContent(title: 'A seaside journal');
/// final card = NouveauShareCard(content: content, captureKey: capture);
/// ```
class NouveauShareCard extends StatelessWidget {
  const NouveauShareCard({
    super.key,
    required this.content,
    this.captureKey,
    this.cover,
    this.backdrop,
    this.brand = const ShioriWordmark(),
    this.repoLabel,
    this.code,
    this.codeCaption,
    this.width = 360,
    this.codeSize = 60,
  }) : assert(width >= 240 && width < double.infinity),
       assert(codeSize > 0 && codeSize <= width / 2);

  final NouveauShareContent content;

  /// After paint, use this key to obtain the render boundary for export.
  /// The caller chooses the pixel ratio and disposes the resulting image.
  final GlobalKey? captureKey;

  /// The portrait slot is clipped to a rounded rectangle.
  final Widget? cover;

  /// Optional full-bleed art behind [cover]. Ignored on a text-only card.
  final Widget? backdrop;

  /// Signature above the link. Pass null to omit the signature.
  final Widget? brand;

  /// Optional repository address shown with a GitHub mark beneath [brand].
  /// When omitted, falls back to [NouveauShareContent.linkLabel].
  final String? repoLabel;

  /// Optional square footer slot, typically a [NouveauMatrixCode].
  final Widget? code;

  /// Optional concise caption centered beneath [code] (for example, `Bangumi`
  /// or `AniList`) so viewers immediately recognize what the QR code opens.
  final String? codeCaption;

  /// Logical canvas width, at least 240. The onscreen preview can be smaller.
  final double width;

  /// Side of the [code] slot, up to half the canvas [width].
  final double codeSize;

  @override
  Widget build(BuildContext context) {
    final palette = context.nouveau;
    final paper = Color.alphaBlend(
      palette.accentInk.withValues(alpha: .045),
      palette.scheme.surface.withValues(alpha: 1),
    );
    final canvas = Stack(
      children: [
        if (cover != null && backdrop != null)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 166,
            child: _Backdrop(paper: paper, child: backdrop!),
          ),
        if (cover != null && content.coverBadge.isNotEmpty)
          PositionedDirectional(
            start: 18,
            end: 18,
            top: 18,
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: _CoverBadge(content.coverBadge),
              ),
            ),
          ),
        _body(context, paper),
      ],
    );

    return FittedBox(
      fit: BoxFit.contain,
      child: MediaQuery.withNoTextScaling(
        child: RepaintBoundary(
          key: captureKey,
          child: SizedBox(
            width: width,
            child: ColoredBox(color: paper, child: canvas),
          ),
        ),
      ),
    );
  }

  Widget _heading(BuildContext context) {
    final palette = context.nouveau;
    final scheme = palette.scheme;
    final theme = Theme.of(context).textTheme;
    final metadata = cover == null
        ? content.metadata
        : content.coverMetadata ?? content.metadata;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          content.title,
          style: theme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
            height: 1.2,
            fontSize: 23,
            color: scheme.onSurface,
          ),
        ),
        if (content.subtitle.isNotEmpty) ...[
          const SizedBox(height: 5),
          Text(
            content.subtitle,
            style: theme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
              height: 1.35,
            ),
          ),
        ],
        if (metadata.isNotEmpty) ...[
          const SizedBox(height: 9),
          Text(
            metadata,
            style: theme.labelLarge?.copyWith(
              color: palette.accentInk,
              height: 1.4,
              fontSize: 12.5,
              letterSpacing: 0,
            ),
          ),
        ],
      ],
    );
  }

  Widget _body(BuildContext context, Color paper) {
    final palette = context.nouveau;
    final scheme = palette.scheme;
    final theme = Theme.of(context).textTheme;
    final heading = _heading(context);
    final hasFooter =
        brand != null ||
        (repoLabel != null && repoLabel!.isNotEmpty) ||
        content.linkLabel.isNotEmpty ||
        code != null;
    return Padding(
      padding: EdgeInsets.fromLTRB(22, cover == null ? 28 : 64, 22, 18),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (cover == null)
            heading
          else
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Cover(paper: paper, child: cover!),
                const SizedBox(width: 16),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 54),
                    child: heading,
                  ),
                ),
              ],
            ),
          if (content.credits.isNotEmpty) ...[
            const SizedBox(height: 18),
            Text(
              content.credits,
              style: theme.labelMedium?.copyWith(
                color: palette.accentInk,
                height: 1.5,
              ),
            ),
          ],
          if (content.summary.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              content.summary,
              style: theme.bodyMedium?.copyWith(
                color: scheme.onSurface,
                height: 1.64,
                fontSize: 15,
              ),
            ),
          ],
          if (hasFooter) ...[
            const SizedBox(height: 20),
            Divider(height: 1, color: palette.accentInk.withValues(alpha: .22)),
            const SizedBox(height: 14),
            _footer(context),
          ],
        ],
      ),
    );
  }

  Widget _footer(BuildContext context) {
    final palette = context.nouveau;
    final scheme = palette.scheme;
    final style = Theme.of(context).textTheme.labelMedium;
    final hasRepo = repoLabel != null && repoLabel!.isNotEmpty;
    final hasCodeCaption = codeCaption != null && codeCaption!.isNotEmpty;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (brand != null) SizedBox(height: 31, child: brand),
              if (hasRepo) ...[
                if (brand != null) const SizedBox(height: 6),
                NouveauRepoAttribution(
                  label: repoLabel!,
                  color: scheme.onSurfaceVariant.withValues(alpha: 0.84),
                  iconSize: 12,
                  fontSize: 10.5,
                  gap: 5,
                ),
              ] else if (content.linkLabel.isNotEmpty) ...[
                if (brand != null) const SizedBox(height: 4),
                Text(
                  content.linkLabel,
                  style: style?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ],
            ],
          ),
        ),
        if (code != null) ...[
          const SizedBox(width: 14),
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox.square(
                dimension: codeSize,
                child: RepaintBoundary(child: code),
              ),
              if (hasCodeCaption) ...[
                const SizedBox(height: 4),
                Text(
                  codeCaption!,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant.withValues(alpha: 0.84),
                    fontSize: 9.5,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.2,
                    height: 1.1,
                  ),
                ),
              ],
            ],
          ),
        ],
      ],
    );
  }
}

class _Backdrop extends StatelessWidget {
  const _Backdrop({required this.paper, required this.child});

  final Color paper;
  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      // Keep the artwork inside the opaque end of the gradient. When a
      // preview scales by a fractional factor, anti-aliasing both bottom
      // edges on the same row would let a hairline of artwork show through.
      Padding(
        padding: const EdgeInsets.only(bottom: 2),
        child: ClipRect(child: ExcludeSemantics(child: child)),
      ),
      DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              paper.withValues(alpha: .08),
              paper.withValues(alpha: .48),
              paper.withValues(alpha: .94),
              paper,
            ],
            stops: const [0, .38, .73, .98],
          ),
        ),
      ),
    ],
  );
}

class _CoverBadge extends StatelessWidget {
  const _CoverBadge(this.label);
  final String label;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const ShapeDecoration(
      shape: StadiumBorder(side: BorderSide(color: Colors.white30)),
      color: Color(0xC21A171D),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
  );
}

class _Cover extends StatelessWidget {
  const _Cover({required this.paper, required this.child});
  final Color paper;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    width: 108,
    height: 154,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(14),
      color: paper,
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: .18),
          blurRadius: 15,
          offset: const Offset(0, 5),
        ),
      ],
    ),
    padding: const EdgeInsets.all(2),
    child: ClipRRect(borderRadius: BorderRadius.circular(12), child: child),
  );
}

/// Paints an already encoded square matrix with an alpha-transparent,
/// theme-synced appearance by default.
///
/// Supply the encoder's [moduleCount] and [isDark] method. This widget never
/// reads or encodes a payload. It reserves a quiet zone on every side and
/// leaves the ink edges unfiltered, including in high-resolution exports.
/// Use square constraints and provide a human-readable label beside the code.
class NouveauMatrixCode extends StatelessWidget {
  const NouveauMatrixCode({
    super.key,
    required this.moduleCount,
    required this.isDark,
    this.transparent = true,
    this.foregroundColor,
    this.backgroundColor,
    this.borderColor,
  }) : assert(moduleCount > 0);

  /// Number of rows and columns before adding the quiet zone.
  final int moduleCount;

  /// Reads a module by zero-based row and column. Supply a new callback
  /// when the encoded content changes.
  final bool Function(int row, int column) isDark;

  /// When true (the default), omits the opaque white card backing and adapts
  /// the module ink and hairline frame to the active [NouveauPalette].
  final bool transparent;

  /// Optional override for the dark-module ink color.
  final Color? foregroundColor;

  /// Optional override for the quiet-zone fill color.
  final Color? backgroundColor;

  /// Optional override for the subtle rounded border around the quiet zone.
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final palette = context.nouveau;
    final scheme = palette.scheme;
    final dark = palette.brightness == Brightness.dark;
    final fg =
        foregroundColor ??
        (transparent
            ? Color.lerp(scheme.onSurface, palette.accentInk, dark ? .28 : .40)!
            : const Color(0xFF19171A));
    final bg =
        backgroundColor ?? (transparent ? Colors.transparent : Colors.white);
    final border =
        borderColor ??
        (transparent ? palette.accentInk.withValues(alpha: .28) : null);
    return CustomPaint(
      size: const Size.square(60),
      painter: _MatrixPainter(
        moduleCount,
        isDark,
        foreground: fg,
        background: bg,
        border: border,
      ),
    );
  }
}

class _MatrixPainter extends CustomPainter {
  const _MatrixPainter(
    this.count,
    this.isDark, {
    required this.foreground,
    required this.background,
    this.border,
  });

  final int count;
  final bool Function(int, int) isDark;
  final Color foreground;
  final Color background;
  final Color? border;

  @override
  void paint(Canvas canvas, Size size) {
    const margin = 3;
    final side = size.shortestSide;
    final pitch = side / (count + margin * 2);
    final origin = size.center(Offset.zero) - Offset(side / 2, side / 2);
    final bounds = origin & Size.square(side);
    final rrect = RRect.fromRectAndRadius(
      bounds,
      Radius.circular((pitch * margin * 1.15).clamp(4.0, 9.0)),
    );
    if (background.a > 0) {
      canvas.drawRRect(rrect, Paint()..color = background);
    }
    if (border != null && border!.a > 0) {
      canvas.drawRRect(
        rrect.deflate(0.5),
        Paint()
          ..color = border!
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0,
      );
    }
    final ink = Paint()
      ..color = foreground
      ..isAntiAlias = false;
    for (var row = 0; row < count; row++) {
      for (var column = 0; column < count; column++) {
        if (isDark(row, column)) {
          canvas.drawRect(
            Rect.fromLTWH(
              origin.dx + (column + margin) * pitch,
              origin.dy + (row + margin) * pitch,
              pitch,
              pitch,
            ),
            ink,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(_MatrixPainter oldDelegate) =>
      oldDelegate.count != count ||
      oldDelegate.isDark != isDark ||
      oldDelegate.foreground != foreground ||
      oldDelegate.background != background ||
      oldDelegate.border != border;
}
