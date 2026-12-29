import 'package:flutter/material.dart';

import '../theme/nouveau_labels.dart';
import '../theme/nouveau_signature.dart';
import '../theme/nouveau_theme.dart';

/// A font-free first frame aligned with the native Shiori launch artwork.
///
/// The mark stays centered while background work progresses. Reduced motion
/// hides the progress bar without moving the mark or scheduling more frames.
/// Supply [failure] to switch to the host's recovery controls in a safe area.
class ShioriLaunchScreen extends StatelessWidget {
  const ShioriLaunchScreen({super.key, this.semanticLabel, this.failure});

  /// A localized description of the work in progress.
  final String? semanticLabel;

  /// Replaces the loading surface when the host needs to offer recovery.
  final Widget? failure;

  @override
  Widget build(BuildContext context) {
    final error = failure;
    if (error != null) return Scaffold(body: SafeArea(child: error));
    final scheme = context.nouveau.scheme;
    return Semantics(
      label:
          semanticLabel ?? context.nouveauText('正在打开 Shiori', 'Opening Shiori'),
      excludeSemantics: true,
      child: ColoredBox(
        color: scheme.surface,
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: SizedBox(
              width: 108,
              height: 144,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  const ShioriBookmark.launch(),
                  if (!MediaQuery.disableAnimationsOf(context))
                    Positioned(
                      bottom: 4,
                      width: 96,
                      child: LinearProgressIndicator(
                        minHeight: 3,
                        borderRadius: BorderRadius.circular(3),
                        color: scheme.primary,
                        backgroundColor: scheme.primary.withValues(alpha: .16),
                        stopIndicatorRadius: 0,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
