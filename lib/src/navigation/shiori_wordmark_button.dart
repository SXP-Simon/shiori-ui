import 'package:flutter/material.dart';

import '../theme/nouveau_signature.dart';
import '../theme/nouveau_theme.dart';

/// The home and rail signature with a dropdown indicator. The caller owns
/// menu presentation and supplies a localized label including the current mode.
class ShioriWordmarkButton extends StatelessWidget {
  const ShioriWordmarkButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: label,
    excludeFromSemantics: true,
    child: Semantics(
      button: true,
      label: label,
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onPressed,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Flexible(child: ShioriWordmark()),
            Icon(
              Icons.expand_more_rounded,
              size: 20,
              color: context.nouveau.scheme.primary,
            ),
          ],
        ),
      ),
    ),
  );
}
