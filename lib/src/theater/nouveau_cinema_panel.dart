import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/nouveau_palette.dart';
import '../theme/nouveau_theme.dart';

/// Shows a dark panel over the current player, as a sheet in portrait or an
/// end drawer on a wide viewport. The returned future carries the pop result.
/// The [builder] runs inside a dark Nouveau theme, including its chip canvas
/// and nested dialogs. Supply a scrollable or a bounded episode list.
Future<T?> showNouveauCinemaPanel<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  double drawerWidth = 360,
  double maxBottomHeightFraction = .78,
}) {
  assert(drawerWidth > 0);
  assert(maxBottomHeightFraction > 0 && maxBottomHeightFraction <= 1);
  const breakpoint = 560.0;
  final wide = MediaQuery.sizeOf(context).width >= breakpoint;
  final reduceMotion = MediaQuery.disableAnimationsOf(context);
  final accent = context.nouveau.cinemaAccent;
  final bars = nouveauSystemBars(Brightness.dark);

  // RawChip paints ink on a second Material. A light canvas underneath its
  // translucent fill would make white labels unreadable in a light app.
  final dark = buildNouveauTheme(context.nouveauKind, Brightness.dark);
  final panel = Theme(
    data: dark.copyWith(
      canvasColor: NouveauColors.cinemaPopup,
      chipTheme: dark.chipTheme.copyWith(
        checkmarkColor: dark.colorScheme.onPrimary,
      ),
    ),
    child: Builder(builder: builder),
  );

  if (wide) {
    return showGeneralDialog<T>(
      context: context,
      barrierDismissible: true,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      barrierColor: Colors.black54,
      transitionDuration: reduceMotion
          ? Duration.zero
          : const Duration(milliseconds: 220),
      pageBuilder: (_, _, _) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: bars,
        child: SafeArea(
          child: Align(
            alignment: AlignmentDirectional.centerEnd,
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: drawerWidth),
                child: Material(
                  color: NouveauColors.cinemaPopup,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(22),
                    side: BorderSide(color: accent.withValues(alpha: .24)),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: panel,
                ),
              ),
            ),
          ),
        ),
      ),
      transitionBuilder: (context, animation, _, child) {
        if (reduceMotion) return child;
        final curved = animation.drive(CurveTween(curve: Curves.easeOutCubic));
        return SlideTransition(
          textDirection: Directionality.of(context),
          position: Tween<Offset>(
            begin: const Offset(.18, 0),
            end: Offset.zero,
          ).animate(curved),
          child: FadeTransition(opacity: curved, child: child),
        );
      },
    );
  }

  return showModalBottomSheet<T>(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    backgroundColor: NouveauColors.cinemaPopup,
    sheetAnimationStyle: reduceMotion ? AnimationStyle.noAnimation : null,
    shape: RoundedRectangleBorder(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      side: BorderSide(color: accent.withValues(alpha: .22)),
    ),
    constraints: const BoxConstraints(maxWidth: breakpoint),
    builder: (context) => AnnotatedRegion<SystemUiOverlayStyle>(
      value: bars,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight:
              MediaQuery.sizeOf(context).height * maxBottomHeightFraction,
        ),
        child: SafeArea(top: false, child: panel),
      ),
    ),
  );
}

/// Scrollable settings content for [showNouveauCinemaPanel]. Use [actions] for
/// quick actions above the list. [inset] provides extra space around form fields.
class NouveauCinemaSettingsPanel extends StatelessWidget {
  const NouveauCinemaSettingsPanel({
    super.key,
    required this.title,
    required this.icon,
    required this.onClose,
    required this.children,
    this.actions = const [],
    this.closeTooltip,
    this.inset = false,
  });

  static const double drawerWidth = 350;
  static const double formDrawerWidth = 390;

  final String title;
  final IconData icon;
  final VoidCallback onClose;
  final String? closeTooltip;
  final List<Widget> children;
  final List<Widget> actions;
  final bool inset;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: inset
        ? const EdgeInsets.fromLTRB(20, 12, 20, 16)
        : const EdgeInsets.fromLTRB(8, 12, 8, 18),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: inset
              ? const EdgeInsets.only(bottom: 8)
              : const EdgeInsetsDirectional.fromSTEB(10, 0, 2, 6),
          child: NouveauCinemaPanelHeader(
            title: title,
            icon: icon,
            closeTooltip: closeTooltip,
            onClose: onClose,
          ),
        ),
        if (actions.isNotEmpty)
          Wrap(alignment: WrapAlignment.spaceEvenly, children: actions),
        ...children,
      ],
    ),
  );
}

/// Shared heading and accessible close action for dark player panels.
class NouveauCinemaPanelHeader extends StatelessWidget {
  const NouveauCinemaPanelHeader({
    super.key,
    required this.title,
    required this.icon,
    required this.onClose,
    this.closeTooltip,
  });

  final String title;
  final IconData icon;
  final VoidCallback onClose;
  final String? closeTooltip;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(icon, color: context.nouveau.cinemaAccent, size: 22),
      const SizedBox(width: 8),
      Expanded(
        child: Semantics(
          header: true,
          child: Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: NouveauColors.cinemaForeground,
              fontSize: 15,
              fontWeight: FontWeight.w700,
              fontFamilyFallback: kNouveauCjkFallback,
            ),
          ),
        ),
      ),
      IconButton(
        tooltip:
            closeTooltip ??
            MaterialLocalizations.of(context).closeButtonTooltip,
        icon: const Icon(Icons.close_rounded, color: Colors.white70, size: 20),
        onPressed: onClose,
      ),
    ],
  );
}

/// A subtle rule between sections of a cinema settings panel.
class NouveauCinemaDivider extends StatelessWidget {
  const NouveauCinemaDivider({super.key});

  @override
  Widget build(BuildContext context) =>
      const Divider(color: Colors.white12, height: 20);
}

/// Controlled row with a link, toggle or inline disclosure. Toggle rows merge
/// the label and switch into one accessible control with one change callback.
/// Omit [icon] for an inset form row with the full supporting text.
class NouveauCinemaSetting extends StatelessWidget {
  const NouveauCinemaSetting.link({
    super.key,
    required this.title,
    required this.onTap,
    this.icon,
    this.subtitle,
  }) : value = null,
       onChanged = null,
       expanded = null,
       child = null,
       highlighted = false;

  const NouveauCinemaSetting.toggle({
    super.key,
    required this.title,
    required bool value,
    required ValueChanged<bool> this.onChanged,
    this.icon,
    this.subtitle,
  }) : value = value,
       onTap = null,
       expanded = null,
       child = null,
       highlighted = value;

  const NouveauCinemaSetting.expandable({
    super.key,
    required this.title,
    required this.onTap,
    required bool this.expanded,
    required Widget this.child,
    this.icon,
    this.subtitle,
    this.highlighted = false,
  }) : value = null,
       onChanged = null;

  final String title;
  final String? subtitle;
  final IconData? icon;
  final VoidCallback? onTap;
  final bool? value;
  final ValueChanged<bool>? onChanged;
  final bool? expanded;
  final bool highlighted;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final accent = context.nouveau.cinemaAccent;
    final form = icon == null;
    final active = !form && highlighted;
    final tile = MergeSemantics(
      child: Semantics(
        button: value == null ? true : null,
        expanded: expanded,
        child: InkWell(
          onTap: value == null ? onTap : () => onChanged!(!value!),
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: form ? 0 : 14,
              vertical: 11,
            ),
            child: Row(
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 20, color: active ? accent : Colors.white70),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: _titleStyle.copyWith(
                          color: active
                              ? accent
                              : NouveauColors.cinemaForeground,
                          fontSize: form ? 14 : 13.5,
                        ),
                      ),
                      if (subtitle?.isNotEmpty == true)
                        Text(
                          subtitle!,
                          style: form
                              ? _noteStyle
                              : _noteStyle.copyWith(
                                  color: active
                                      ? accent.withValues(alpha: .85)
                                      : Colors.white70,
                                  fontSize: 11.5,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                if (value != null)
                  Switch(
                    value: value!,
                    activeThumbColor: accent,
                    onChanged: onChanged,
                  )
                else
                  Icon(
                    switch (expanded) {
                      null => Icons.chevron_right_rounded,
                      true => Icons.expand_less_rounded,
                      false => Icons.expand_more_rounded,
                    },
                    color: Colors.white70,
                    size: 20,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    if (expanded != true) return tile;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        tile,
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
          child: child,
        ),
      ],
    );
  }
}

const _titleStyle = TextStyle(
  color: NouveauColors.cinemaForeground,
  fontSize: 14,
  fontWeight: FontWeight.w600,
  fontFamilyFallback: kNouveauCjkFallback,
);
const _noteStyle = TextStyle(
  color: Colors.white70,
  fontSize: 12,
  height: 1.5,
  fontFamilyFallback: kNouveauCjkFallback,
);

/// A wrapping single-selection group in insertion order. [value] may be null
/// when editing a custom value outside the preset list. Selecting an already
/// active option still invokes [onChanged], e.g. to re-open a custom editor.
class NouveauCinemaChoices<T> extends StatelessWidget {
  const NouveauCinemaChoices({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
    this.title,
    this.icon,
    this.description,
    this.showCheckmark = true,
  }) : assert(icon == null || title != null);

  final Map<T, String> options;
  final T? value;
  final ValueChanged<T> onChanged;
  final String? title;
  final IconData? icon;
  final String? description;
  final bool showCheckmark;

  @override
  Widget build(BuildContext context) {
    final accent = context.nouveau.cinemaAccent;
    final choices = Wrap(
      spacing: 8,
      runSpacing: 6,
      children: [
        for (final entry in options.entries)
          ChoiceChip(
            label: Text(entry.value),
            selected: entry.key == value,
            showCheckmark: showCheckmark,
            checkmarkColor: NouveauColors.cinemaBackground,
            selectedColor: accent,
            backgroundColor: NouveauColors.cinemaForeground.withValues(
              alpha: .08,
            ),
            side: BorderSide(
              color: entry.key == value
                  ? accent
                  : NouveauColors.cinemaForeground.withValues(alpha: .14),
            ),
            labelStyle: _titleStyle.copyWith(
              color: entry.key == value
                  ? NouveauColors.cinemaBackground
                  : NouveauColors.cinemaForeground,
              fontSize: showCheckmark ? 12 : 13,
            ),
            onSelected: (_) => onChanged(entry.key),
          ),
      ],
    );
    if (title == null && description == null) return choices;
    return Padding(
      padding: icon == null
          ? EdgeInsets.zero
          : const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null) ...[
            Row(
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 19, color: Colors.white70),
                  const SizedBox(width: 12),
                ],
                Expanded(child: Text(title!, style: _titleStyle)),
              ],
            ),
            const SizedBox(height: 6),
          ],
          choices,
          if (description != null) ...[
            const SizedBox(height: 4),
            Text(description!, style: _noteStyle),
          ],
        ],
      ),
    );
  }
}
