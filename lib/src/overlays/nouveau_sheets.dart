import 'dart:ui';

import 'package:flutter/material.dart';

import '../theme/nouveau_labels.dart';
import '../primitives/prism_kits.dart';
import '../primitives/prism_press.dart';
import '../theme/nouveau_theme.dart';

/// How [showNouveauModalSheet] frames its body.
enum NouveauSheetSurface {
  /// The body owns its surface, e.g. a [NouveauGlassBottomSheet].
  custom,

  /// A themed modal surface with a drag handle, for plain content.
  standard,
}

/// Shared sheet route for forms that manage their own state and scrolling.
/// Use [showNouveauGlassBottomSheet] for simple content with a title or footer.
Future<T?> showNouveauModalSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  NouveauSheetSurface surface = NouveauSheetSurface.custom,
  BoxConstraints? constraints,
  bool isScrollControlled = true,
  bool useSafeArea = true,
  bool enableDrag = true,
  bool isDismissible = true,
  bool useRootNavigator = false,
  RouteSettings? routeSettings,
}) {
  final standard = surface == NouveauSheetSurface.standard;
  return showModalBottomSheet<T>(
    context: context,
    builder: builder,
    showDragHandle: standard && enableDrag,
    backgroundColor: standard ? null : Colors.transparent,
    constraints: constraints,
    isScrollControlled: isScrollControlled,
    useSafeArea: useSafeArea,
    enableDrag: enableDrag,
    isDismissible: isDismissible,
    useRootNavigator: useRootNavigator,
    routeSettings: routeSettings,
    sheetAnimationStyle: MediaQuery.disableAnimationsOf(context)
        ? AnimationStyle.noAnimation
        : null,
  );
}

/// Frosted glass modal bottom sheet container extracted from ShelfScreen's rule editor sheet.
class NouveauGlassBottomSheet extends StatelessWidget {
  const NouveauGlassBottomSheet({
    super.key,
    required this.child,
    this.title,
    this.titleIcon,
    this.titleIconColor,
    this.showDragHandle = true,
    this.footer,
  });

  final Widget child;
  final String? title;
  final IconData? titleIcon;
  final Color? titleIconColor;
  final bool showDragHandle;

  /// An optional action that stays in reach while a long sheet scrolls.
  /// Keep it inline when space is too short for two separate regions.
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final palette = context.nouveau;
    final scheme = palette.scheme;
    final dark = palette.brightness == Brightness.dark;
    final insetBottom = MediaQuery.viewInsetsOf(context).bottom;
    const sheetRadius = BorderRadius.vertical(top: Radius.circular(28));

    final content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showDragHandle) ...[
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: palette.accentStroke,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
          const SizedBox(height: 14),
        ],
        if (title != null && title!.isNotEmpty) ...[
          PrismSectionHeader(
            title: title!,
            icon: titleIcon,
            iconColor: titleIconColor,
          ),
          const SizedBox(height: 12),
        ],
        child,
      ],
    );
    return ClipRRect(
      borderRadius: sheetRadius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: dark ? 24 : 0, sigmaY: dark ? 24 : 0),
        child: Container(
          decoration: BoxDecoration(
            color: dark ? palette.glassFill : scheme.surface,
            borderRadius: sheetRadius,
            border: Border.all(color: palette.glassBorder, width: 1),
          ),
          child: Padding(
            padding: EdgeInsets.fromLTRB(20, 14, 20, insetBottom + 20),
            child: footer == null
                ? SingleChildScrollView(child: content)
                : LayoutBuilder(
                    builder: (context, constraints) {
                      final action = SafeArea(
                        top: false,
                        left: false,
                        right: false,
                        child: Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: footer,
                        ),
                      );
                      if (!constraints.hasBoundedHeight ||
                          constraints.maxHeight < 160) {
                        return SingleChildScrollView(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [content, action],
                          ),
                        );
                      }
                      return Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Flexible(
                            child: SingleChildScrollView(child: content),
                          ),
                          action,
                        ],
                      );
                    },
                  ),
          ),
        ),
      ),
    );
  }
}

/// Presents a [NouveauGlassBottomSheet] over a translucent backdrop.
Future<T?> showNouveauGlassBottomSheet<T>({
  required BuildContext context,
  required Widget child,
  String? title,
  IconData? titleIcon,
  Color? titleIconColor,
  bool showDragHandle = true,
  Widget? footer,
  bool isScrollControlled = true,
  bool useSafeArea = true,
}) {
  return showNouveauModalSheet<T>(
    context: context,
    isScrollControlled: isScrollControlled,
    useSafeArea: useSafeArea,
    builder: (_) => NouveauGlassBottomSheet(
      title: title,
      titleIcon: titleIcon,
      titleIconColor: titleIconColor,
      showDragHandle: showDragHandle,
      footer: footer,
      child: child,
    ),
  );
}

/// Rounded editor surface container extracted from ShelfScreen's JSON editor box.
class NouveauEditorSurface extends StatelessWidget {
  const NouveauEditorSurface({
    super.key,
    required this.child,
    this.height = 210,
    this.hasError = false,
    this.padding = const EdgeInsets.all(14),
  });

  final Widget child;
  final double? height;
  final bool hasError;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Focus(
    canRequestFocus: false,
    child: Builder(
      builder: (context) {
        final focused = Focus.of(context).hasFocus;
        final palette = context.nouveau;
        final scheme = palette.scheme;
        final dark = palette.brightness == Brightness.dark;
        final radius = BorderRadius.circular(24);

        final field = AnimatedContainer(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : NouveauMotion.quick,
          height: height,
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(
              color: hasError
                  ? scheme.error
                  : focused
                  ? palette.accentInk.withValues(alpha: 0.72)
                  : palette.hairline,
              width: hasError || focused ? 1.2 : 1,
            ),
          ),
          child: child,
        );
        return DecoratedBox(
          decoration: BoxDecoration(
            color: dark
                ? scheme.surfaceContainerLowest.withValues(alpha: .70)
                : scheme.surfaceContainer,
            borderRadius: radius,
          ),
          child: field,
        );
      },
    ),
  );
}

/// Stadium pill input container extracted from ShelfScreen's test keyword field.
class NouveauPillFieldSurface extends StatelessWidget {
  const NouveauPillFieldSurface({
    super.key,
    required this.child,
    this.height = 44,
    this.padding = const EdgeInsets.symmetric(horizontal: 14),
  });

  final Widget child;
  final double height;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Focus(
    canRequestFocus: false,
    child: Builder(
      builder: (context) {
        final focused = Focus.of(context).hasFocus;
        final palette = context.nouveau;
        final scheme = palette.scheme;
        final radius = BorderRadius.circular(999);

        final field = AnimatedContainer(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : NouveauMotion.quick,
          constraints: BoxConstraints(minHeight: height),
          alignment: Alignment.center,
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(
              color: focused
                  ? palette.accentInk.withValues(alpha: 0.72)
                  : palette.hairline,
              width: focused ? 1.2 : 1,
            ),
          ),
          child: child,
        );
        return DecoratedBox(
          decoration: BoxDecoration(
            color: scheme.surfaceContainer,
            borderRadius: radius,
          ),
          child: field,
        );
      },
    ),
  );
}

/// Selectable option item for [showNouveauSelectOptionSheet].
@immutable
class NouveauSelectOption<T> {
  const NouveauSelectOption({
    required this.value,
    required this.label,
    this.tag,
    this.icon = Icons.hd_rounded,
  });

  final T value;
  final String label;
  final String? tag;
  final IconData icon;
}

/// Option row in the theater server selector sheet.
class NouveauSelectOptionTile<T> extends StatelessWidget {
  const NouveauSelectOptionTile({
    super.key,
    required this.option,
    required this.selected,
    required this.onTap,
  });

  final NouveauSelectOption<T> option;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.nouveau;
    final scheme = palette.scheme;
    final textTheme = Theme.of(context).textTheme;

    return PrismPress(
      onTap: onTap,
      selected: selected,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: selected ? palette.accentFill : scheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? palette.accentStroke : palette.hairline,
          ),
        ),
        child: Row(
          children: [
            PrismGlyphBadge(
              icon: option.icon,
              color: selected ? null : scheme.onSurfaceVariant,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 6,
                children: [
                  Text(
                    option.label,
                    style: textTheme.bodyLarge?.copyWith(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: selected ? palette.accentInk : scheme.onSurface,
                    ),
                  ),
                  if (option.tag != null && option.tag!.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: selected
                            ? scheme.primaryContainer
                            : scheme.surfaceContainerHigh,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: selected
                              ? palette.accentStroke
                              : palette.hairline,
                        ),
                      ),
                      child: Text(
                        option.tag!,
                        style: textTheme.labelSmall?.copyWith(
                          fontSize: 11,
                          color: selected
                              ? scheme.onPrimaryContainer
                              : scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            if (selected) ...[
              const SizedBox(width: 8),
              Icon(
                Icons.check_circle_rounded,
                size: 18,
                color: palette.accentInk,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Presents a floating blurred glass option-picker sheet.
Future<T?> showNouveauSelectOptionSheet<T>({
  required BuildContext context,
  required String title,
  required List<NouveauSelectOption<T>> options,
  required T selectedValue,
  IconData titleIcon = Icons.dns_rounded,
  String? badgeText,
}) {
  return showNouveauModalSheet<T>(
    context: context,
    builder: (sheetCtx) {
      final palette = sheetCtx.nouveau;
      final scheme = palette.scheme;
      final dark = palette.brightness == Brightness.dark;
      final bottom = MediaQuery.paddingOf(sheetCtx).bottom + 16;
      // Preserve the standard modal height and pinned heading when there is
      // room for a wrapped title, badge and one option. Recheck on rotation.
      final limit = MediaQuery.sizeOf(sheetCtx).height * 9 / 16 - bottom;
      const frame = 2 * (14 + 1); // Vertical padding and border.
      final scrollHeading =
          limit - frame < MediaQuery.textScalerOf(sheetCtx).scale(20) * 6;
      final heading = Padding(
        padding: const EdgeInsets.fromLTRB(4, 2, 4, 10),
        child: PrismSectionHeader(
          title: title,
          icon: titleIcon,
          badge:
              badgeText ??
              sheetCtx.nouveauText(
                '${options.length} 条可用',
                '${options.length} available',
              ),
        ),
      );
      final choices = SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (scrollHeading) heading,
            for (final opt in options)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: NouveauSelectOptionTile<T>(
                  option: opt,
                  selected: opt.value == selectedValue,
                  onTap: () => Navigator.of(sheetCtx).pop(opt.value),
                ),
              ),
          ],
        ),
      );
      return Padding(
        padding: EdgeInsets.fromLTRB(16, scrollHeading ? 16 : 0, 16, bottom),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
            child: Container(
              constraints: scrollHeading
                  ? null
                  : BoxConstraints(maxHeight: limit),
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
              decoration: BoxDecoration(
                color: dark ? palette.glassFill : scheme.surfaceContainerLow,
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: palette.glassBorder, width: 1),
              ),
              child: scrollHeading
                  ? choices
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        heading,
                        Flexible(child: choices),
                      ],
                    ),
            ),
          ),
        ),
      );
    },
  );
}
