import 'package:flutter/material.dart';

import '../theme/nouveau_labels.dart';
import '../theme/nouveau_theme.dart';

/// Preview of a horizontal swipe on the video surface. The host owns the
/// gesture and supplies the actual, bounded destination used on release.
class NouveauCinemaSeekHud extends StatelessWidget {
  const NouveauCinemaSeekHud({
    super.key,
    required this.origin,
    required this.position,
    required this.duration,
    this.cancelling = false,
    this.committed = false,
  });

  final Duration origin;
  final Duration position;
  final Duration duration;
  final bool cancelling;
  final bool committed;

  static String _time(Duration time) {
    final hours = time.inHours;
    final minutes = (time.inMinutes % 60).toString().padLeft(2, '0');
    final seconds = (time.inSeconds % 60).toString().padLeft(2, '0');
    final tenth = time.inMilliseconds ~/ 100 % 10;
    return '${hours == 0 ? '' : '$hours:'}$minutes:$seconds.$tenth';
  }

  @override
  Widget build(BuildContext context) {
    if (duration <= Duration.zero) return const SizedBox.shrink();
    Duration bounded(Duration value) => value.isNegative
        ? Duration.zero
        : value > duration
        ? duration
        : value;
    final start = bounded(origin);
    final target = cancelling ? start : bounded(position);
    final difference = target - start;
    final tenths = (difference.inMicroseconds.abs() / 100000).round();
    final seconds = tenths == 0 ? '<0.1' : '${tenths ~/ 10}.${tenths % 10}';
    final (icon, label) = switch (difference) {
      _ when cancelling => (
        Icons.cancel_outlined,
        context.nouveauText('松手取消', 'Release to cancel'),
      ),
      _ when difference.isNegative => (
        Icons.fast_rewind_rounded,
        context.nouveauText('后退 $seconds 秒', 'Back $seconds s'),
      ),
      _ when difference > Duration.zero => (
        Icons.fast_forward_rounded,
        context.nouveauText('快进 $seconds 秒', 'Forward $seconds s'),
      ),
      _ => (Icons.swap_horiz_rounded, context.nouveauText('保持原位', 'No change')),
    };
    final hint = cancelling
        ? context.nouveauText('下滑继续', 'Slide down')
        : context.nouveauText('上滑取消', 'Slide up to cancel');
    final accent = context.nouveau.cinemaAccent;
    final current = _time(target);
    final total = _time(duration);
    final scale = (MediaQuery.textScalerOf(context).scale(14) / 14).clamp(
      1.0,
      1.8,
    );
    const style = TextStyle(
      fontFamily: kNouveauCjkFont,
      fontWeight: FontWeight.w500,
      fontSize: 13,
      color: Colors.white,
      height: 1.1,
      fontFeatures: [FontFeature.tabularFigures()],
    );

    return IgnorePointer(
      child: Align(
        alignment: const Alignment(0, -.3),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Semantics(
              container: true,
              excludeSemantics: true,
              label: '$label, $current / $total',
              hint: committed ? null : hint,
              child: Container(
                width: 236 * scale,
                decoration: BoxDecoration(
                  color: const Color(0xE3121419),
                  borderRadius: BorderRadius.circular(19),
                  border: Border.all(color: accent.withValues(alpha: .25)),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Icon(icon, size: 21, color: accent),
                        const SizedBox(width: 5),
                        Expanded(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              label,
                              style: style.copyWith(fontSize: 15),
                            ),
                          ),
                        ),
                        if (!committed) ...[
                          const SizedBox(width: 6),
                          SizedBox(
                            width: 78 * scale,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerRight,
                              child: Text(
                                hint,
                                style: style.copyWith(
                                  fontSize: 11,
                                  color: Colors.white70,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 7),
                    LinearProgressIndicator(
                      value: target.inMicroseconds / duration.inMicroseconds,
                      borderRadius: BorderRadius.circular(8),
                      minHeight: 3,
                      color: accent,
                      backgroundColor: Colors.white24,
                      trackGap: 0,
                      stopIndicatorRadius: 0,
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: FittedBox(
                            alignment: Alignment.centerLeft,
                            fit: BoxFit.scaleDown,
                            child: Text(
                              current,
                              style: style.copyWith(color: accent),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: FittedBox(
                            alignment: Alignment.centerRight,
                            fit: BoxFit.scaleDown,
                            child: Text(
                              total,
                              style: style.copyWith(color: Colors.white70),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
