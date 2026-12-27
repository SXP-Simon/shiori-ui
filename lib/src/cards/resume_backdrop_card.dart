import 'package:flutter/material.dart';

import '../theme/nouveau_labels.dart';
import '../primitives/nouveau_network_image.dart';
import '../primitives/prism_press.dart';
import '../theme/nouveau_signature.dart';
import '../theme/nouveau_theme.dart';

/// 16:9 continue-watching backdrop card extracted from `resume_backdrop_card.dart`
/// and decoupled from domain models.
class ResumeBackdropCard extends StatefulWidget {
  const ResumeBackdropCard({
    super.key,
    required this.title,
    required this.onTap,
    this.backdropUrl = '',
    this.posterUrl = '',
    this.statusLabel = '',
    this.progressRatio = 0.0,
    this.onDismiss,
    this.dismissTooltip,
    this.width = 244,
    this.headers,
    this.placeholder,
  });

  final String title;
  final VoidCallback onTap;
  final String backdropUrl;
  final String posterUrl;
  final String statusLabel;
  final double progressRatio;
  final VoidCallback? onDismiss;
  final String? dismissTooltip;
  final double width;
  final Map<String, String>? headers;
  final Widget? placeholder;

  @override
  State<ResumeBackdropCard> createState() => _ResumeBackdropCardState();
}

/// Nouveau-prefixed alias for [ResumeBackdropCard].
typedef NouveauResumeCard = ResumeBackdropCard;

class _ResumeBackdropCardState extends State<ResumeBackdropCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final palette = context.nouveau;
    final scheme = palette.scheme;
    final textTheme = Theme.of(context).textTheme;
    final disableMotion = MediaQuery.disableAnimationsOf(context);
    const radius = BorderRadius.all(Radius.circular(16));
    final progress = widget.progressRatio.clamp(0.0, 1.0);
    final duration = disableMotion ? Duration.zero : NouveauMotion.quick;
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: SizedBox(
        width: widget.width,
        child: PrismPress(
          onTap: widget.onTap,
          onLongPress: widget.onDismiss,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              AspectRatio(
                aspectRatio: 16 / 9,
                child: ClipRRect(
                  borderRadius: radius,
                  child: NouveauNetworkImage(
                    url: widget.backdropUrl,
                    fallbackUrl: widget.posterUrl,
                    alignment: widget.backdropUrl.isNotEmpty
                        ? const Alignment(.32, 0)
                        : const Alignment(0, -.55),
                    headers: widget.headers,
                    placeholder: widget.placeholder,
                    imageBuilder: (_, image) => AnimatedScale(
                      scale: _hovered && !disableMotion ? 1.04 : 1,
                      curve: NouveauMotion.curve,
                      duration: duration,
                      child: image,
                    ),
                    frameBuilder: (context, art, photo) => Stack(
                      fit: StackFit.expand,
                      children: [
                        art,
                        if (!photo && widget.placeholder == null)
                          Padding(
                            padding: EdgeInsetsDirectional.only(
                              end: widget.onDismiss == null ? 0 : 42,
                            ),
                            child: const FractionallySizedBox(
                              alignment: AlignmentDirectional.topEnd,
                              heightFactor: .52,
                              widthFactor: .40,
                              child: RotatedBox(
                                quarterTurns: 2,
                                child: NouveauSprig(),
                              ),
                            ),
                          ),
                        if (photo)
                          const DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.transparent,
                                  Color(0x1F080C0F),
                                  Color(0xED080C0F),
                                ],
                                stops: [0, .3, 1],
                              ),
                            ),
                          ),
                        Positioned(
                          left: 13,
                          right: 13,
                          bottom: 11,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Row(
                                children: [
                                  AnimatedContainer(
                                    key: ValueKey(palette.brightness),
                                    duration: duration,
                                    width: 30,
                                    height: 30,
                                    decoration: BoxDecoration(
                                      color: _hovered
                                          ? scheme.primaryContainer
                                          : scheme.surface,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: _hovered
                                            ? palette.accentStroke
                                            : palette.glassBorder,
                                      ),
                                    ),
                                    child: Icon(
                                      Icons.play_arrow_rounded,
                                      color: _hovered
                                          ? scheme.onPrimaryContainer
                                          : scheme.onSurface,
                                      size: 21,
                                    ),
                                  ),
                                  const SizedBox(width: 9),
                                  Expanded(
                                    child: Text(
                                      widget.statusLabel,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: textTheme.labelMedium?.copyWith(
                                        color: photo
                                            ? Colors.white
                                            : scheme.onSurface,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        shadows: photo
                                            ? const [
                                                Shadow(
                                                  blurRadius: 6,
                                                  color: Colors.black,
                                                ),
                                              ]
                                            : null,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 9),
                              LinearProgressIndicator(
                                value: progress,
                                minHeight: 3.5,
                                borderRadius: BorderRadius.circular(4),
                                backgroundColor: photo
                                    ? Colors.white30
                                    : scheme.outlineVariant,
                                color: photo
                                    ? const Color(0xFFF1CF89)
                                    : scheme.primary,
                                stopIndicatorRadius: 0,
                                trackGap: 0,
                              ),
                            ],
                          ),
                        ),
                        if (widget.onDismiss != null)
                          Positioned(
                            top: 2,
                            right: 2,
                            child: IconButton(
                              tooltip:
                                  widget.dismissTooltip ??
                                  context.nouveauText(
                                    '移除记录',
                                    'Remove from history',
                                  ),
                              onPressed: widget.onDismiss,
                              style: IconButton.styleFrom(
                                backgroundColor: photo
                                    ? Colors.black54
                                    : scheme.surface,
                                foregroundColor: photo
                                    ? Colors.white
                                    : scheme.onSurface,
                                minimumSize: const Size.square(32),
                              ),
                              icon: Icon(
                                Icons.close_rounded,
                                color: photo ? Colors.white : scheme.onSurface,
                                size: 16,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: Text(
                  widget.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleMedium?.copyWith(
                    fontSize: 15,
                    height: 1.28,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
