import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/nouveau_theme.dart';

enum NouveauCaptionSize {
  small(.84),
  standard(1),
  large(1.22),
  extraLarge(1.46);

  const NouveauCaptionSize(this.factor);

  final double factor;
}

/// A single typography and line-wrapping policy for playback and exported
/// frames. The screen has a legibility floor. Exports use video pixels.
@immutable
class NouveauCaptionStyle {
  const NouveauCaptionStyle({
    this.size = NouveauCaptionSize.standard,
    this.systemFont = false,
    this.backdrop = true,
  });

  final NouveauCaptionSize size;
  final bool systemFont;
  final bool backdrop;

  NouveauCaptionStyle copyWith({
    NouveauCaptionSize? size,
    bool? systemFont,
    bool? backdrop,
  }) => NouveauCaptionStyle(
    size: size ?? this.size,
    systemFont: systemFont ?? this.systemFont,
    backdrop: backdrop ?? this.backdrop,
  );

  TextStyle textStyle(Size frame, {bool export = false}) {
    final reference = math.min(
      math.sqrt(frame.width * frame.height) / 32,
      frame.width / 22,
    );
    final base = export ? reference : reference.clamp(15.0, 54.0);
    final font = base * size.factor;
    final edge = math.max(.7, font / 20);
    return TextStyle(
      inherit: false,
      fontSize: font,
      height: 1.25,
      letterSpacing: 0,
      fontWeight: systemFont ? FontWeight.w600 : FontWeight.w500,
      fontFamily: systemFont ? null : kNouveauCjkFont,
      fontFamilyFallback: systemFont ? null : kNouveauCjkFallback,
      color: Colors.white,
      backgroundColor: backdrop ? const Color(0xB5000000) : null,
      shadows: [
        Shadow(
          blurRadius: edge * 2,
          color: Colors.black,
          offset: Offset(0, edge),
        ),
        if (!backdrop)
          for (final shift in const [
            Offset(-1, 0),
            Offset(1, 0),
            Offset(0, -1),
            Offset(0, 1),
          ])
            Shadow(color: Colors.black, blurRadius: edge, offset: shift * edge),
      ],
    );
  }

  /// Render onto a clean video frame. No controls, letterboxing or screen
  /// safe-area offsets enter the exported image.
  void paint(
    Canvas canvas,
    Size frame,
    String cue,
    TextDirection direction,
    Locale locale,
  ) {
    if (frame.isEmpty || cue.trim().isEmpty) return;
    final text = TextPainter(
      text: TextSpan(text: cue, style: textStyle(frame, export: true)),
      textAlign: TextAlign.center,
      textDirection: direction,
      locale: locale,
    );
    final width = frame.width * .92;
    final bottom = frame.height * .055;
    try {
      text.layout(minWidth: width, maxWidth: width);
      final scale = math.min(1.0, frame.height * .82 / text.height);
      canvas.save();
      canvas.translate(
        (frame.width - width * scale) / 2,
        frame.height - bottom - text.height * scale,
      );
      canvas.scale(scale);
      text.paint(canvas, Offset.zero);
      canvas.restore();
    } finally {
      text.dispose();
    }
  }
}

/// A non-interactive caption layer for an inline, fullscreen or floating
/// player. Long bilingual cues can shrink to fit without discarding lines.
class NouveauCinemaCaption extends StatelessWidget {
  const NouveauCinemaCaption({
    super.key,
    required this.cue,
    this.style = const NouveauCaptionStyle(),
    this.controlsHeight = 0,
    this.controlsTop = 0,
    this.pip = false,
  });

  final String cue;
  final NouveauCaptionStyle style;
  final double controlsHeight;
  final double controlsTop;
  final bool pip;

  @override
  Widget build(BuildContext context) {
    if (cue.trim().isEmpty) return const SizedBox.shrink();
    return IgnorePointer(
      child: LayoutBuilder(
        builder: (context, box) {
          final frame = box.biggest;
          final bottom = math.min(
            frame.height * .48,
            math.max(
              controlsHeight,
              math.max(pip ? 4.0 : 10.0, frame.height * .055),
            ),
          );
          final top = math.min(
            frame.height - bottom - math.min(14.0, frame.height * .2),
            math.max(controlsTop, frame.height * .06),
          );
          return AnimatedPadding(
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 140),
            curve: NouveauMotion.ease,
            padding: EdgeInsets.only(bottom: bottom, top: top),
            child: Align(
              alignment: Alignment.bottomCenter,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: frame.width * .92),
                  child: Text(
                    cue,
                    style: style.textStyle(frame),
                    textAlign: TextAlign.center,
                    textScaler: TextScaler.noScaling,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
