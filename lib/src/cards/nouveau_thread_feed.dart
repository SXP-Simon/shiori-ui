import 'package:flutter/material.dart';

import '../primitives/nouveau_feedback_controls.dart';
import '../theme/nouveau_theme.dart';

/// A thread title with wrapping controls and a separate set of navigation links.
class NouveauThreadToolbar extends StatelessWidget {
  const NouveauThreadToolbar({
    super.key,
    required this.title,
    this.actions = const [],
    this.links = const [],
  });

  final String title;
  final List<Widget> actions;
  final List<Widget> links;

  @override
  Widget build(BuildContext context) {
    final heading = Semantics(
      header: true,
      child: Text(
        title,
        style: Theme.of(
          context,
        ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
      ),
    );
    final buttons = Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      children: actions,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (actions.isEmpty)
          heading
        else
          LayoutBuilder(
            builder: (context, box) {
              final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
              if (!box.hasBoundedWidth || box.maxWidth < 300 * scale) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [heading, buttons],
                );
              }
              return Row(
                children: [
                  Expanded(child: heading),
                  Flexible(
                    child: Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: buttons,
                    ),
                  ),
                ],
              );
            },
          ),
        if (links.isNotEmpty) Wrap(spacing: 8, runSpacing: 6, children: links),
      ],
    );
  }
}

/// Introductory text, a linked thread or a notice with an optional retry action.
class NouveauThreadSummary extends StatelessWidget {
  const NouveauThreadSummary({
    super.key,
    required this.body,
    this.title,
    this.highlighted = false,
    this.onTap,
    this.action,
  });

  final String body;
  final String? title;
  final bool highlighted;
  final VoidCallback? onTap;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return NouveauContentPanel(
      highlighted: highlighted,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null && title!.isNotEmpty) ...[
            Text(
              title!,
              style: highlighted
                  ? text.titleSmall?.copyWith(fontWeight: FontWeight.w700)
                  : text.titleSmall,
            ),
            SizedBox(height: highlighted ? 4 : 6),
          ],
          Text(
            body,
            style: (highlighted ? text.labelSmall : text.bodySmall)?.copyWith(
              color: context.nouveau.scheme.onSurfaceVariant,
            ),
          ),
          if (action != null) ...[const SizedBox(height: 10), action!],
        ],
      ),
    );
  }
}

/// A thread, replies and related discussions in one consistent reading order.
///
/// Inline by default, for placement inside an existing scrollable. Set
/// [scrollable] inside a bounded viewport to lazily build both lists. Supply
/// [intro] alone for a loading, error or unavailable state. The host owns
/// sorting, authorization, network requests and all navigation.
class NouveauThreadFeed extends StatelessWidget {
  const NouveauThreadFeed({
    super.key,
    required this.intro,
    this.header,
    this.controls,
    this.replyCount = 0,
    this.replyBuilder,
    this.footer,
    this.relatedTitle,
    this.relatedCount = 0,
    this.relatedBuilder,
    this.scrollable = false,
    this.padding = EdgeInsets.zero,
  }) : assert(replyCount >= 0),
       assert(relatedCount >= 0),
       assert(replyCount == 0 || replyBuilder != null),
       assert(relatedCount == 0 || relatedBuilder != null);

  final Widget intro;
  final Widget? header;
  final Widget? controls;
  final int replyCount;
  final IndexedWidgetBuilder? replyBuilder;
  final Widget? footer;
  final String? relatedTitle;
  final int relatedCount;
  final IndexedWidgetBuilder? relatedBuilder;
  final bool scrollable;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    Widget block(Widget child) =>
        scrollable ? SliverToBoxAdapter(child: child) : child;

    Widget rows(int count, IndexedWidgetBuilder builder) {
      if (!scrollable) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < count; i++) ...[
              if (i > 0) const SizedBox(height: 10),
              builder(context, i),
            ],
          ],
        );
      }
      return SliverList.separated(
        itemCount: count,
        addAutomaticKeepAlives: false,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: builder,
      );
    }

    final sections = [
      if (header != null) block(header!),
      if (controls != null) ...[
        block(controls!),
        block(const SizedBox(height: 12)),
      ],
      block(intro),
      if (replyCount > 0) ...[
        block(const SizedBox(height: 10)),
        rows(replyCount, replyBuilder!),
      ],
      if (footer != null) ...[
        block(const SizedBox(height: 10)),
        block(footer!),
      ],
      if (relatedCount > 0) ...[
        if (relatedTitle != null && relatedTitle!.isNotEmpty)
          block(
            Padding(
              padding: const EdgeInsets.only(top: 14, bottom: 8),
              child: Semantics(
                header: true,
                child: Text(
                  relatedTitle!,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: context.nouveau.scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          )
        else
          block(const SizedBox(height: 10)),
        rows(relatedCount, relatedBuilder!),
      ],
    ];
    return scrollable
        ? CustomScrollView(
            // Keep the existing prefetch distance on Flutter 3.40 as well.
            cacheExtent: 560,
            physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
            slivers: [
              SliverPadding(
                padding: padding,
                sliver: SliverMainAxisGroup(slivers: sections),
              ),
            ],
          )
        : Padding(
            padding: padding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: sections,
            ),
          );
  }
}
